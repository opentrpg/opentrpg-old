
namespace OpenTrpg.Core.Application.Users;

public sealed record UsersExportDto(string Format, int Version, DateTimeOffset ExportedAt, IReadOnlyList<UserExportEntry> Users);

public sealed record UserExportEntry(string Email, string DisplayName, string Role, bool IsActive, bool NotificationsEnabled, string? Language);

public sealed record UserImportCreate(string Email, string DisplayName, string Role, bool IsActive);

public sealed record UserImportSkip(string Email, string Reason);

public sealed record UserImportInvalid(int Index, string? Email, string Reason);

public sealed record UserImportReportDto(
    bool DryRun,
    IReadOnlyList<UserImportCreate> Create,
    IReadOnlyList<UserImportSkip> Skip,
    IReadOnlyList<UserImportInvalid> Invalid,
    int EmailsSent,
    int EmailsFailed);

public static class UserArchiveFormat
{
    public const string Format = "opentrpg-users";
    public const int Version = 2;

    public const long MaxBytes = 5L * 1024 * 1024;

    public const int MaxUsers = 10_000;

    public const int MaxDepth = 16;
}
