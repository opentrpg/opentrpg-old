using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record RollTableEntry(int From, int To, string Text)
{
    [System.Text.Json.Serialization.JsonIgnore(Condition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull)]
    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }
}

public sealed class RollTable
{
    public const int KeyMaxLength = 100;
    public const int EntryMaxLength = 2000;

    public static readonly IReadOnlyList<int> AllowedDice = [2, 3, 4, 6, 8, 10, 12, 20, 100];

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public required string Source { get; init; }

    public string? ProvenanceJson { get; init; }

    public required string Key { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public required string Dice { get; init; }

    public string? ClassIndex { get; init; }

    public string? SubclassIndex { get; init; }

    public string EntriesJson { get; init; } = "[]";

    public IReadOnlyList<RollTableEntry> Entries
    {
        get
        {
            try
            {
                return JsonSerializer.Deserialize<List<RollTableEntry>>(EntriesJson, JsonOptions) ?? [];
            }
            catch (JsonException)
            {
                return [];
            }
        }
    }

    public static string SerializeEntries(IEnumerable<RollTableEntry> entries) =>
        JsonSerializer.Serialize(entries.OrderBy(e => e.From).ToList(), JsonOptions);

    public static int? Faces(string? dice)
    {
        var text = dice?.Trim().ToLowerInvariant();
        return text is { Length: > 1 } && text[0] == 'd' && int.TryParse(text[1..], out var faces) && AllowedDice.Contains(faces)
            ? faces
            : null;
    }
}
