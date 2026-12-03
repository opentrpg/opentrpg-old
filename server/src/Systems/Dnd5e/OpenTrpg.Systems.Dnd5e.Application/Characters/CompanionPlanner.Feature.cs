using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CompanionPlanner
{
    public async Task<CompanionFeatureDto> FeatureDtoAsync(CompanionOwner owner, CancellationToken cancellationToken)
    {
        var grant = owner.Grant ?? throw NoCompanionFeature();
        var rule = grant.Rule;
        var options = new List<CompanionCreatureDto>();
        foreach (var index in rule.Creatures.Indexes)
        {
            if (await BeastAsync(index, cancellationToken) is { } creature)
            {
                options.Add(new CompanionCreatureDto(creature.Index, creature.Name, creature.Type, creature.Size, creature.ChallengeRating, creature.ChallengeRatingText));
            }
        }

        var filter = rule.Creatures.Filter is { } f
            ? new CompanionFilterDto(f.Types, f.MaxChallengeRating, CreatureDto.FormatChallengeRating(f.MaxChallengeRating), f.Sizes)
            : null;
        var budget = rule.ChallengeBudgetAt(owner.Group);
        return new CompanionFeatureDto(grant.Feature.Index, grant.Feature.Name, grant.ClassIndex, grant.ClassLevel, new CompanionCreaturesDto(rule.Creatures.Indexes, filter, options))
        {
            AbilityChoice = rule.AbilityChoice is { } choice ? new CompanionAbilityChoiceDto(choice.Key, choice.From) : null,
            Stats = StatTexts(rule.Stats),
            AbilityImprovements = rule.ImprovesWithOwner,
            Archetypes = [.. rule.Growth.Archetypes.Select(a => new CompanionArchetypeDto(a.Key, a.Name, Texts(a.FeaturesByLevel, int.MaxValue)))],
            Group = new CompanionGroupDto(rule.MaxCountAt(owner.Group), rule.Group.MaxCount, budget, budget is { } b ? CreatureDto.FormatChallengeRating(b) : null),
            Features = Texts(rule.Growth.FeaturesByLevel, grant.ClassLevel),
        };
    }

    private static IReadOnlyDictionary<string, string> StatTexts(CompanionStats stats)
    {
        var texts = new Dictionary<string, string>(StringComparer.Ordinal);
        void Add(string key, string? value)
        {
            if (value is not null)
            {
                texts[key] = value;
            }
        }

        Add("hitPoints", stats.HitPoints);
        Add("armorClass", stats.ArmorClass);
        Add("attackBonus", stats.AttackBonus);
        Add("damageBonus", stats.DamageBonus);
        Add("saves", stats.Saves);
        Add("saveDc", stats.SaveDc);
        foreach (var (mode, value) in stats.Speed)
        {
            Add($"speed.{mode}", value);
        }

        return texts;
    }

    private static List<CompanionFeatureTextDto> Texts(IReadOnlyDictionary<int, string> texts, int upTo) =>
        [.. texts.Where(t => t.Key <= upTo).OrderBy(t => t.Key).Select(t => new CompanionFeatureTextDto(t.Key, t.Value))];
}
