using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CompanionPlanner
{
    public async Task<CompanionFeatureDto> FeatureDtoAsync(CompanionOwner owner, CancellationToken cancellationToken)
    {
        var grant = owner.Grant ?? throw NoCompanionFeature();
        var rule = CompanionTexts.Resolve(grant.Rule, await services.GetRequiredService<IContentTextSource>().GetAsync(cancellationToken));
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
            Archetypes = [.. rule.Growth.Archetypes.Select(a => new CompanionArchetypeDto(a.Key, a.Name, Texts(a.FeaturesByLevel, int.MaxValue))
            {
                OriginalName = CompanionTexts.OriginalName(grant.Rule, a.Key, a.Name),
            })],
            Group = new CompanionGroupDto(rule.MaxCountAt(owner.Group), rule.Group.MaxCount, budget, budget is { } b ? CreatureDto.FormatChallengeRating(b) : null),
            Features = Texts(rule.Growth.FeaturesByLevel, grant.ClassLevel),
            Turn = rule.Turn,
            Command = rule.Command is { } command ? new CompanionCommandDto(command.Cost, command.OncePerTurn) : null,
            SharedPerRound = SharedDtos(grant, rule, owner.Character),
            WithoutOrders = rule.WithoutOrders is { } orders
                ? new CompanionWithoutOrdersDto(orders.When, orders.Text, rule.WithoutOrdersActive(owner.Character.HitPointsCurrent, owner.Character.Conditions.Select(c => c.Index)))
                : null,
            SpellChannel = rule.SpellChannel is { } channel ? new CompanionSpellChannelDto(channel.ExcludeTouch, channel.Text) : null,
        };
    }

    private static List<CompanionSharedDto> SharedDtos(CompanionGrant grant, CompanionRule rule, Dnd5eCharacter character) =>
    [
        .. rule.SharedPerRound.Select(c =>
        {
            var key = CompanionGrants.SharedKey(grant.Feature.Index, c.Key);
            var resource = character.Resources.FirstOrDefault(r => r.IsAuto && r.Key == key);
            return new CompanionSharedDto(c.Key, c.Label, resource?.Max ?? c.Count, resource?.Used ?? 0, resource?.Id);
        }),
    ];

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
