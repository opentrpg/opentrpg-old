using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Core.Domain.Users;

public sealed partial class User : EntityBase
{
    public const int EmailMaxLength = 254;
    public const int DisplayNameMaxLength = 100;
    public const int LanguageMaxLength = 35;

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

    public string? Language { get; private set; }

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

    public static bool IsValidLanguage(string language) =>
        language.Length <= LanguageMaxLength && LanguagePattern().IsMatch(language);

    public void ChangeLanguage(string? language) => Language = language;

    public void AdoptLanguage(string? language)
    {
        if (Language is null && !string.IsNullOrWhiteSpace(language) && IsValidLanguage(language))
        {
            Language = language;
        }
    }

    [GeneratedRegex("^[a-z]{2,3}(-[A-Z]{2})?$")]
    private static partial Regex LanguagePattern();
}
