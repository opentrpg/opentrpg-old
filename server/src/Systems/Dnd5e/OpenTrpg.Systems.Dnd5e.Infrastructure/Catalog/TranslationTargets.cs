namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed record TranslationTarget(object Entity, string Source);

internal sealed record TranslationTargets(
    IReadOnlyDictionary<string, string> PackLanguages,
    IReadOnlyDictionary<(string Type, string Index), TranslationTarget> Elements)
{
    public static readonly TranslationTargets Empty = new(
        new Dictionary<string, string>(),
        new Dictionary<(string Type, string Index), TranslationTarget>());

    public static IEnumerable<string> Sources(PackJson pack) =>
        (pack.Translates ?? []).OfType<string>().Select(t => t.Trim()).Where(t => t.Length > 0).Distinct(StringComparer.Ordinal);

    public static IEnumerable<(TranslationType Type, IReadOnlyList<string> Indexes)> Requested(PackJson pack) =>
        (pack.Translations ?? [])
            .Select(t => (Type: TranslationTypes.Find(t.Key), Indexes: (IReadOnlyList<string>)(t.Value ?? []).Keys.ToList()))
            .Where(t => t.Type is not null)
            .Select(t => (t.Type!, t.Indexes));
}
