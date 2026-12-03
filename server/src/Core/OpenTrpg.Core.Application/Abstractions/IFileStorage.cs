namespace OpenTrpg.Core.Application.Abstractions;

public sealed record SavedFile(string StoragePath, long SizeBytes, string Sha256);

public interface IFileStorage
{
    long MaxUploadBytes { get; }

    Task<SavedFile> SaveAsync(Guid fileId, string extension, Stream content, DateTimeOffset now, CancellationToken cancellationToken = default);

    Stream? OpenRead(string storagePath);

    Task DeleteAsync(string storagePath, CancellationToken cancellationToken = default);
}
