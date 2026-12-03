using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class SheetCatalog
{
    public string ClassName(string index) => Class(index) is { } c ? Texts.Name(c.Source, c.LocalizedJson, c.Name) : index;

    public static string NameOf(ClassDefinition definition, ContentTexts texts) =>
        BreakdownLabels.Class(definition.Index) is { } label && label != definition.Index
            ? label
            : texts.Name(definition.Source, definition.LocalizedJson, definition.Name);

    public string? SubclassName(string? index) =>
        Subclass(index) is { } s ? Texts.Name(s.Source, s.LocalizedJson, s.Name) : null;

    public string? RaceName(string? index) =>
        Race(index) is { } r ? Texts.Name(r.Source, r.LocalizedJson, r.Name) : null;

    public string? SubraceName(string? index) =>
        Subrace(index) is { } s ? Texts.Name(s.Source, s.LocalizedJson, s.Name) : null;

    public string? BackgroundName(string? index) =>
        Background(index) is { } b ? Texts.Name(b.Source, b.LocalizedJson, b.Name) : null;

    public string OptionName(ChoiceItem item)
    {
        ArgumentNullException.ThrowIfNull(item);
        return Option(item.Index) is { } o ? Texts.Name(o.Source, o.LocalizedJson, o.Name) : item.Name;
    }

    public string? PrerequisiteName(string index) =>
        Option(index) is { } o ? Texts.Name(o.Source, o.LocalizedJson, o.Name)
        : _prerequisiteNames.Shown(index, Texts) ?? (Class(index) is { } c ? NameOf(c, Texts) : null);

    private string TraitName(TraitDefinition trait) => Texts.Name(trait.Source, trait.LocalizedJson, trait.Name);

    private IReadOnlyList<FeatureDefinition> NamedFeatures() =>
        [.. _featureResources.Select(f => f.Named(Texts.Name(f.Source, f.LocalizedJson, f.Name)))];
}
