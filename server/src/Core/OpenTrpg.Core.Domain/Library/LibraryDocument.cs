using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Library;

public sealed class LibraryDocument : EntityBase
{
    public const int TitleMaxLength = 200;
    public const int DescriptionMaxLength = 2000;

    private LibraryDocument()
    {
    }

    public string Title { get; private set; } = string.Empty;

    public string? Description { get; private set; }

    public LibraryCategory Category { get; private set; }

    public Guid FileId { get; private set; }

    public int? PageCount { get; private set; }

    public bool IsSystem { get; private set; }

    public Guid? UploadedByUserId { get; private set; }

    public static LibraryDocument Create(
        string title,
        string? description,
        LibraryCategory category,
        Guid fileId,
        bool isSystem,
        Guid? uploadedByUserId,
        DateTimeOffset now) => new()
        {
            Title = NormalizeTitle(title),
            Description = NormalizeDescription(description),
            Category = category,
            FileId = fileId,
            IsSystem = isSystem,
            UploadedByUserId = uploadedByUserId,
            CreatedAt = now,
        };

    public void Update(string? title, string? description, LibraryCategory? category)
    {
        var newTitle = title is null ? Title : NormalizeTitle(title);
        var newDescription = description is null ? Description : NormalizeDescription(description);

        Title = newTitle;
        Description = newDescription;
        Category = category ?? Category;
    }

    public void EnsureCanDelete()
    {
        if (IsSystem)
        {
            throw DomainException.RuleViolation(Strings.LibrarySystemDocumentsCannotBeDeleted);
        }
    }

    private static string NormalizeTitle(string title)
    {
        var trimmed = (title ?? string.Empty).Trim();
        return trimmed.Length is 0 or > TitleMaxLength
            ? throw DomainException.RuleViolation(string.Format(Strings.TitleLength, TitleMaxLength))
            : trimmed;
    }

    private static string? NormalizeDescription(string? description)
    {
        var trimmed = description?.Trim();
        if (trimmed is { Length: > DescriptionMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.DescriptionTooLong, DescriptionMaxLength));
        }

        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }
}
