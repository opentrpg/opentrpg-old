using System.Globalization;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CompanionPlanner
{
    public async Task<CompanionFeatureDto> FeatureDtoAsync(CompanionGrant grant, int proficiencyBonus, CancellationToken cancellationToken)
    {
        var rule = grant.Rule;
        var creatures = new List<CompanionCreatureDto>();
        foreach (var index in rule.CreatureIndexes)
        {
            if (await BeastAsync(index, cancellationToken) is { } creature)
            {
                creatures.Add(new CompanionCreatureDto(creature.Index, creature.Name, creature.Type, creature.Size, creature.ChallengeRating, creature.ChallengeRatingText));
            }
        }

        return FeatureDto(grant) with
        {
            CreatureIndexes = rule.CreatureIndexes,
            Creatures = creatures,
            MaxCount = rule.MaxCountFor(proficiencyBonus),
            ChallengeBudget = rule.ChallengeBudgetAt(grant.ClassLevel),
            ChallengeBudgetText = rule.ChallengeBudgetAt(grant.ClassLevel) is { } budget ? BeastDto.FormatChallengeRating(budget) : null,
            Bonuses = rule.Bonuses.IsEmpty ? null : new CompanionBonusesDto(rule.Bonuses.ArmorClass, rule.Bonuses.SavingThrows, rule.Bonuses.Attack, rule.Bonuses.Damage),
            Features = rule.FeaturesAt(grant.ClassLevel).Select(f => new CompanionFeatureTextDto(f.Level, f.Text)).ToList(),
        };
    }

    public static CompanionFeatureDto FeatureDto(CompanionGrant grant) => new(
        grant.Feature.Index,
        grant.Feature.Name,
        grant.ClassIndex,
        grant.ClassLevel,
        grant.Rule.MaxChallengeRating,
        BeastDto.FormatChallengeRating(grant.Rule.MaxChallengeRating),
        grant.Rule.Sizes,
        grant.Rule.HitPointsText,
        grant.Rule.ProficiencyBonusFromCharacter,
        grant.Rule.AttackBonusFromCharacter);

    public async Task<CharacterCompanionDto> BuildDtoAsync(CharacterCompanion companion, CompanionGrant? grant, int proficiencyBonus, CancellationToken cancellationToken, CompanionContext? context = null)
    {
        var found = await BeastAsync(companion.BeastIndex, cancellationToken);
        var beast = found ?? new BeastDto(
            companion.BeastIndex, companion.BeastIndex, string.Empty, string.Empty, 0, "0", 0, 2, 10, null,
            Math.Max(1, companion.HitPointsCurrent), string.Empty, null,
            new Dictionary<string, SpeedDto>(), new Dictionary<string, int>(), new Dictionary<string, int>(), new Dictionary<string, int>(),
            new Dictionary<string, string>(), 10, string.Empty, [], [], [], [], [], [], null);
        var rule = grant?.Rule ?? NoFeature;
        var block = CompanionCalculator.Calculate(
            ToDomain(beast), rule, grant?.ClassIndex ?? string.Empty, grant?.ClassLevel ?? 0, proficiencyBonus, companion.HitPointsMaxOverride, context);

        var breakdowns = new Dictionary<string, ValueBreakdownDto>(StringComparer.Ordinal)
        {
            ["armorClass"] = ValueBreakdownDto.From(block.ArmorClass),
            ["hitPointsMax"] = ValueBreakdownDto.From(block.HitPointsMax),
        };
        foreach (var (ability, value) in block.SavingThrows)
        {
            breakdowns[$"save.{ability}"] = ValueBreakdownDto.From(value);
        }

        foreach (var (skill, value) in block.Skills)
        {
            breakdowns[$"skill.{skill}"] = ValueBreakdownDto.From(value);
        }

        var passive = beast.PassivePerception
            + (rule.ProficiencyBonusFromCharacter && beast.Skills.ContainsKey("perception") ? proficiencyBonus : 0);
        var max = block.HitPointsMax.Total;
        return new CharacterCompanionDto(
            companion.Id,
            companion.BeastIndex,
            beast.Name,
            companion.Name,
            beast.Size,
            beast.ChallengeRatingText,
            companion.CurrentWithin(max),
            max,
            companion.HitPointsMaxOverride,
            block.ArmorClass.Total,
            beast.Speeds,
            beast.Abilities,
            block.SavingThrows.ToDictionary(s => s.Key, s => s.Value.Total, StringComparer.Ordinal),
            block.Skills.ToDictionary(s => s.Key, s => s.Value.Total, StringComparer.Ordinal),
            beast.Senses,
            passive,
            beast.Traits,
            block.Attacks
                .Select(a => new CompanionAttackDto(
                    a.Name,
                    a.Description,
                    a.AttackBonus?.Total,
                    a.AttackBonus is null ? null : ValueBreakdownDto.From(a.AttackBonus),
                    a.Damage.Select(d => new CompanionDamageDto(d.Dice, d.Type)).ToList(),
                    a.DamageBonus is null ? null : ValueBreakdownDto.From(a.DamageBonus),
                    a.IsMultiattack))
                .ToList(),
            breakdowns,
            found is null)
        {
            Type = beast.Type,
            Features = grant is null ? [] : rule.FeaturesAt(grant.ClassLevel).Select(f => new CompanionFeatureTextDto(f.Level, f.Text)).ToList(),
        };
    }

    public Task<BeastDto?> BeastAsync(string index, CancellationToken cancellationToken) =>
        beasts.FindAsync(index.Trim().ToLowerInvariant(), cancellationToken);

    private static string DescribeFilter(CompanionRule rule)
    {
        var cr = string.Format(Strings.CharCompanionFilterCr, BeastDto.FormatChallengeRating(rule.MaxChallengeRating));
        return rule.Sizes.Count == 0 ? cr : string.Format(Strings.CharCompanionFilterCrAndSize, cr, string.Join(Strings.CharCompanionFilterOr, rule.Sizes));
    }

    private static CompanionBeast ToDomain(BeastDto beast) => new(
        beast.Index,
        beast.Name,
        beast.Size,
        beast.ChallengeRating,
        beast.ArmorClass,
        beast.HitPoints,
        beast.SavingThrows,
        beast.Skills,
        beast.Actions
            .Select(a => new CompanionBeastAction(a.Name, a.Description, a.AttackBonus, a.Damage.Select(d => new CompanionDamage(d.Dice, d.Type)).ToList(), a.IsMultiattack))
            .ToList())
    {
        Abilities = beast.Abilities,
    };
}
