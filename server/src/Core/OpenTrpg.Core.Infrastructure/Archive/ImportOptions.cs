using Microsoft.Extensions.Options;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Archive;

namespace OpenTrpg.Core.Infrastructure.Archive;

public sealed class ImportOptions
{
    public const string SectionName = "Import";

    public int MaxCampaignArchiveMb { get; set; } = 512;

    public int MaxCampaignArchiveUncompressedMb { get; set; } = 2048;

    public int MaxCampaignArchiveJsonMb { get; set; } = 64;
}

internal sealed class CampaignArchiveLimits(IOptions<ImportOptions> options, IFileStorage storage) : ICampaignArchiveLimits
{
    private const long Megabyte = 1024L * 1024L;

    public long MaxArchiveBytes => options.Value.MaxCampaignArchiveMb * Megabyte;

    public long MaxUncompressedBytes => options.Value.MaxCampaignArchiveUncompressedMb * Megabyte;

    public long MaxJsonBytes => options.Value.MaxCampaignArchiveJsonMb * Megabyte;

    public long MaxFileBytes => Math.Min(storage.MaxUploadBytes, MaxUncompressedBytes);
}
