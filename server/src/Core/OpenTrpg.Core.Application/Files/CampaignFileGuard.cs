using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Files;

namespace OpenTrpg.Core.Application.Files;

public sealed class CampaignFileGuard(IFileRepository files)
{
    public async Task<StoredFile> RequireAsync(Guid campaignId, Guid fileId, FileKind kind, string field, string message, bool imageOnly, CancellationToken cancellationToken)
    {
        var file = (await files.ListByIdsAsync([fileId], cancellationToken)).SingleOrDefault();
        if (file is null || file.CampaignId != campaignId || file.Kind != kind || (imageOnly && !file.IsImage))
        {
            throw AppException.Validation(field, message);
        }

        return file;
    }
}
