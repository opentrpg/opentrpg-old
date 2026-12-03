using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Files;

public static class FileErrors
{
    public static AppException FileNotFound() => AppException.NotFound(Strings.FileNotFound);
}

public static class FileUrls
{
    public static string For(Guid fileId) => $"/api/v1/files/{fileId}";

    public static string? For(Guid? fileId) => fileId is { } id ? For(id) : null;
}
