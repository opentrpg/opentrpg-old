using OpenTrpg.Core.Domain.Files;

namespace OpenTrpg.Core.Application.Files;

public sealed record StoredFileDto(Guid Id, string FileName, string ContentType, long SizeBytes, string Url)
{
    public static StoredFileDto From(StoredFile file) => new(file.Id, file.FileName, file.ContentType, file.SizeBytes, FileUrls.For(file.Id));
}

public sealed record FileDownload(Stream Content, string ContentType, string FileName, string ETag, DateTimeOffset LastModified);
