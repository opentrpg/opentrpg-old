using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class PrerequisiteNames
{
    public static readonly PrerequisiteNames None = new([]);

    private readonly Dictionary<string, Func<ContentTexts, string>> _names;

    private PrerequisiteNames(Dictionary<string, Func<ContentTexts, string>> names) => _names = names;

    public string? Shown(string index, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(texts);
        return _names.TryGetValue(index, out var name) ? name(texts) : null;
    }

    public Func<string, string?> In(ContentTexts texts) => index => Shown(index, texts);

    public static async Task<PrerequisiteNames> LoadAsync(
        ICatalogRepository catalog,
        IEnumerable<OptionPrerequisites> prerequisites,
        IEnumerable<OptionDefinition> knownOptions,
        CancellationToken cancellationToken,
        IEnumerable<string>? classIndexes = null)
    {
        ArgumentNullException.ThrowIfNull(catalog);
        var all = prerequisites.Where(p => !p.IsEmpty).ToList();
        var names = new Dictionary<string, Func<ContentTexts, string>>(StringComparer.Ordinal);
        var known = knownOptions.GroupBy(o => o.Index, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);
        var missing = Distinct(all.SelectMany(p => p.ReferencedOptions).Where(i => !known.ContainsKey(i)));
        var options = known.Values.Concat(missing.Count == 0 ? [] : await catalog.ListOptionsByIndexAsync(missing, cancellationToken));
        var classes = Distinct(all.SelectMany(Classes).Concat(classIndexes ?? []));
        var subclasses = Distinct(all.SelectMany(p => p.ReferencedSubclasses));
        var spells = Distinct(all.SelectMany(p => p.ReferencedSpells));
        var races = Distinct(all.SelectMany(p => p.ReferencedRaces));

        foreach (var race in races.Count == 0 ? [] : await catalog.ListSubracesByIndexAsync(races, cancellationToken))
        {
            names[race.Index] = t => t.Name(race.Source, race.LocalizedJson, race.Name);
        }

        foreach (var race in races.Count == 0 ? [] : await catalog.ListRacesByIndexAsync(races, cancellationToken))
        {
            names[race.Index] = t => t.Name(race.Source, race.LocalizedJson, race.Name);
        }

        foreach (var spell in spells.Count == 0 ? [] : await catalog.ListSpellsByIndexAsync(spells, cancellationToken))
        {
            names[spell.Index] = t => t.Name(spell.Source, spell.LocalizedJson, spell.Name);
        }

        foreach (var definition in classes.Count == 0 ? [] : await catalog.ListClassesByIndexAsync(classes, cancellationToken))
        {
            names[definition.Index] = t => SheetCatalog.NameOf(definition, t);
        }

        foreach (var subclass in subclasses.Count == 0 ? [] : await catalog.ListSubclassesByIndexAsync(subclasses, cancellationToken))
        {
            names[subclass.Index] = t => t.Name(subclass.Source, subclass.LocalizedJson, subclass.Name);
        }

        foreach (var option in options)
        {
            names[option.Index] = t => t.Name(option.Source, option.LocalizedJson, option.Name);
        }

        return new PrerequisiteNames(names);
    }

    private static IEnumerable<string> Classes(OptionPrerequisites prerequisites) =>
        prerequisites.Classes.Concat(prerequisites.AnyOf.SelectMany(Classes));

    private static List<string> Distinct(IEnumerable<string> values) => values.Distinct(StringComparer.Ordinal).ToList();
}
