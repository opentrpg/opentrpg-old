using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Campaigns;

public sealed partial class Campaign : EntityBase
{
    public CampaignMember AddMember(Guid actorUserId, Guid userId, CampaignRole role, DateTimeOffset now)
    {
        var actor = RequireActor(actorUserId, CampaignRole.DM, Strings.CampaignOnlyDmCanAddMembers);
        EnsureAssignable(role);

        if (role == CampaignRole.DM && actor.Role != CampaignRole.Owner)
        {
            throw DomainException.Forbidden(Strings.CampaignOnlyOwnerCanAddDms);
        }

        if (FindMember(userId) is not null)
        {
            throw DomainException.Conflict(Strings.CampaignUserAlreadyMember);
        }

        var member = CampaignMember.Create(Id, userId, role, now);
        _members.Add(member);
        return member;
    }

    public CampaignInvitation Invite(Guid actorUserId, Guid userId, CampaignRole role, DateTimeOffset now)
    {
        var actor = RequireActor(actorUserId, CampaignRole.DM, Strings.CampaignOnlyDmCanInvite);
        EnsureAssignable(role);

        if (role == CampaignRole.DM && actor.Role != CampaignRole.Owner)
        {
            throw DomainException.Forbidden(Strings.CampaignOnlyOwnerCanInviteDms);
        }

        if (FindMember(userId) is not null)
        {
            throw DomainException.Conflict(Strings.CampaignUserAlreadyMember);
        }

        return CampaignInvitation.Create(Id, userId, role, actorUserId, now);
    }

    public CampaignMember AcceptInvitation(CampaignInvitation invitation, DateTimeOffset now)
    {
        if (invitation.CampaignId != Id)
        {
            throw DomainException.RuleViolation(Strings.CampaignInvitationWrongCampaign);
        }

        if (FindMember(invitation.UserId) is not null)
        {
            throw DomainException.Conflict(Strings.CampaignYouAreAlreadyMember);
        }

        var member = CampaignMember.Create(Id, invitation.UserId, invitation.Role, now);
        _members.Add(member);
        UpdatedAt = now;
        return member;
    }

    public CampaignMember ChangeRole(Guid actorUserId, Guid userId, CampaignRole role)
    {
        RequireActor(actorUserId, CampaignRole.Owner, Strings.CampaignOnlyOwnerCanChangeRoles);
        EnsureAssignable(role);

        var member = FindMember(userId) ?? throw MemberNotFound();
        if (member.Role == CampaignRole.Owner)
        {
            throw DomainException.RuleViolation(Strings.CampaignOwnerRoleCannotChange);
        }

        member.ChangeRole(role);
        return member;
    }

    public void RemoveMember(Guid actorUserId, Guid userId)
    {
        var actor = RequireActor(actorUserId, CampaignRole.DM, Strings.CampaignOnlyDmCanRemoveMembers);

        var member = FindMember(userId) ?? throw MemberNotFound();
        if (member.Role == CampaignRole.Owner)
        {
            throw DomainException.RuleViolation(Strings.CampaignOwnerCannotBeRemoved);
        }

        if (actor.Role != CampaignRole.Owner && member.Role != CampaignRole.Player)
        {
            throw DomainException.Forbidden(Strings.CampaignDmCanOnlyRemovePlayers);
        }

        _members.Remove(member);
    }

    public void Leave(Guid userId)
    {
        var member = FindMember(userId) ?? throw MemberNotFound();
        if (member.Role == CampaignRole.Owner)
        {
            throw DomainException.RuleViolation(Strings.CampaignOwnerCannotLeave);
        }

        _members.Remove(member);
    }

    public OwnershipTransfer TransferOwnership(Guid actorUserId, Guid toUserId, CampaignRole previousOwnerNewRole, DateTimeOffset now)
    {
        var actor = RequireActor(actorUserId, CampaignRole.Owner, Strings.CampaignOnlyOwnerCanTransfer);

        if (previousOwnerNewRole is not (CampaignRole.DM or CampaignRole.Player))
        {
            throw DomainException.RuleViolation(Strings.CampaignKeptRoleInvalid);
        }

        if (toUserId == actorUserId)
        {
            throw DomainException.RuleViolation(Strings.CampaignCannotTransferToSelf);
        }

        var target = FindMember(toUserId)
            ?? throw DomainException.RuleViolation(Strings.CampaignNewOwnerMustBeMember);

        target.ChangeRole(CampaignRole.Owner);
        actor.ChangeRole(previousOwnerNewRole);
        OwnerId = toUserId;
        UpdatedAt = now;

        return OwnershipTransfer.Create(Id, actorUserId, toUserId, previousOwnerNewRole, now);
    }

    private CampaignMember RequireActor(Guid actorUserId, CampaignRole minimum, string forbiddenMessage)
    {
        var actor = FindMember(actorUserId) ?? throw DomainException.Forbidden(Strings.CampaignNotMember);
        return actor.Role.IsAtLeast(minimum) ? actor : throw DomainException.Forbidden(forbiddenMessage);
    }

    private static void EnsureAssignable(CampaignRole role)
    {
        if (role is not (CampaignRole.DM or CampaignRole.Player))
        {
            throw DomainException.RuleViolation(Strings.CampaignRoleInvalid);
        }
    }

    private static DomainException MemberNotFound() => DomainException.NotFound(Strings.CampaignUserNotMember);
}
