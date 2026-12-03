namespace OpenTrpg.Core.Domain.Campaigns;

public enum CampaignRole
{
    Player = 0,
    DM = 1,
    Owner = 2,
}

public static class CampaignRoleExtensions
{
    public static bool IsAtLeast(this CampaignRole role, CampaignRole minimum) => role >= minimum;
}
