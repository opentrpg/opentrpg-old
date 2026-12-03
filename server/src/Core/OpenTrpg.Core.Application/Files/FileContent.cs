using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Files;

namespace OpenTrpg.Core.Application.Files;

public enum DetectedFileType
{
    Png,
    Jpeg,
    WebP,
    Pdf,
    Zip,
}

public static class FileContent
{
    public const string Png = "image/png";
    public const string Jpeg = "image/jpeg";
    public const string WebP = "image/webp";
    public const string Pdf = "application/pdf";
    public const string Apk = "application/vnd.android.package-archive";

    public static DetectedFileType? Detect(Stream stream)
    {
        Span<byte> head = stackalloc byte[12];
        stream.Position = 0;
        var read = stream.ReadAtLeast(head, head.Length, throwOnEndOfStream: false);
        stream.Position = 0;
        var bytes = head[..read];

        if (bytes.StartsWith(ImageHeaderReader.PngSignature))
        {
            return DetectedFileType.Png;
        }

        if (bytes.Length >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF)
        {
            return DetectedFileType.Jpeg;
        }

        if (bytes.Length >= 12 && bytes[..4].SequenceEqual("RIFF"u8) && bytes[8..12].SequenceEqual("WEBP"u8))
        {
            return DetectedFileType.WebP;
        }

        if (bytes.StartsWith("%PDF-"u8))
        {
            return DetectedFileType.Pdf;
        }

        if (bytes.StartsWith("PK\x03\x04"u8))
        {
            return DetectedFileType.Zip;
        }

        return null;
    }

    public static string? ContentTypeFor(FileKind kind, DetectedFileType? detected) => (kind, detected) switch
    {
        (FileKind.MapImage or FileKind.Portrait or FileKind.LoreAttachment, DetectedFileType.Png) => Png,
        (FileKind.MapImage or FileKind.Portrait or FileKind.LoreAttachment, DetectedFileType.Jpeg) => Jpeg,
        (FileKind.MapImage or FileKind.Portrait or FileKind.LoreAttachment, DetectedFileType.WebP) => WebP,
        (FileKind.LoreAttachment or FileKind.LibraryDocument, DetectedFileType.Pdf) => Pdf,
        (FileKind.AppRelease, DetectedFileType.Zip) => Apk,
        _ => null,
    };

    public static string ExtensionFor(string contentType) => contentType switch
    {
        Png => ".png",
        Jpeg => ".jpg",
        WebP => ".webp",
        Pdf => ".pdf",
        Apk => ".apk",
        _ => string.Empty,
    };

    public static string NotAllowedMessage(FileKind kind) => kind switch
    {
        FileKind.MapImage or FileKind.Portrait => Strings.FileMustBeImage,
        FileKind.LoreAttachment => Strings.FileMustBeImageOrPdf,
        FileKind.LibraryDocument => Strings.FileMustBePdf,
        _ => Strings.FileMustBeApk,
    };
}
