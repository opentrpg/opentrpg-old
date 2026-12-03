using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Common;

namespace OpenTrpg.Core.Application.Campaigns;

public static class CampaignErrors
{
    public static AppException CampaignNotFound() => AppException.NotFound(Strings.CampaignNotFound);

    public static AppException InsufficientRole() => AppException.Forbidden(Strings.CampaignInsufficientRole);
}
