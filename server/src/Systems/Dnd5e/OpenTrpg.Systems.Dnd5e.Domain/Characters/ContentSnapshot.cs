using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record ContentSnapshot(string Type, string Index, string Hash, DateTimeOffset At)
{
    public const string FeatsType = "feats";

    public const string OptionsType = "options";

    public const string ClassesType = "classes";

    public const string SubclassesType = "subclasses";

    public const string RacesType = "races";

    public const string SubracesType = "subraces";

    public const string BackgroundsType = "backgrounds";

    public const string SpellsType = "spells";

    public const string CreaturesType = "creatures";

    public const string ItemsType = "items";

    public static readonly IReadOnlyList<string> PickTypes = [FeatsType, OptionsType];

    public static readonly IReadOnlyList<string> Types =
        [FeatsType, OptionsType, ClassesType, SubclassesType, RacesType, SubracesType, BackgroundsType, SpellsType, CreaturesType, ItemsType];

    public bool Covers(ActivePick pick) => PickTypes.Contains(Type) && pick.Item.Index == Index && pick.ChosenAt <= At;

    public bool Matches(string type, string index) => Type == type && Index == index;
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
        [.. current.Select(s => s.Matches(type, from) ? s with { Index = to } : s).DistinctBy(s => (s.Type, s.Index))];

    public static IReadOnlyList<ContentSnapshot> Without(IReadOnlyList<ContentSnapshot> current, string type, string index) =>
        [.. current.Where(s => !s.Matches(type, index))];
}
