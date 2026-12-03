namespace OpenTrpg.Core.Domain.Files;

public enum FileKind
{
    MapImage,
    Portrait,
    LoreAttachment,
    LibraryDocument,
    AppRelease,
}

public static class FileKindExtensions
{
    public static bool BelongsToCampaign(this FileKind kind) => kind is FileKind.MapImage or FileKind.Portrait or FileKind.LoreAttachment;
}
