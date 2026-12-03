using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Archive;

public sealed class CampaignArchiveExportContext(Guid campaignId, string systemId)
{
    private readonly Dictionary<Guid, ArchiveMember> _users = [];

    public Guid CampaignId { get; } = campaignId;

    public string SystemId { get; } = systemId;

    public IReadOnlyCollection<ArchiveMember> Members => _users.Values;

    public IReadOnlyList<Guid> UnnamedUsers => _users.Where(u => u.Value.DisplayName.Length == 0).Select(u => u.Key).ToList();

    public void AddMember(Guid userId, string displayName, string role) =>
        _users[userId] = new ArchiveMember(NextId(), displayName, role);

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

    public void NameUsers(IReadOnlyDictionary<Guid, string> names)
    {
        foreach (var id in UnnamedUsers)
        {
            _users[id] = _users[id] with { DisplayName = names.GetValueOrDefault(id) ?? Strings.ArchiveFormerMember };
        }
    }

    private string NextId() => $"u{_users.Count + 1}";
}
