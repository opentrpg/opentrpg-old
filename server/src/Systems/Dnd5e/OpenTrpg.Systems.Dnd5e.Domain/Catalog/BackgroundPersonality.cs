using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record BackgroundTableEntry(string Text, IReadOnlyDictionary<string, string> Tags)
{
    public const int MaxTags = 8;

    public const int TagKeyMaxLength = 32;

    public const string AlignmentTag = "alignment";

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public static BackgroundTableEntry Plain(string text) => new(text, new Dictionary<string, string>(StringComparer.Ordinal));

    internal static List<BackgroundTableEntry> Clean(IReadOnlyList<BackgroundTableEntry?>? entries) =>
        (entries ?? [])
            .Where(e => e is not null && !string.IsNullOrWhiteSpace(e.Text))
            .Select(e => e! with { Tags = e.Tags ?? new Dictionary<string, string>(StringComparer.Ordinal) })
            .ToList();
}

public sealed record BackgroundPersonality(
    IReadOnlyList<BackgroundTableEntry> Traits,
    IReadOnlyList<BackgroundTableEntry> Ideals,
    IReadOnlyList<BackgroundTableEntry> Bonds,
    IReadOnlyList<BackgroundTableEntry> Flaws)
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

            var result = new BackgroundPersonality(
                BackgroundTableEntry.Clean(stored.Traits),
                BackgroundTableEntry.Clean(stored.Ideals),
                BackgroundTableEntry.Clean(stored.Bonds),
                BackgroundTableEntry.Clean(stored.Flaws));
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

public sealed record BackgroundTable(string Key, string Name, IReadOnlyList<BackgroundTableEntry> Entries)
{
    public const int MaxTables = 20;

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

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
                .Select(t => t with { Entries = BackgroundTableEntry.Clean(t.Entries) })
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
