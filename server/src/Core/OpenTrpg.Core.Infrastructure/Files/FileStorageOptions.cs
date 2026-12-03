namespace OpenTrpg.Core.Infrastructure.Files;

public sealed class FileStorageOptions
{
    public const string SectionName = "FileStorage";

    public string RootPath { get; set; } = "data/files";

    public int MaxUploadMegabytes { get; set; } = 200;
}
