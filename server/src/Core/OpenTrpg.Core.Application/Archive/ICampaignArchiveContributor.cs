using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Archive;

/// <summary>
/// What a game system adds to the campaign archive (<c>system/&lt;systemId&gt;.json</c>): its campaign rules, the system part
/// of the characters and anything else it stores per campaign. The core exports and imports its own data; a system
/// without contributor simply adds nothing (its campaigns still travel with the core data).
/// </summary>
public interface ICampaignArchiveContributor
{
    /// <summary>The game system it serves (<c>Campaign.SystemId</c>).</summary>
    string SystemId { get; }

    /// <summary>
    /// The system data of the campaign as a JSON object. References to users go through
    /// <see cref="CampaignArchiveExportContext.UserRef"/>; references to core entities keep their ids, which the import
    /// rewrites with the id map.
    /// </summary>
    Task<JsonObject> ExportAsync(CampaignArchiveExportContext context, CancellationToken cancellationToken = default);

    /// <summary>
    /// Builds, without saving, the system entities of the new campaign from <paramref name="data"/>: every id is new and
    /// every reference goes through the id map of <paramref name="context"/> (the core ids are already mapped). Throws
    /// <see cref="CampaignArchiveErrors.Invalid"/> on data it cannot accept. The caller saves the entities together with
    /// the core ones, in one transaction, or discards them in a dry run.
    /// </summary>
    Task<IReadOnlyList<object>> ImportAsync(JsonObject data, CampaignArchiveImportContext context, CancellationToken cancellationToken = default);
}

/// <summary>A user named in the archive: never the email nor the id, only a stable export id, the name and the role.</summary>
/// <param name="ExportId"><c>u1</c>, <c>u2</c>…, unique within the archive.</param>
/// <param name="Role">Role in the campaign (Owner, DM, Player), or null for someone who is no longer a member.</param>
public sealed record ArchiveMember(string ExportId, string DisplayName, string? Role);

/// <summary>State shared by the core and the game system while a campaign is exported.</summary>
public sealed class CampaignArchiveExportContext(Guid campaignId, string systemId)
{
    private readonly Dictionary<Guid, ArchiveMember> _users = [];

    public Guid CampaignId { get; } = campaignId;

    public string SystemId { get; } = systemId;

    public IReadOnlyCollection<ArchiveMember> Members => _users.Values;

    /// <summary>Ids of the users referenced without a known name yet (they left the campaign); filled by <see cref="NameUsers"/>.</summary>
    public IReadOnlyList<Guid> UnnamedUsers => _users.Where(u => u.Value.DisplayName.Length == 0).Select(u => u.Key).ToList();

    public void AddMember(Guid userId, string displayName, string role) =>
        _users[userId] = new ArchiveMember(NextId(), displayName, role);

    /// <summary>The export id of the user (registered on first use), or null for no user.</summary>
    public string? UserRef(Guid? userId)
    {
        if (userId is not { } id)
        {
            return null;
        }

        if (!_users.TryGetValue(id, out var member))
        {
            member = new ArchiveMember(NextId(), string.Empty, null);
            _users[id] = member;
        }

        return member.ExportId;
    }

    /// <summary>Gives the users who are no longer members their display name (unknown users keep a neutral name).</summary>
    public void NameUsers(IReadOnlyDictionary<Guid, string> names)
    {
        foreach (var id in UnnamedUsers)
        {
            _users[id] = _users[id] with { DisplayName = names.GetValueOrDefault(id) ?? "Antiguo miembro" };
        }
    }

    private string NextId() => $"u{_users.Count + 1}";
}

/// <summary>
/// State shared by the core and the game system while a campaign is imported: the new campaign, the importer (who
/// becomes its owner and stands in for every user of the archive), the members of the archive, the id map from the
/// old ids to the new ones (per table) and the warnings and counts shown to the importer.
/// </summary>
public sealed class CampaignArchiveImportContext(Guid campaignId, Guid importerUserId, DateTimeOffset now, IReadOnlyList<ArchiveMember> members)
{
    private readonly Dictionary<string, Dictionary<Guid, Guid>> _ids = new(StringComparer.Ordinal);
    private readonly Dictionary<string, ArchiveMember> _members = members
        .GroupBy(m => m.ExportId, StringComparer.Ordinal)
        .ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);

    private readonly List<string> _warnings = [];

    /// <summary>Id of the new campaign.</summary>
    public Guid CampaignId { get; } = campaignId;

    /// <summary>The user who imports: owner of the new campaign and author of whatever needs a user.</summary>
    public Guid ImporterUserId { get; } = importerUserId;

    public DateTimeOffset Now { get; } = now;

    public IReadOnlyList<string> Warnings => _warnings;

    /// <summary>Number of rows per table (or per kind of data) that the import creates.</summary>
    public Dictionary<string, int> Counts { get; } = new(StringComparer.Ordinal);

    /// <summary>Display name of a member of the archive by its export id, or null when unknown.</summary>
    public string? MemberName(string? exportId) =>
        exportId is not null && _members.TryGetValue(exportId, out var member) && member.DisplayName.Length > 0 ? member.DisplayName : null;

    /// <summary>Gives <paramref name="oldId"/> of <paramref name="table"/> a new id (a repeated old id is an invalid archive).</summary>
    public Guid MapNew(string table, Guid oldId)
    {
        var map = MapOf(table);
        if (oldId == Guid.Empty || map.ContainsKey(oldId))
        {
            throw CampaignArchiveErrors.Invalid($"El archivo tiene ids repetidos o vacíos en «{table}».");
        }

        var id = Guid.NewGuid();
        map[oldId] = id;
        return id;
    }

    /// <summary>Registers an existing id for <paramref name="oldId"/> (for example a document already in the library).</summary>
    public void MapExisting(string table, Guid oldId, Guid existingId) => MapOf(table)[oldId] = existingId;

    /// <summary>The new id of <paramref name="oldId"/> in <paramref name="table"/>, or null when it was not imported.</summary>
    public Guid? Find(string table, Guid oldId) =>
        _ids.TryGetValue(table, out var map) && map.TryGetValue(oldId, out var id) ? id : null;

    /// <summary>The new id of a reference that must exist; a dangling one is an invalid archive.</summary>
    public Guid Require(string table, Guid oldId) =>
        Find(table, oldId) ?? throw CampaignArchiveErrors.Invalid($"El archivo tiene una referencia rota a «{table}».");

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
