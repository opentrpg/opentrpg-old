using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Campaigns;

public static class CampaignRoles
{
    public static string AssignableMessage => Strings.CampaignRoleAssignable;

    public static bool TryParseAssignable(string? value, out CampaignRole role)
    {
        switch (value)
        {
            case nameof(CampaignRole.DM):
                role = CampaignRole.DM;
                return true;
            case nameof(CampaignRole.Player):
                role = CampaignRole.Player;
                return true;
            default:
                role = default;
                return false;
        }
    }

    public static bool IsAssignable(string? value) => TryParseAssignable(value, out _);

    public static CampaignRole ParseAssignable(string value) =>
        TryParseAssignable(value, out var role) ? role : throw new ArgumentOutOfRangeException(nameof(value), value, null);
}
