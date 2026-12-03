using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private static string[] AllowedPanelFields(string kind) => kind switch
    {
        PanelKinds.Counter or PanelKinds.StoredRolls => ["resource"],
        PanelKinds.Boxes => ["resource", "label", "effects", "localized"],
        PanelKinds.Pool => ["resource", "spend", "targets"],
        PanelKinds.Die => ["resource", "byLevel", "scale", "bonus", "crit"],
        PanelKinds.State => ["label", "key", "rounds", "clears", "endsOn", "modifiers", "cost", "localized"],
        PanelKinds.Target => ["label", "key", "endsOn", "spell", "dice", "cost", "localized"],
        PanelKinds.HitPointCast => [],
        PanelKinds.Action => ["label", "cost", "effects", "localized"],
        PanelKinds.Note => ["text", "values", "labels", "localized"],
        _ => ["source", "filter", "values", "labels", "localized"],
    };

    private static IEnumerable<(string Field, bool Present)> PanelFields(PackPanelRowJson row) =>
    [
        ("resource", row.Resource is not null), ("spend", row.Spend is not null), ("targets", row.Targets is not null),
        ("byLevel", row.ByLevel is not null), ("scale", row.Scale is not null), ("bonus", row.Bonus is not null), ("crit", row.Crit is not null),
        ("label", row.Label is not null), ("cost", row.Cost is not null),
        ("effects", row.Effects is not null), ("text", row.Text is not null),
        ("values", row.Values is not null), ("source", row.Source is not null), ("filter", row.Filter is not null),
        ("labels", row.Labels is not null), ("localized", row.Localized is not null),
        ("key", row.Key is not null), ("rounds", row.Rounds is not null), ("clears", row.Clears is not null),
        ("endsOn", row.EndsOn is not null), ("modifiers", row.Modifiers is not null),
        ("spell", row.Spell is not null), ("dice", row.Dice is not null),
    ];

    private PanelRow BoxesRow(string path, PackPanelRowJson row, PanelRow parsed) => parsed with
    {
        Resource = RequiredReference($"{path}.resource", row.Resource),
        Label = row.Label is null ? null : RequiredText($"{path}.label", row.Label, PanelLabelMaxLength),
        Effects = row.Effects is null ? null : PanelEffects($"{path}.effects", row.Effects),
    };

    private PanelRow StateRow(string path, PackPanelRowJson row, PanelRow parsed)
    {
        var state = PanelEffectOf(path, new PackPanelEffectJson
        {
            Kind = PanelEffectKinds.State,
            Key = row.Key,
            Rounds = row.Rounds,
            Clears = row.Clears,
            EndsOn = row.EndsOn,
            Modifiers = row.Modifiers,
        });
        var concentrate = row.Spell is null ? null : PanelEffectOf(path, new PackPanelEffectJson
        {
            Kind = PanelEffectKinds.Concentrate,
            Spell = row.Spell,
            Dice = row.Dice,
        });
        if (row.Dice is not null && row.Spell is null)
        {
            AddError($"{path}.dice", string.Format(Strings.PackPanelFieldNeeds, "dice", "spell"));
        }

        List<PanelEffect> effects = [.. new[] { state, concentrate }.OfType<PanelEffect>()];
        return parsed with
        {
            Label = RequiredText($"{path}.label", row.Label, PanelLabelMaxLength),
            Cost = PanelCostOf($"{path}.cost", row.Cost),
            Effects = effects,
        };
    }
}
