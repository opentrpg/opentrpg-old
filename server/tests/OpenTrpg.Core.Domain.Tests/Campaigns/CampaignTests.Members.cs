using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Core.Domain.Tests.Campaigns;

public partial class CampaignTests
{
    [Fact]
    public void AddMember_enforces_who_can_add_which_role()
    {
        var campaign = NewCampaign();
        var newcomer = Guid.NewGuid();

        AssertKind(DomainErrorKind.Forbidden, () => campaign.AddMember(_dm, newcomer, CampaignRole.DM, Now));
        AssertKind(DomainErrorKind.Forbidden, () => campaign.AddMember(_player, newcomer, CampaignRole.Player, Now));
        AssertKind(DomainErrorKind.Forbidden, () => campaign.AddMember(_outsider, newcomer, CampaignRole.Player, Now));
        AssertKind(DomainErrorKind.RuleViolation, () => campaign.AddMember(_owner, newcomer, CampaignRole.Owner, Now));
        AssertKind(DomainErrorKind.Conflict, () => campaign.AddMember(_owner, _player, CampaignRole.Player, Now));

        var member = campaign.AddMember(_dm, newcomer, CampaignRole.Player, Now);
        Assert.Equal((newcomer, CampaignRole.Player), (member.UserId, member.Role));
        Assert.Equal(4, campaign.Members.Count);
    }

    [Fact]
    public void ChangeRole_is_owner_only_and_never_touches_the_owner()
    {
        var campaign = NewCampaign();

        AssertKind(DomainErrorKind.Forbidden, () => campaign.ChangeRole(_dm, _player, CampaignRole.DM));
        AssertKind(DomainErrorKind.RuleViolation, () => campaign.ChangeRole(_owner, _owner, CampaignRole.DM));
        AssertKind(DomainErrorKind.RuleViolation, () => campaign.ChangeRole(_owner, _dm, CampaignRole.Owner));
        AssertKind(DomainErrorKind.NotFound, () => campaign.ChangeRole(_owner, _outsider, CampaignRole.DM));

        campaign.ChangeRole(_owner, _player, CampaignRole.DM);
        campaign.ChangeRole(_owner, _dm, CampaignRole.Player);
        Assert.Equal(CampaignRole.DM, campaign.RoleOf(_player));
        Assert.Equal(CampaignRole.Player, campaign.RoleOf(_dm));
    }

    [Fact]
    public void RemoveMember_rules()
    {
        var campaign = NewCampaign();
        var otherDm = Guid.NewGuid();
        campaign.AddMember(_owner, otherDm, CampaignRole.DM, Now);

        AssertKind(DomainErrorKind.RuleViolation, () => campaign.RemoveMember(_owner, _owner));
        AssertKind(DomainErrorKind.RuleViolation, () => campaign.RemoveMember(_dm, _owner));
        AssertKind(DomainErrorKind.Forbidden, () => campaign.RemoveMember(_dm, otherDm));
        AssertKind(DomainErrorKind.Forbidden, () => campaign.RemoveMember(_player, _dm));
        AssertKind(DomainErrorKind.NotFound, () => campaign.RemoveMember(_owner, _outsider));

        campaign.RemoveMember(_dm, _player);
        campaign.RemoveMember(_owner, otherDm);
        Assert.Null(campaign.RoleOf(_player));
        Assert.Null(campaign.RoleOf(otherDm));
        Assert.Equal(2, campaign.Members.Count);
    }

    [Fact]
    public void Leave_is_allowed_to_everyone_but_the_owner()
    {
        var campaign = NewCampaign();

        AssertKind(DomainErrorKind.RuleViolation, () => campaign.Leave(_owner));
        AssertKind(DomainErrorKind.NotFound, () => campaign.Leave(_outsider));

        campaign.Leave(_dm);
        campaign.Leave(_player);
        Assert.Equal(_owner, Assert.Single(campaign.Members).UserId);
    }

    [Fact]
    public void TransferOwnership_swaps_roles_and_returns_the_record()
    {
        var campaign = NewCampaign();
        var later = Now.AddHours(1);

        var transfer = campaign.TransferOwnership(_owner, _player, CampaignRole.DM, later);

        Assert.Equal(_player, campaign.OwnerId);
        Assert.Equal(later, campaign.UpdatedAt);
        Assert.Equal(CampaignRole.Owner, campaign.RoleOf(_player));
        Assert.Equal(CampaignRole.DM, campaign.RoleOf(_owner));
        Assert.Single(campaign.Members, m => m.Role == CampaignRole.Owner);
        Assert.Equal(
            (campaign.Id, _owner, _player, CampaignRole.DM, later),
            (transfer.CampaignId, transfer.FromUserId, transfer.ToUserId, transfer.PreviousOwnerNewRole, transfer.TransferredAt));
    }

    [Fact]
    public void TransferOwnership_rules()
    {
        var campaign = NewCampaign();

        AssertKind(DomainErrorKind.Forbidden, () => campaign.TransferOwnership(_dm, _player, CampaignRole.DM, Now));
        AssertKind(DomainErrorKind.RuleViolation, () => campaign.TransferOwnership(_owner, _owner, CampaignRole.DM, Now));
        AssertKind(DomainErrorKind.RuleViolation, () => campaign.TransferOwnership(_owner, _outsider, CampaignRole.DM, Now));
        AssertKind(DomainErrorKind.RuleViolation, () => campaign.TransferOwnership(_owner, _dm, CampaignRole.Owner, Now));
        Assert.Equal(_owner, campaign.OwnerId);
    }
}
