using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ChoiceFilter(string? SpellList, IReadOnlyList<int> SpellLevels, bool MaxSpellLevelBySlots, string? Source, bool CantripsOnly)
{
    public const string AnyList = "any";
    public const string SpellbookSource = "spellbook";
    public const string KnownSource = "known";
    public const string ListSource = "list";

    public static ChoiceFilter None { get; } = new(null, [], false, null, false);

    public IReadOnlyList<string> Schools { get; init; } = [];

    public IReadOnlyList<int> SchoolsExceptAt { get; init; } = [];

    public IReadOnlyList<string> WeaponCategories { get; init; } = [];

    public bool? Firearms { get; init; }

    public bool RitualOnly { get; init; }

    public IReadOnlyList<string> Tags { get; init; } = [];

    public IReadOnlyList<string> Tools { get; init; } = [];

    public bool AllowsTags(SpellDefinition spell)
    {
        ArgumentNullException.ThrowIfNull(spell);
        return Tags.Count == 0 || spell.Tags.Any(Tags.Contains);
    }

    public bool AllowsSchool(string school, int classLevel) =>
        Schools.Count == 0
        || SchoolsExceptAt.Contains(classLevel)
        || Schools.Contains(school.Trim().ToLowerInvariant(), StringComparer.Ordinal);

    public string SchoolsReason()
    {
        var text = string.Format(Strings.CatalogSchoolsOnly, Join(Schools.Select(SpellSchools.Spanish).ToList(), Strings.CatalogConjunctionOr));
        return SchoolsExceptAt.Count switch
        {
            0 => text,
            1 => string.Format(Strings.CatalogSchoolsExceptAtLevel, text, SchoolsExceptAt[0]),
            _ => string.Format(Strings.CatalogSchoolsExceptAtLevels, text, Join(SchoolsExceptAt.Select(l => l.ToString(System.Globalization.CultureInfo.InvariantCulture)).ToList(), Strings.CatalogConjunctionAnd)),
        };
    }

    private static string Join(IReadOnlyList<string> items, string conjunction) => items.Count switch
    {
        0 => string.Empty,
        1 => items[0],
        _ => $"{string.Join(", ", items.Take(items.Count - 1))} {conjunction} {items[^1]}",
    };
}

public static class SpellSchools
{
    public static IReadOnlyList<string> All { get; } =
        ["abjuration", "conjuration", "divination", "enchantment", "evocation", "illusion", "necromancy", "transmutation"];

    public static string Spanish(string school) => school switch
    {
        "abjuration" => Strings.CatalogSchoolAbjuration,
        "conjuration" => Strings.CatalogSchoolConjuration,
        "divination" => Strings.CatalogSchoolDivination,
        "enchantment" => Strings.CatalogSchoolEnchantment,
        "evocation" => Strings.CatalogSchoolEvocation,
        "illusion" => Strings.CatalogSchoolIllusion,
        "necromancy" => Strings.CatalogSchoolNecromancy,
        "transmutation" => Strings.CatalogSchoolTransmutation,
        _ => school,
    };
}
