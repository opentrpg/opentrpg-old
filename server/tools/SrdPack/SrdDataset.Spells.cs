using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private static SpellDefinition MapSpell(SpellJson s) => new()
    {
        Index = s.Index,
        Name = s.Name ?? s.Index,
        Level = s.Level ?? 0,
        School = s.School?.Name ?? string.Empty,
        CastingTime = s.CastingTime ?? string.Empty,
        Range = s.Range ?? string.Empty,
        Components = s.Components ?? [],
        Material = string.IsNullOrWhiteSpace(s.Material) ? null : s.Material,
        Duration = s.Duration ?? string.Empty,
        Concentration = s.Concentration ?? false,
        Ritual = s.Ritual ?? false,
        Description = s.Desc ?? [],
        HigherLevel = s.HigherLevel ?? [],
        ClassIndexes = Indexes(s.Classes),
        SubclassIndexes = Indexes(s.Subclasses),
        AttackType = s.AttackType,
        DamageJson = SpellDamageJson(s.Damage),
        HealJson = SpellHealJson(s.HealAtSlotLevel),
        DcAbility = s.Dc?.DcType?.Index,
        Category = SrdSpellCategories.For(s.Index, HasData(s.HealAtSlotLevel), HasData(s.Damage), s.Dc is not null),
    };

    private static bool HasData(JsonElement? element) => element switch
    {
        { ValueKind: JsonValueKind.Object } e => e.EnumerateObject().Any(),
        { ValueKind: JsonValueKind.Array } e => e.GetArrayLength() > 0,
        _ => false,
    };

    private static string? SpellDamageJson(JsonElement? damage)
    {
        var parts = damage switch
        {
            { ValueKind: JsonValueKind.Array } array => array.EnumerateArray().ToList(),
            { ValueKind: JsonValueKind.Object } single => [single],
            _ => [],
        };

        var mapped = parts
            .Select(p => p.Deserialize<SpellDamagePartJson>(JsonOptions))
            .OfType<SpellDamagePartJson>()
            .Select(p => new StoredSpellDamage(p.DamageType?.Name, ToLevelMap(p.DamageAtSlotLevel), ToLevelMap(p.DamageAtCharacterLevel)))
            .Where(p => p.AtSlotLevel is not null || p.AtCharacterLevel is not null)
            .ToList();

        return mapped.Count == 0 ? null : JsonSerializer.Serialize(mapped, CamelCase);
    }

    private static string? SpellHealJson(JsonElement? heal)
    {
        if (heal is not { ValueKind: JsonValueKind.Object } element)
        {
            return null;
        }

        var map = ToLevelMap(element.Deserialize<Dictionary<string, string>>(JsonOptions));
        return map is null ? null : JsonSerializer.Serialize(map, CamelCase);
    }

    private static SortedDictionary<int, string>? ToLevelMap(Dictionary<string, string>? source)
    {
        if (source is null || source.Count == 0)
        {
            return null;
        }

        var map = new SortedDictionary<int, string>();
        foreach (var (key, value) in source)
        {
            if (int.TryParse(key, NumberStyles.Integer, CultureInfo.InvariantCulture, out var level))
            {
                map[level] = value;
            }
        }

        return map.Count == 0 ? null : map;
    }

    private sealed record StoredSpellDamage(
        string? Type,
        SortedDictionary<int, string>? AtSlotLevel,
        SortedDictionary<int, string>? AtCharacterLevel);
}
