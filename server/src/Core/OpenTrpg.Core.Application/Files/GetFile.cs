using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;

namespace OpenTrpg.Core.Application.Files;

public sealed class GetFileHandler(IFileRepository files, ICampaignAccess access, IFileStorage storage)
{
    public async Task<FileDownload> HandleAsync(Guid currentUserId, Guid fileId, CancellationToken cancellationToken = default)
    {
        var file = (await files.ListByIdsAsync([fileId], cancellationToken)).SingleOrDefault() ?? throw FileErrors.FileNotFound();
        if (file.CampaignId is { } campaignId && await access.GetRoleAsync(campaignId, currentUserId, cancellationToken) is null)
        {
            throw FileErrors.FileNotFound();
        }

        var content = storage.OpenRead(file.StoragePath) ?? throw FileErrors.FileNotFound();
        return new FileDownload(content, file.ContentType, file.FileName, $"\"{file.Sha256}\"", file.CreatedAt);
    }
}
