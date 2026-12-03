using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record PanelListData(IReadOnlyList<CreatureDto> Beasts)
{
    public static PanelListData Empty { get; } = new([]);

    public IReadOnlyList<RollTable> RollTables { get; init; } = [];
}

public sealed record PanelListContext(string ClassIndex, SheetCatalog Catalog, PanelListData Data)
{
    public string? SubclassIndex { get; init; }
}

public static class PanelLists
{
    public static bool NeedsBeasts(Dnd5eCharacter character, SheetCatalog catalog) => Needs(character, catalog, PanelKinds.Beasts);

    public static bool Needs(Dnd5eCharacter character, SheetCatalog catalog, string source)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(catalog);
        return character.Classes.Any(entry => (catalog.Class(entry.ClassIndex)?.Panel ?? [])
            .Concat(catalog.Subclass(entry.SubclassIndex)?.Panel ?? [])
            .Any(r => r.Source == source && r.AppliesAt(entry.Level)));
    }

    public static IReadOnlyList<PanelItemDto> Items(PanelRow row, Dnd5eCharacter character, PanelListContext list, IReadOnlyDictionary<string, string>? values)
    {
        ArgumentNullException.ThrowIfNull(row);
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(list);
        return row.Source switch
        {
            "classFeatures" => character.ActivePicks()
                .Where(p => row.Filter is null || p.SetId == row.Filter)
                .Select(p => p.Item.Index)
                .Distinct(StringComparer.Ordinal)
                .Select(index => list.Catalog.Option(index) is { } option
                    ? new PanelItemDto(index, list.Catalog.Texts.For(option.Source, option.LocalizedJson).Text("name", option.Name), null)
                    {
                        Description = option.Description.Count > 0 ? list.Catalog.Texts.For(option.Source, option.LocalizedJson).Paragraphs("description", option.Description) : null,
                    }
                    : new PanelItemDto(index, index, null))
                .ToList(),
            "spellbook" => character.Spells
                .Where(s => s.ClassIndex == list.ClassIndex)
                .GroupBy(s => s.SpellIndex, StringComparer.Ordinal)
                .Select(g => (list.Catalog.Spell(g.Key) is { } spell
                    ? new PanelItemDto(g.Key, list.Catalog.Texts.Name(spell.Source, spell.LocalizedJson, spell.Name), spell.Level.ToString(CultureInfo.InvariantCulture))
                    : new PanelItemDto(g.Key, g.Key, null)) with { Prepared = g.Any(s => s.IsPrepared) })
                .ToList(),
            PanelKinds.Beasts => Beasts(list.Data.Beasts, values ?? new Dictionary<string, string>()),
            PanelKinds.RollTables => list.Data.RollTables
                .Where(t => t.ClassIndex == list.ClassIndex || (t.SubclassIndex is not null && t.SubclassIndex == list.SubclassIndex))
                .Where(t => row.Filter is null || t.Key == row.Filter)
                .Select(t => new PanelItemDto(t.Key, list.Catalog.Texts.Name(t.Source, t.LocalizedJson, t.Name), t.Dice))
                .ToList(),
            _ => [],
        };
    }

    private static List<PanelItemDto> Beasts(IReadOnlyList<CreatureDto> beasts, IReadOnlyDictionary<string, string> values)
    {
        var maxCr = ChallengeRating(values.GetValueOrDefault("max-cr"));
        var fly = values.GetValueOrDefault("fly") == "1";
        var swim = values.GetValueOrDefault("swim") == "1";
        return beasts
            .Where(b => b.IsBeast && !b.CompanionOnly && b.ChallengeRating <= maxCr)
            .Where(b => fly || SpeedDto.Of(b.Speeds, "fly") == 0)
            .Where(b => swim || SpeedDto.Of(b.Speeds, "swim") == 0)
            .OrderBy(b => b.ChallengeRating)
            .ThenBy(b => b.Name, StringComparer.OrdinalIgnoreCase)
            .Select(b => new PanelItemDto(b.Index, b.Name, b.ChallengeRatingText))
            .ToList();
    }

    private static double ChallengeRating(string? text) => text?.Split('/') switch
    {
        [var whole] when double.TryParse(whole, NumberStyles.None, CultureInfo.InvariantCulture, out var value) => value,
        [var top, var bottom] when int.TryParse(top, NumberStyles.None, CultureInfo.InvariantCulture, out var n)
            && int.TryParse(bottom, NumberStyles.None, CultureInfo.InvariantCulture, out var d) && d > 0 => (double)n / d,
        _ => -1,
    };
}
