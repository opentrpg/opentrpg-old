using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackBackgroundTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? FeatureName { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? FeatureDescription { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? StartingEquipmentText { get; set; }
}

internal sealed class PackItemTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }

    [TextField(TextFieldKind.Line, ItemLimits.SubcategoryMaxLength)]
    public string? Subcategory { get; set; }

    [TextField(TextFieldKind.Labels, Dnd5eItemLimits.EffectMaxLength)]
    public List<string?>? Effects { get; set; }

    [TextField(TextFieldKind.Line, ItemModeSet.SwitchTextMaxLength)]
    public string? SwitchText { get; set; }
}

internal sealed class PackRuleTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Title { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Body { get; set; }

    [TextField(TextFieldKind.Labels, ContentPackValidator.ShortTextMaxLength)]
    public List<string?>? Tags { get; set; }
}

internal sealed class PackCreatureTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Subtype { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Languages { get; set; }

    [TextField(TextFieldKind.Map, ContentPackValidator.ShortTextMaxLength)]
    public Dictionary<string, string?>? Senses { get; set; }
}

internal sealed class PackLevelChoiceTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Text, LevelChoiceRule.NoteMaxLength)]
    public string? Note { get; set; }

    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Label { get; set; }
}
