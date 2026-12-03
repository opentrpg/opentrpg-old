using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Application.Files;

public sealed class FileCleanup(IFileRepository files, IFileStorage storage, IUnitOfWork unitOfWork, ILogger<FileCleanup> logger)
{
    public async Task ReleaseAsync(IEnumerable<Guid?> fileIds, CancellationToken cancellationToken = default)
    {
        var paths = new List<string>();
        foreach (var id in fileIds.OfType<Guid>().Distinct())
        {
            var file = await files.GetAsync(id, cancellationToken);
            if (file is null || file.OwnerUserId is null || await files.IsReferencedAsync(id, cancellationToken))
            {
                continue;
            }

            files.Remove(file);
            paths.Add(file.StoragePath);
        }

        if (paths.Count == 0)
        {
            return;
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await DeleteFromDiskAsync(paths);
    }

    public async Task DeleteFromDiskAsync(IEnumerable<string> storagePaths)
    {
        foreach (var path in storagePaths)
        {
            try
            {
                await storage.DeleteAsync(path, CancellationToken.None);
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
            {
                logger.LogWarning(exception, "Could not delete stored file {StoragePath}.", path);
            }
        }
    }
}
