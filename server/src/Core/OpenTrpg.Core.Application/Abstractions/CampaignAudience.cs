namespace OpenTrpg.Core.Application.Abstractions;

public sealed record CampaignAudience(bool Members, IReadOnlyCollection<Guid> Users)
{
    public static CampaignAudience Campaign { get; } = new(true, []);

    public static CampaignAudience Only(IReadOnlyCollection<Guid> userIds) => new(false, userIds);

    public static CampaignAudience CampaignAnd(IReadOnlyCollection<Guid> userIds) => new(true, userIds);

    public bool Reaches(Guid userId) => Members || Users.Contains(userId);
}
