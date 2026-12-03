using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed class ChangeRequest : EntityBase
{
    public const int CommentMaxLength = 1000;

    private ChangeRequest()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid CharacterId { get; private set; }

    public Guid RequestedByUserId { get; private set; }

    public string Type { get; private set; } = string.Empty;

    public string PayloadJson { get; private set; } = "{}";

    public string? BeforeJson { get; private set; }

    public ChangeRequestStatus Status { get; private set; }

    public Guid? ResolvedByUserId { get; private set; }

    public DateTimeOffset? ResolvedAt { get; private set; }

    public string? Comment { get; private set; }

    public bool IsPending => Status == ChangeRequestStatus.Pending;

    public static ChangeRequest Create(
        Guid campaignId,
        Guid characterId,
        Guid requestedByUserId,
        string type,
        string? payloadJson,
        DateTimeOffset now,
        string? beforeJson = null)
    {
        if (string.IsNullOrWhiteSpace(type) || type.Length > ChangeRequestTypes.MaxLength)
        {
            throw DomainException.RuleViolation(Strings.ChangeRequestTypeInvalid);
        }

        return new ChangeRequest
        {
            CampaignId = campaignId,
            CharacterId = characterId,
            RequestedByUserId = requestedByUserId,
            Type = type,
            PayloadJson = string.IsNullOrWhiteSpace(payloadJson) ? "{}" : payloadJson,
            BeforeJson = string.IsNullOrWhiteSpace(beforeJson) ? null : beforeJson,
            Status = ChangeRequestStatus.Pending,
            CreatedAt = now,
        };
    }

    public void Approve(Guid resolvedByUserId, string? comment, DateTimeOffset now)
    {
        EnsurePending();
        Resolve(ChangeRequestStatus.Approved, resolvedByUserId, NormalizeComment(comment), now);
    }

    public void Reject(Guid resolvedByUserId, string comment, DateTimeOffset now)
    {
        EnsurePending();
        var normalized = NormalizeComment(comment)
            ?? throw DomainException.RuleViolation(Strings.ChangeRequestRejectionReasonRequired);
        Resolve(ChangeRequestStatus.Rejected, resolvedByUserId, normalized, now);
    }

    public void Cancel(Guid actorUserId, DateTimeOffset now)
    {
        if (actorUserId != RequestedByUserId)
        {
            throw DomainException.Forbidden(Strings.ChangeRequestOnlyRequesterCanCancel);
        }

        EnsurePending();
        Resolve(ChangeRequestStatus.Cancelled, actorUserId, null, now);
    }

    private static string? NormalizeComment(string? comment)
    {
        var trimmed = comment?.Trim() ?? string.Empty;
        if (trimmed.Length > CommentMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.CommentTooLong, CommentMaxLength));
        }

        return trimmed.Length == 0 ? null : trimmed;
    }

    private void EnsurePending()
    {
        if (Status != ChangeRequestStatus.Pending)
        {
            throw DomainException.Conflict(Strings.ChangeRequestNotPending);
        }
    }

    private void Resolve(ChangeRequestStatus status, Guid resolvedByUserId, string? comment, DateTimeOffset now)
    {
        Status = status;
        ResolvedByUserId = resolvedByUserId;
        ResolvedAt = now;
        Comment = comment;
    }
}
