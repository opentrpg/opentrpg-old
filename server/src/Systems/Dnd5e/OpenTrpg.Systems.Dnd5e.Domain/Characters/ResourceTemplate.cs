using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record ResourceTemplate(string Key, string Name, int Max, RechargeKind Recharge)
{
    public RollOnRest? RollOnRest { get; init; }

    public string? Dice { get; init; }

    public string? Source { get; init; }

    public ValueBreakdown? Breakdown { get; init; }

    public RechargeRoll? RechargeRoll { get; init; }

    public string? SourceKind { get; init; }

    public string? SourceIndex { get; init; }

    public string? SourceDescription { get; init; }

    public string? RechargeText { get; init; }

    public ResourceTiming Timing { get; init; }

    public IReadOnlyList<ResourceAllowance> Allows { get; init; } = [];

    public DiceBreakdown? DiceBreakdown { get; init; }

    public string? Regain { get; init; }

    public ResourceSpend? Spend { get; init; }

    public bool PlayerRestore { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public string? TextSource { get; init; }

    public static IReadOnlyList<ResourceTemplate> WithBonuses(IEnumerable<ResourceTemplate> templates, IReadOnlyList<FeatureModifier> modifiers)
    {
        ArgumentNullException.ThrowIfNull(templates);
        ArgumentNullException.ThrowIfNull(modifiers);
        var bonuses = modifiers.Where(m => m.Kind == ItemModifierKind.ResourceMaxBonus && m.Target is not null && m.Condition is null).ToList();
        if (bonuses.Count == 0)
        {
            return templates.ToList();
        }

        return templates.Select(t =>
        {
            var parts = bonuses.Where(b => b.Target == t.Key).SelectMany(b => b.ValueParts).ToList();
            if (parts.Count == 0)
            {
                return t;
            }

            var builder = new BreakdownBuilder();
            if (t.Breakdown is { } breakdown)
            {
                builder.AddAll(breakdown.Parts);
            }
            else
            {
                builder.Add(BreakdownSources.Class, t.Name, t.Max);
            }

            var built = builder.AddAll(parts).Clamp(0, CharacterResource.MaxUses, BreakdownLabels.UsesLimit).Build();
            return t with { Max = built.Total, Breakdown = built };
        }).ToList();
    }
}

public static class ResourceSourceKinds
{
    public const string Feature = "feature";

    public const string Trait = "trait";

    public const string Option = "option";

    public const string Feat = "feat";

    public const string Spell = "spell";

    public const string NaturalWeapon = "naturalWeapon";

    public const string ItemEnhancement = "itemEnhancement";

    public const string Companion = "companion";

    public const string CounterAction = "counterAction";
}
