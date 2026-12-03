using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackResourceTextsJson
{
    [TextField(TextFieldKind.Line, CharacterResource.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Text, GrantUses.RechargeTextMaxLength)]
    public string? RechargeText { get; set; }
}

internal sealed class PackShortNameTextsJson
{
    [TextField(TextFieldKind.Line, CharacterResource.NameMaxLength)]
    public string? Name { get; set; }
}

internal sealed class PackThresholdTextsJson
{
    [TextField(TextFieldKind.Line, CounterRule.LabelMaxLength)]
    public string? Label { get; set; }
}

internal sealed class PackShortLabelTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.ShortTextMaxLength)]
    public string? Label { get; set; }
}

internal sealed class PackRechargeTextsJson
{
    [TextField(TextFieldKind.Text, GrantUses.RechargeTextMaxLength)]
    public string? RechargeText { get; set; }
}

internal sealed class PackLabelTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Label { get; set; }
}

internal sealed class PackTextTextsJson
{
    [TextField(TextFieldKind.Text, EntityControlValues.TextMaxLength)]
    public string? Text { get; set; }
}

internal sealed class PackRichTextTextsJson
{
    [TextField(TextFieldKind.Text, CompanionRule.FeatureTextMaxLength)]
    public string? Text { get; set; }
}

internal sealed class PackFeaturesTextsJson
{
    [TextField(TextFieldKind.Map, CompanionRule.FeatureTextMaxLength)]
    public Dictionary<string, string?>? FeaturesByLevel { get; set; }
}

internal sealed class PackArchetypeTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.ShortTextMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Map, CompanionRule.FeatureTextMaxLength)]
    public Dictionary<string, string?>? FeaturesByLevel { get; set; }
}

internal sealed class PackStartingChoiceTextsJson
{
    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Description { get; set; }
}

internal sealed class PackEntryTextsJson
{
    [TextField(TextFieldKind.Text, BackgroundPersonality.EntryMaxLength)]
    public string? Text { get; set; }
}

internal sealed class PackRollEntryTextsJson
{
    [TextField(TextFieldKind.Text, RollTable.EntryMaxLength)]
    public string? Text { get; set; }
}

internal sealed class PackCreatureActionTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.ParagraphMaxLength)]
    public string? Description { get; set; }
}

internal sealed class PackWeaponTextsJson
{
    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Special { get; set; }
}

internal sealed class PackPanelRowTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.PanelLabelMaxLength)]
    public string? Label { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.PanelTextMaxLength)]
    public string? Text { get; set; }

    [TextField(TextFieldKind.Map, ContentPackValidator.PanelLabelMaxLength)]
    public Dictionary<string, string?>? Labels { get; set; }
}

internal sealed class PackPanelEffectTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.PanelLabelMaxLength)]
    public string? Label { get; set; }
}
