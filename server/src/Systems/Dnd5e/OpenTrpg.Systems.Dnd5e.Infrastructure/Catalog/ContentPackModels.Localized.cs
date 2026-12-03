using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackNameTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }
}

internal sealed class PackNamedTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }
}

internal sealed class PackPackTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Attribution { get; set; }
}

internal sealed class PackClassTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }

    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? SubclassFlavor { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? StartingEquipmentText { get; set; }

    [TextField(TextFieldKind.Text, ClassDefinition.PrerequisitesTextMaxLength)]
    public string? PrerequisitesText { get; set; }
}

internal sealed class PackSubclassTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Flavor { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }

    [TextField(TextFieldKind.Text, LevelChoiceRule.NoteMaxLength)]
    public string? PrerequisitesText { get; set; }
}

internal sealed class PackFeatureTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }

    [TextField(TextFieldKind.Line, SpellFlags.TriggerMaxLength)]
    public string? Trigger { get; set; }
}

internal sealed class PackOptionTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }

    [TextField(TextFieldKind.Line, SpellFlags.TriggerMaxLength)]
    public string? Trigger { get; set; }

    [TextField(TextFieldKind.Text, LevelChoiceRule.NoteMaxLength)]
    public string? PrerequisitesText { get; set; }
}

internal sealed class PackSpellTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? Description { get; set; }

    [TextField(TextFieldKind.Paragraphs, ContentPackValidator.ParagraphMaxLength)]
    public List<string?>? HigherLevel { get; set; }

    [TextField(TextFieldKind.Line, SpellFlags.TriggerMaxLength)]
    public string? Trigger { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Material { get; set; }
}

internal sealed class PackRaceTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Age { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Alignment { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? SizeDescription { get; set; }
}

internal sealed class PackSubraceTextsJson
{
    [TextField(TextFieldKind.Line, ContentPackValidator.NameMaxLength)]
    public string? Name { get; set; }

    [TextField(TextFieldKind.Text, ContentPackValidator.LongTextMaxLength)]
    public string? Description { get; set; }
}
