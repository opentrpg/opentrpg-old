using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed class RestRequest : EntityBase
{
    public const int CommentMaxLength = 1000;

    public const int KindMaxLength = 16;

    private RestRequest()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid CharacterId { get; private set; }

    public Guid RequestedByUserId { get; private set; }

    public string Kind { get; private set; } = string.Empty;

    public string PayloadJson { get; private set; } = "{}";

    public RestRequestStatus Status { get; private set; }

    public DateTimeOffset RequestedAt { get; private set; }

    public Guid? ResolvedByUserId { get; private set; }

    public DateTimeOffset? ResolvedAt { get; private set; }

    public string? Comment { get; private set; }

    public bool IsPending => Status == RestRequestStatus.Pending;

    public static RestRequest Create(
        Guid campaignId,
        Guid characterId,
        Guid requestedByUserId,
        string kind,
        string payloadJson,
        DateTimeOffset now)
    {
        if (string.IsNullOrWhiteSpace(kind) || kind.Length > KindMaxLength)
        {
            throw DomainException.RuleViolation(Strings.RestRequestTypeInvalid);
        }

        return new RestRequest
        {
            CampaignId = campaignId,
            CharacterId = characterId,
            RequestedByUserId = requestedByUserId,
            Kind = kind,
            PayloadJson = string.IsNullOrWhiteSpace(payloadJson) ? "{}" : payloadJson,
            Status = RestRequestStatus.Pending,
            RequestedAt = now,
            CreatedAt = now,
        };
    }

    public void Approve(Guid resolvedByUserId, string? comment, DateTimeOffset now) =>
        Resolve(RestRequestStatus.Approved, resolvedByUserId, comment, now);

    public void Reject(Guid resolvedByUserId, string? comment, DateTimeOffset now) =>
        Resolve(RestRequestStatus.Rejected, resolvedByUserId, comment, now);

    public void Cancel(Guid actorUserId, DateTimeOffset now) =>
        Resolve(RestRequestStatus.Cancelled, actorUserId, null, now);

    private static string? NormalizeComment(string? comment)
    {
        var trimmed = comment?.Trim() ?? string.Empty;
        if (trimmed.Length > CommentMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.CommentTooLong, CommentMaxLength));
        }

        return trimmed.Length == 0 ? null : trimmed;
    }

    private void Resolve(RestRequestStatus status, Guid resolvedByUserId, string? comment, DateTimeOffset now)
    {
        if (Status != RestRequestStatus.Pending)
        {
            throw DomainException.Conflict(Strings.RestRequestNotPending);
        }

        var normalized = NormalizeComment(comment);
        Status = status;
        ResolvedByUserId = resolvedByUserId;
        ResolvedAt = now;
        Comment = normalized;
    }
}
