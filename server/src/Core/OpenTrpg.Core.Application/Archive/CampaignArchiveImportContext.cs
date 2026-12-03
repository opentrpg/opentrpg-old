using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Archive;

public sealed class CampaignArchiveImportContext(Guid campaignId, Guid importerUserId, DateTimeOffset now, IReadOnlyList<ArchiveMember> members)
{
    private readonly Dictionary<string, Dictionary<Guid, Guid>> _ids = new(StringComparer.Ordinal);
    private readonly Dictionary<string, ArchiveMember> _members = members
        .GroupBy(m => m.ExportId, StringComparer.Ordinal)
        .ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);

    private readonly List<string> _warnings = [];

    public Guid CampaignId { get; } = campaignId;

    public Guid ImporterUserId { get; } = importerUserId;

    public DateTimeOffset Now { get; } = now;

    public IReadOnlyList<string> Warnings => _warnings;

    public Dictionary<string, int> Counts { get; } = new(StringComparer.Ordinal);

    public string? MemberName(string? exportId) =>
        exportId is not null && _members.TryGetValue(exportId, out var member) && member.DisplayName.Length > 0 ? member.DisplayName : null;

    public Guid MapNew(string table, Guid oldId)
    {
        var map = MapOf(table);
        if (oldId == Guid.Empty || map.ContainsKey(oldId))
        {
            throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveDuplicateIds, table));
        }

        var id = Guid.NewGuid();
        map[oldId] = id;
        return id;
    }

    public void MapExisting(string table, Guid oldId, Guid existingId) => MapOf(table)[oldId] = existingId;

    public Guid? Find(string table, Guid oldId) =>
        _ids.TryGetValue(table, out var map) && map.TryGetValue(oldId, out var id) ? id : null;

    public Guid Require(string table, Guid oldId) =>
        Find(table, oldId) ?? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveBrokenReference, table));

    public void Warn(string message)
    {
        if (!_warnings.Contains(message, StringComparer.Ordinal))
        {
            _warnings.Add(message);
        }
    }

    public void Count(string kind, int amount = 1) => Counts[kind] = Counts.GetValueOrDefault(kind) + amount;

    private Dictionary<Guid, Guid> MapOf(string table)
    {
        if (!_ids.TryGetValue(table, out var map))
        {
            map = [];
            _ids[table] = map;
        }

        return map;
    }
}
