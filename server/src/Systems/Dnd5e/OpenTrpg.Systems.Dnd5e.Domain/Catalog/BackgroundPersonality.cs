using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record BackgroundIdeal(string Text, string? Alignment);

public sealed record BackgroundPersonality(
    IReadOnlyList<string> Traits,
    IReadOnlyList<BackgroundIdeal> Ideals,
    IReadOnlyList<string> Bonds,
    IReadOnlyList<string> Flaws)
{
    public const int MaxEntries = 20;

    public const int EntryMaxLength = 500;

    internal static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public bool IsEmpty => Traits.Count == 0 && Ideals.Count == 0 && Bonds.Count == 0 && Flaws.Count == 0;

    public string ToJson() => JsonSerializer.Serialize(this, Options);

    public static BackgroundPersonality? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var stored = JsonSerializer.Deserialize<BackgroundPersonality>(json, Options);
            if (stored is null)
            {
                return null;
            }

            static List<string> Clean(IReadOnlyList<string>? list) =>
                (list ?? []).Where(e => !string.IsNullOrWhiteSpace(e)).ToList();

            var result = new BackgroundPersonality(
                Clean(stored.Traits),
                (stored.Ideals ?? []).Where(i => i is not null && !string.IsNullOrWhiteSpace(i.Text)).ToList(),
                Clean(stored.Bonds),
                Clean(stored.Flaws));
            return result.IsEmpty ? null : result;
        }
        catch (JsonException)
        {
            return null;
        }
        catch (NotSupportedException)
        {
            return null;
        }
    }
}

public sealed record BackgroundTable(string Key, string Name, IReadOnlyList<string> Entries)
{
    public const int MaxTables = 20;

    public static string ToJson(IReadOnlyList<BackgroundTable> tables) => JsonSerializer.Serialize(tables, BackgroundPersonality.Options);

    public static IReadOnlyList<BackgroundTable> ParseList(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return (JsonSerializer.Deserialize<List<BackgroundTable>>(json, BackgroundPersonality.Options) ?? [])
                .Where(t => t is not null && !string.IsNullOrWhiteSpace(t.Key))
                .Select(t => t with { Entries = (t.Entries ?? []).Where(e => !string.IsNullOrWhiteSpace(e)).ToList() })
                .ToList();
        }
        catch (JsonException)
        {
            return [];
        }
        catch (NotSupportedException)
        {
            return [];
        }
    }
}
