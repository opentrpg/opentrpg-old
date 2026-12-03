using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Core.Domain.Users;

public sealed class User : EntityBase
{
    public const int EmailMaxLength = 254;
    public const int DisplayNameMaxLength = 100;
    public const int LanguageMaxLength = 8;

    private User()
    {
    }

    public string Email { get; private set; } = string.Empty;

    public string DisplayName { get; private set; } = string.Empty;

    public string? PasswordHash { get; private set; }

    public UserRole Role { get; private set; }

    public bool IsActive { get; private set; }

    public DateTimeOffset? LastLoginAt { get; private set; }

    public bool NotificationsEnabled { get; private set; } = true;

    public string? PreferredLanguage { get; private set; }

    public bool HasPassword => PasswordHash is not null;

    public static User Create(string email, string displayName, UserRole role, DateTimeOffset now) => new()
    {
        Email = NormalizeEmail(email),
        DisplayName = displayName.Trim(),
        Role = role,
        IsActive = true,
        CreatedAt = now,
    };

    public static string NormalizeEmail(string email) => email.Trim().ToLowerInvariant();

    public void SetPasswordHash(string passwordHash) => PasswordHash = passwordHash;

    public void RecordLogin(DateTimeOffset now) => LastLoginAt = now;

    public void Rename(string displayName) => DisplayName = displayName.Trim();

    public void ChangeRole(UserRole role) => Role = role;

    public void SetActive(bool isActive) => IsActive = isActive;

    public void SetNotificationsEnabled(bool enabled) => NotificationsEnabled = enabled;

    public void SetPreferredLanguage(string? language)
    {
        var trimmed = language?.Trim().ToLowerInvariant();
        if (!string.IsNullOrEmpty(trimmed) && trimmed.Length <= LanguageMaxLength)
        {
            PreferredLanguage = trimmed;
        }
    }
}
