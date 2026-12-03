using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Domain.Users;
using Microsoft.Extensions.Logging;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Users;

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
            .Select(u => new UserExportEntry(u.Email, u.DisplayName, u.Role.ToString(), u.IsActive, u.NotificationsEnabled, u.Language))
            .ToList();

        logger.LogInformation("Admin {AdminUserId} exported {UserCount} users (campaign filter: {HasCampaignFilter}).", adminUserId, entries.Count, campaignId is not null);
        return new UsersExportDto(UserArchiveFormat.Format, UserArchiveFormat.Version, clock.UtcNow, entries);
    }
}

public sealed partial class ImportUsersHandler(
    IUserRepository users,
    IPasswordTokenRepository passwordTokens,
    ITokenService tokens,
    IAccountEmailService emails,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    ILogger<ImportUsersHandler> logger)
{
    private static readonly CreateUserRequestValidator Validator = new();

    public async Task<UserImportReportDto> HandleAsync(
        Guid adminUserId, ReadOnlyMemory<byte> content, bool dryRun, bool sendEmails, CancellationToken cancellationToken = default)
    {
        var entries = Parse(content);

        var create = new List<(UserImportCreate Report, bool NotificationsEnabled, string? Language)>();
        var skip = new List<UserImportSkip>();
        var invalid = new List<UserImportInvalid>();
        var seen = new HashSet<string>(StringComparer.Ordinal);
        var valid = new List<(int Index, string Email, string DisplayName, string Role, bool IsActive, bool Notifications, string? Language)>();

        for (var i = 0; i < entries.Count; i++)
        {
            var entry = entries[i];
            if (entry.ValueKind != JsonValueKind.Object)
            {
                invalid.Add(new UserImportInvalid(i, null, Strings.UserImportEntryNotObject));
                continue;
            }

            var email = ReadString(entry, "email");
            var displayName = ReadString(entry, "displayName");
            var role = ReadString(entry, "role") ?? nameof(UserRole.User);
            var language = ReadString(entry, "language");
            if (!TryReadBool(entry, "isActive", true, out var isActive) || !TryReadBool(entry, "notificationsEnabled", true, out var notifications))
            {
                invalid.Add(new UserImportInvalid(i, email, Strings.UserImportFlagsInvalid));
                continue;
            }

            var validation = Validator.Validate(new CreateUserRequest(email ?? string.Empty, displayName ?? string.Empty, role, language));
            if (!validation.IsValid)
            {
                invalid.Add(new UserImportInvalid(i, email, validation.Errors[0].ErrorMessage));
                continue;
            }

            var normalized = User.NormalizeEmail(email!);
            if (!seen.Add(normalized))
            {
                skip.Add(new UserImportSkip(normalized, Strings.UserImportDuplicateEmail));
                continue;
            }

            valid.Add((i, normalized, displayName!.Trim(), role, isActive, notifications, language));
        }

        var existing = await users.FindExistingEmailsAsync(valid.Select(v => v.Email).ToList(), cancellationToken);
        foreach (var v in valid)
        {
            if (existing.Contains(v.Email))
            {
                skip.Add(new UserImportSkip(v.Email, Strings.UserImportEmailExists));
            }
            else
            {
                create.Add((new UserImportCreate(v.Email, v.DisplayName, v.Role, v.IsActive), v.Notifications, v.Language));
            }
        }

        if (dryRun)
        {
            return new UserImportReportDto(true, create.Select(c => c.Report).ToList(), skip, invalid, 0, 0);
        }

        var now = clock.UtcNow;
        var created = new List<(User User, string Token)>();
        foreach (var (report, notificationsEnabled, language) in create)
        {
            UserRoles.TryParse(report.Role, out var role);
            var user = User.Create(report.Email, report.DisplayName, role, now);
            user.SetActive(report.IsActive);
            user.SetNotificationsEnabled(notificationsEnabled);
            user.ChangeLanguage(language);
            users.Add(user);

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
            foreach (var (user, token) in created.Where(c => c.User.IsActive))
            {
                try
                {
                    await emails.SendSetupEmailAsync(user, token, cancellationToken);
                    sent++;
                }
                catch (Exception ex) when (ex is not OperationCanceledException)
                {
                    failed++;
                    logger.LogError(ex, "Could not send the setup email to imported user {UserId}", user.Id);
                }
            }
        }

        logger.LogInformation(
            "Admin {AdminUserId} imported users: {Created} created, {Skipped} skipped, {Invalid} invalid.", adminUserId, created.Count, skip.Count, invalid.Count);
        return new UserImportReportDto(false, create.Select(c => c.Report).ToList(), skip, invalid, sent, failed);
    }
}
