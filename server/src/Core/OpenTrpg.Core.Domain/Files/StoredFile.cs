using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Files;

public sealed class StoredFile : EntityBase
{
    public const int FileNameMaxLength = 255;
    public const int ContentTypeMaxLength = 100;
    public const int StoragePathMaxLength = 400;
    public const int Sha256Length = 64;

    private StoredFile()
    {
    }

    public Guid? CampaignId { get; private set; }

    public Guid? OwnerUserId { get; private set; }

    public string FileName { get; private set; } = string.Empty;

    public string ContentType { get; private set; } = string.Empty;

    public long SizeBytes { get; private set; }

    public string Sha256 { get; private set; } = string.Empty;

    public FileKind Kind { get; private set; }

    public string StoragePath { get; private set; } = string.Empty;

    public int? WidthPx { get; private set; }

    public int? HeightPx { get; private set; }

    public bool IsImage => ContentType.StartsWith("image/", StringComparison.Ordinal);

    public static StoredFile Create(
        Guid id,
        Guid? campaignId,
        Guid? ownerUserId,
        string fileName,
        string contentType,
        long sizeBytes,
        string sha256,
        FileKind kind,
        string storagePath,
        int? widthPx,
        int? heightPx,
        DateTimeOffset now)
    {
        if (kind.BelongsToCampaign() != (campaignId is not null))
        {
            throw DomainException.RuleViolation(Strings.FileScopeMismatch);
        }

        return new StoredFile
        {
            Id = id,
            CampaignId = campaignId,
            OwnerUserId = ownerUserId,
            FileName = fileName,
            ContentType = contentType,
            SizeBytes = sizeBytes,
            Sha256 = sha256,
            Kind = kind,
            StoragePath = storagePath,
            WidthPx = widthPx,
            HeightPx = heightPx,
            CreatedAt = now,
        };
    }
}
