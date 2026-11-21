using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Users;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Application.Users;

// Phase 39A: the users of an instance travel to another one as a JSON file, never with their password hash, tokens,
// last login or internal ids. In the destination they get the setup email and choose a password.

/// <summary>Body of <c>GET /api/v1/admin/users/export</c> (<see cref="UserArchiveFormat.Format"/>, version 1).</summary>
public sealed record UsersExportDto(string Format, int Version, DateTimeOffset ExportedAt, IReadOnlyList<UserExportEntry> Users);

/// <summary>A user as exported: only what the destination needs to recreate the account.</summary>
public sealed record UserExportEntry(string Email, string DisplayName, string Role, bool IsActive, bool NotificationsEnabled);

/// <summary>A user the import creates (or would create in a dry run).</summary>
public sealed record UserImportCreate(string Email, string DisplayName, string Role, bool IsActive);

/// <summary>A user the import leaves alone: its email already exists or is repeated in the file.</summary>
public sealed record UserImportSkip(string Email, string Reason);

/// <summary>An entry of the file that cannot be imported (Spanish reason). <paramref name="Index"/> is its position in <c>users</c>.</summary>
public sealed record UserImportInvalid(int Index, string? Email, string Reason);

/// <summary>Report of <c>POST /api/v1/admin/users/import</c>: what is (or would be) created, skipped or rejected.</summary>
/// <param name="DryRun">True when nothing was written.</param>
/// <param name="EmailsSent">Setup emails sent (0 in a dry run or with <c>sendEmails=false</c>).</param>
/// <param name="EmailsFailed">Setup emails that could not be sent; the admin resends them from the user list.</param>
public sealed record UserImportReportDto(
    bool DryRun,
    IReadOnlyList<UserImportCreate> Create,
    IReadOnlyList<UserImportSkip> Skip,
    IReadOnlyList<UserImportInvalid> Invalid,
    int EmailsSent,
    int EmailsFailed);

/// <summary>Constants and limits of the users file.</summary>
public static class UserArchiveFormat
{
    public const string Format = "opentrpg-users";
    public const int Version = 1;

    /// <summary>Largest file accepted by the import (5 MB).</summary>
    public const long MaxBytes = 5L * 1024 * 1024;

    public const int MaxUsers = 10_000;

    /// <summary>Nesting allowed when parsing the file (the format needs 3 levels).</summary>
    public const int MaxDepth = 16;
}

/// <summary>Exports the users of the instance, or only the members of a campaign. Admin only (checked by the endpoint).</summary>
public sealed class ExportUsersHandler(
    IUserRepository users,
    ICampaignRepository campaigns,
    IDateTimeProvider clock,
    ILogger<ExportUsersHandler> logger)
{
    public async Task<UsersExportDto> HandleAsync(Guid adminUserId, Guid? campaignId, CancellationToken cancellationToken = default)
    {
        IReadOnlyCollection<Guid>? ids = null;
        if (campaignId is { } id)
        {
            _ = await campaigns.GetByIdAsync(id, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
            ids = (await campaigns.ListMembersAsync(id, cancellationToken)).Select(m => m.UserId).ToList();
        }

        var list = await users.ListForExportAsync(ids, cancellationToken);
        var entries = list
            .Select(u => new UserExportEntry(u.Email, u.DisplayName, u.Role.ToString(), u.IsActive, u.NotificationsEnabled))
            .ToList();

        // Who exported and how many, never which users.
        logger.LogInformation("Admin {AdminUserId} exported {UserCount} users (campaign filter: {HasCampaignFilter}).", adminUserId, entries.Count, campaignId is not null);
        return new UsersExportDto(UserArchiveFormat.Format, UserArchiveFormat.Version, clock.UtcNow, entries);
    }
}

/// <summary>
/// Imports a users file in two steps: <c>dryRun</c> reports what would happen; otherwise the new users are created
/// without password (same rules as <see cref="CreateUserHandler"/>) with a setup token each, in one save, and the
/// setup emails are sent afterwards when <c>sendEmails</c> is on. Existing emails are never touched.
/// </summary>
public sealed class ImportUsersHandler(
    IUserRepository users,
    IPasswordTokenRepository passwordTokens,
    ITokenService tokens,
    IAccountEmailService emails,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    ILogger<ImportUsersHandler> logger)
{
    private static readonly CreateUserRequestValidator Validator = new();

    /// <param name="content">The file (at most <see cref="UserArchiveFormat.MaxBytes"/>; the endpoint enforces it while reading).</param>
    public async Task<UserImportReportDto> HandleAsync(
        Guid adminUserId, ReadOnlyMemory<byte> content, bool dryRun, bool sendEmails, CancellationToken cancellationToken = default)
    {
        var entries = Parse(content);

        var create = new List<(UserImportCreate Report, bool NotificationsEnabled)>();
        var skip = new List<UserImportSkip>();
        var invalid = new List<UserImportInvalid>();
        var seen = new HashSet<string>(StringComparer.Ordinal);
        var valid = new List<(int Index, string Email, string DisplayName, string Role, bool IsActive, bool Notifications)>();

        for (var i = 0; i < entries.Count; i++)
        {
            var entry = entries[i];
            if (entry.ValueKind != JsonValueKind.Object)
            {
                invalid.Add(new UserImportInvalid(i, null, "La entrada no es un objeto."));
                continue;
            }

            var email = ReadString(entry, "email");
            var displayName = ReadString(entry, "displayName");
            var role = ReadString(entry, "role") ?? nameof(UserRole.User);
            if (!TryReadBool(entry, "isActive", true, out var isActive) || !TryReadBool(entry, "notificationsEnabled", true, out var notifications))
            {
                invalid.Add(new UserImportInvalid(i, email, "isActive y notificationsEnabled deben ser verdadero o falso."));
                continue;
            }

            var validation = Validator.Validate(new CreateUserRequest(email ?? string.Empty, displayName ?? string.Empty, role));
            if (!validation.IsValid)
            {
                invalid.Add(new UserImportInvalid(i, email, validation.Errors[0].ErrorMessage));
                continue;
            }

            var normalized = User.NormalizeEmail(email!);
            if (!seen.Add(normalized))
            {
                skip.Add(new UserImportSkip(normalized, "El correo está repetido en el archivo; cuenta una sola vez."));
                continue;
            }

            valid.Add((i, normalized, displayName!.Trim(), role, isActive, notifications));
        }

        var existing = await users.FindExistingEmailsAsync(valid.Select(v => v.Email).ToList(), cancellationToken);
        foreach (var v in valid)
        {
            if (existing.Contains(v.Email))
            {
                skip.Add(new UserImportSkip(v.Email, "Ya existe un usuario con ese correo; no se modifica."));
            }
            else
            {
                create.Add((new UserImportCreate(v.Email, v.DisplayName, v.Role, v.IsActive), v.Notifications));
            }
        }

        if (dryRun)
        {
            return new UserImportReportDto(true, create.Select(c => c.Report).ToList(), skip, invalid, 0, 0);
        }

        var now = clock.UtcNow;
        var created = new List<(User User, string Token)>();
        foreach (var (report, notificationsEnabled) in create)
        {
            UserRoles.TryParse(report.Role, out var role);
            var user = User.Create(report.Email, report.DisplayName, role, now);
            user.SetActive(report.IsActive);
            user.SetNotificationsEnabled(notificationsEnabled);
            users.Add(user);

            // A new user has no previous tokens to invalidate, so the token is created directly.
            var token = tokens.GenerateOpaqueToken();
            passwordTokens.Add(PasswordToken.Create(user.Id, tokens.HashToken(token), PasswordTokenPurpose.Setup, now));
            created.Add((user, token));
        }

        if (created.Count > 0)
        {
            await unitOfWork.SaveChangesAsync(cancellationToken);
        }

        var sent = 0;
        var failed = 0;
        if (sendEmails)
        {
            // Deactivated accounts cannot sign in: they get their email when the admin activates them and resends it.
            foreach (var (user, token) in created.Where(c => c.User.IsActive))
            {
                try
                {
                    await emails.SendSetupEmailAsync(user, token, cancellationToken);
                    sent++;
                }
                catch (Exception ex) when (ex is not OperationCanceledException)
                {
                    // The user exists; the admin resends the setup email once SMTP works.
                    failed++;
                    logger.LogError(ex, "Could not send the setup email to imported user {UserId}", user.Id);
                }
            }
        }

        logger.LogInformation(
            "Admin {AdminUserId} imported users: {Created} created, {Skipped} skipped, {Invalid} invalid.", adminUserId, created.Count, skip.Count, invalid.Count);
        return new UserImportReportDto(false, create.Select(c => c.Report).ToList(), skip, invalid, sent, failed);
    }

    private static List<JsonElement> Parse(ReadOnlyMemory<byte> content)
    {
        if (content.Length > UserArchiveFormat.MaxBytes)
        {
            throw AppException.PayloadTooLarge("El archivo de usuarios supera el tamaño máximo (5 MB).");
        }

        JsonDocument document;
        try
        {
            document = JsonDocument.Parse(content, new JsonDocumentOptions { MaxDepth = UserArchiveFormat.MaxDepth });
        }
        catch (JsonException)
        {
            throw AppException.Validation("file", "El archivo no es un JSON válido.");
        }

        using (document)
        {
            var root = document.RootElement;
            if (root.ValueKind != JsonValueKind.Object)
            {
                throw AppException.Validation("file", "El archivo no es un archivo de usuarios de OpenTRPG.");
            }

            if (ReadString(root, "format") != UserArchiveFormat.Format)
            {
                throw AppException.Validation("format", $"El formato debe ser «{UserArchiveFormat.Format}».");
            }

            if (!root.TryGetProperty("version", out var version) || version.ValueKind != JsonValueKind.Number
                || !version.TryGetInt32(out var number) || number != UserArchiveFormat.Version)
            {
                throw AppException.Validation("version", "Versión del archivo de usuarios no admitida.");
            }

            if (!root.TryGetProperty("users", out var list) || list.ValueKind != JsonValueKind.Array)
            {
                throw AppException.Validation("users", "Falta la lista de usuarios.");
            }

            if (list.GetArrayLength() > UserArchiveFormat.MaxUsers)
            {
                throw AppException.Validation("users", $"El archivo no puede tener más de {UserArchiveFormat.MaxUsers} usuarios.");
            }

            // Cloned so they outlive the document.
            return list.EnumerateArray().Select(e => e.Clone()).ToList();
        }
    }

    private static string? ReadString(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    private static bool TryReadBool(JsonElement element, string name, bool fallback, out bool value)
    {
        value = fallback;
        if (!element.TryGetProperty(name, out var property) || property.ValueKind == JsonValueKind.Null)
        {
            return true;
        }

        if (property.ValueKind is JsonValueKind.True or JsonValueKind.False)
        {
            value = property.GetBoolean();
            return true;
        }

        return false;
    }
}
