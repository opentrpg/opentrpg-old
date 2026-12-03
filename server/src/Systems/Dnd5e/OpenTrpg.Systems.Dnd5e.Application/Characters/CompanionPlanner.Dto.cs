using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.ContentPacks;
using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CompanionPlanner
{
    public async Task<CharacterCompanionDto> BuildDtoAsync(CharacterCompanion companion, CompanionOwner owner, CancellationToken cancellationToken)
    {
        var found = await BeastAsync(companion.BeastIndex, cancellationToken);
        var beast = found ?? new CreatureDto(
            companion.BeastIndex, companion.BeastIndex, string.Empty, string.Empty, 0, "0", 0, 2, 10, null,
            Math.Max(1, companion.HitPointsCurrent), string.Empty, null,
            new Dictionary<string, SpeedDto>(), new Dictionary<string, int>(), new Dictionary<string, int>(), new Dictionary<string, int>(),
            new Dictionary<string, string>(), 10, string.Empty, [], [], [], [], [], [], null);
        var grant = owner.Grant;
        var block = Calculate(beast, companion, owner);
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

        foreach (var (mode, value) in block.Speeds)
        {
            breakdowns[$"speed.{mode}"] = ValueBreakdownDto.From(value);
        }

        if (block.SaveDc is { } saveDc)
        {
            breakdowns["saveDc"] = ValueBreakdownDto.From(saveDc);
        }

        var speeds = block.Speeds.ToDictionary(
            s => s.Key,
            s => new SpeedDto(s.Value.Total, beast.Speeds.TryGetValue(s.Key, out var original) ? original.Tags : []),
            StringComparer.Ordinal);
        var max = block.HitPointsMax.Total;
        var rule = grant is null ? null : CompanionTexts.Resolve(grant.Rule, await services.GetRequiredService<IContentTextSource>().GetAsync(cancellationToken));
        var bonuses = companion.AbilityBonuses;
        return new CharacterCompanionDto(
            companion.Id, companion.BeastIndex, beast.Name, companion.Name, beast.Size, beast.ChallengeRatingText,
            companion.CurrentWithin(max), max, companion.HitPointsMaxOverride, block.ArmorClass.Total, speeds, block.Abilities,
            block.SavingThrows.ToDictionary(s => s.Key, s => s.Value.Total, StringComparer.Ordinal),
            block.Skills.ToDictionary(s => s.Key, s => s.Value.Total, StringComparer.Ordinal),
            beast.Senses, beast.PassivePerception, beast.Traits,
            [.. block.Attacks.Select(AttackDto)],
            breakdowns,
            found is null)
        {
            Type = beast.Type,
            Features = grant is null ? [] : [.. rule!.FeaturesAt(grant.ClassLevel, companion.Archetype).Select(f => new CompanionFeatureTextDto(f.Level, f.Text))],
            Ability = companion.Ability,
            Archetype = companion.Archetype,
            AbilityBonuses = bonuses,
            HitDiceRolled = companion.HitDiceRolled,
            HitDice = block.HitDice is { } dice ? new CompanionHitDiceDto(dice.Text, dice.Count, dice.Max, companion.HitDiceRolled, companion.HitDiceCount, dice.Pending) : null,
            Improvements = rule?.ImprovesWithOwner == true ? new CompanionImprovementsDto(ImprovementsEarned(owner.Character, companion), bonuses.Values.Sum() / 2) : null,
        };
    }

    public static int ImprovementsEarned(Dnd5eCharacter character, CharacterCompanion companion) =>
        character.Choices.Count(c => c.ClassIndex is not null
            && c.Selection.Kind == nameof(LevelChoiceKind.AsiOrFeat)
            && c.Selection.Replaced.Count == 0
            && c.CreatedAt >= companion.CreatedAt);

    private static CompanionAttackDto AttackDto(CompanionAttack a) => new(
        a.Name,
        a.Description,
        a.AttackBonus?.Total,
        a.AttackBonus is null ? null : ValueBreakdownDto.From(a.AttackBonus),
        [.. a.Damage.Select(d => new CompanionDamageDto(d.Dice, d.Type))],
        a.DamageBonus is null ? null : ValueBreakdownDto.From(a.DamageBonus),
        a.IsMultiattack)
    {
        Save = a.Save is { } save ? new CompanionSaveDto(save.Dc, save.Ability) : null,
        Usage = a.Usage is { } usage
            ? new CreatureUsageDto(usage.Max, usage.Recharge, usage.RechargeRoll is { } roll ? new CreatureRechargeRollDto(roll.Dice, roll.Min) : null)
            : null,
    };

    private static CompanionBeast ToDomain(CreatureDto beast)
    {
        var (count, die) = HitDiceOf(beast.HitDice);
        return new CompanionBeast(
            beast.Index, beast.Name, beast.Size, beast.ChallengeRating, beast.ArmorClass, beast.HitPoints, beast.SavingThrows, beast.Skills,
            [.. beast.Actions.Select(a => new CompanionBeastAction(a.Name, a.Description, a.AttackBonus, [.. a.Damage.Select(d => new CompanionDamage(d.Dice, d.Type))], a.IsMultiattack)
            {
                Save = a.Save is { } save ? new CompanionSave(save.Dc, save.Ability) : null,
                Usage = a.Usage is { } usage
                    ? new CompanionUsage(usage.Max, usage.Recharge, usage.RechargeRoll is { } roll ? new CompanionRechargeRoll(roll.Dice, roll.Min) : null)
                    : null,
            })])
        {
            Abilities = beast.Abilities,
            Speeds = beast.Speeds.ToDictionary(s => s.Key, s => s.Value.Value, StringComparer.Ordinal),
            ProficiencyBonus = beast.ProficiencyBonus,
            HitDie = die,
            HitDiceCount = count,
        };
    }

    private static (int Count, int Die) HitDiceOf(string text)
    {
        var parts = text.Split('d', 2, StringSplitOptions.TrimEntries);
        return parts.Length == 2
            && int.TryParse(parts[0], NumberStyles.None, CultureInfo.InvariantCulture, out var count)
            && int.TryParse(new string([.. parts[1].TakeWhile(char.IsAsciiDigit)]), NumberStyles.None, CultureInfo.InvariantCulture, out var die)
            ? (count, die)
            : (0, 8);
    }
}
