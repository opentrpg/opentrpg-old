using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record ContentSnapshot(string Type, string Index, string Hash, DateTimeOffset At)
{
    public const string FeatsType = "feats";

    public const string OptionsType = "options";

    public static readonly IReadOnlyList<string> Types = [FeatsType, OptionsType];

    public bool Covers(ActivePick pick) => pick.Item.Index == Index && pick.ChosenAt <= At;
}

public static class ContentSnapshotList
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web);

    public static IReadOnlyList<ContentSnapshot> Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return JsonSerializer.Deserialize<List<ContentSnapshot>>(json, Options) ?? [];
        }
        catch (JsonException)
        {
            return [];
        }
    }

    public static string Serialize(IEnumerable<ContentSnapshot> snapshots) => JsonSerializer.Serialize(snapshots.ToList(), Options);

    public static IReadOnlyList<ContentSnapshot> Merge(IReadOnlyList<ContentSnapshot> current, IEnumerable<ContentSnapshot> added) =>
        [.. current, .. added.Where(a => !current.Any(c => c.Type == a.Type && c.Index == a.Index))];

    public static IReadOnlyList<ContentSnapshot> Rename(IReadOnlyList<ContentSnapshot> current, string type, string from, string to) =>
        [.. current.Select(s => s.Type == type && s.Index == from ? s with { Index = to } : s)];
}
