using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Lore;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Lore;

public sealed record ListLoreQuery(string? Category, string? Search, Guid? ParentId);

public sealed class ListLoreQueryValidator : AbstractValidator<ListLoreQuery>
{
    public ListLoreQueryValidator()
    {
        RuleFor(x => x.Category).Must(EnumNames.IsValid<LoreCategory>)
            .When(x => !string.IsNullOrEmpty(x.Category))
            .WithMessage(_ => LoreRules.CategoryMessage);
        RuleFor(x => x.Search).MaximumLength(100).WithMessage(_ => Strings.LoreSearchTooLong);
    }
}

public sealed record CreateLoreRequest(
    string Title,
    string Category,
    string? ContentMarkdown,
    string Visibility,
    Guid? ParentId = null,
    Guid? CoverFileId = null);

public sealed class CreateLoreRequestValidator : AbstractValidator<CreateLoreRequest>
{
    public CreateLoreRequestValidator()
    {
        RuleFor(x => x.Title).Must(LoreRules.IsValidTitle).WithMessage(_ => LoreRules.TitleMessage);
        RuleFor(x => x.Category).Must(EnumNames.IsValid<LoreCategory>).WithMessage(_ => LoreRules.CategoryMessage);
        RuleFor(x => x.ContentMarkdown).MaximumLength(LoreEntry.ContentMaxLength).WithMessage(_ => LoreRules.ContentMessage);
        RuleFor(x => x.Visibility).Must(EnumNames.IsValid<ContentVisibility>).WithMessage(_ => LoreRules.VisibilityMessage);
    }
}

public sealed record UpdateLoreRequest
{
    public string? Title { get; init; }

    public string? Category { get; init; }

    public string? ContentMarkdown { get; init; }

    public string? Visibility { get; init; }

    public int? SortOrder { get; init; }

    public Optional<Guid?> ParentId { get; init; }

    public Optional<Guid?> CoverFileId { get; init; }
}

public sealed class UpdateLoreRequestValidator : AbstractValidator<UpdateLoreRequest>
{
    public UpdateLoreRequestValidator()
    {
        RuleFor(x => x.Title).Must(LoreRules.IsValidTitle).When(x => x.Title is not null).WithMessage(_ => LoreRules.TitleMessage);
        RuleFor(x => x.Category).Must(EnumNames.IsValid<LoreCategory>).When(x => x.Category is not null).WithMessage(_ => LoreRules.CategoryMessage);
        RuleFor(x => x.ContentMarkdown).MaximumLength(LoreEntry.ContentMaxLength).WithMessage(_ => LoreRules.ContentMessage);
        RuleFor(x => x.Visibility).Must(EnumNames.IsValid<ContentVisibility>).When(x => x.Visibility is not null).WithMessage(_ => LoreRules.VisibilityMessage);
        RuleFor(x => x.SortOrder).InclusiveBetween(0, LoreEntry.MaxSortOrder).WithMessage(_ => string.Format(Strings.LoreSortOrderRange, LoreEntry.MaxSortOrder));
    }
}

public sealed record AddLoreAttachmentRequest(Guid FileId, string? Caption = null);

public sealed class AddLoreAttachmentRequestValidator : AbstractValidator<AddLoreAttachmentRequest>
{
    public AddLoreAttachmentRequestValidator()
    {
        RuleFor(x => x.FileId).NotEmpty().WithMessage(_ => Strings.LoreFileRequired);
        RuleFor(x => x.Caption).MaximumLength(LoreAttachment.CaptionMaxLength)
            .WithMessage(_ => string.Format(Strings.LoreCaptionTooLong, LoreAttachment.CaptionMaxLength));
    }
}

internal static class LoreRules
{
    public static string CategoryMessage => string.Format(Strings.LoreCategoryInvalid, EnumNames.Describe<LoreCategory>());
    public static string VisibilityMessage => string.Format(Strings.LoreVisibilityInvalid, EnumNames.Describe<ContentVisibility>());
    public static string TitleMessage => string.Format(Strings.LoreTitleInvalid, LoreEntry.TitleMaxLength);
    public static string ContentMessage => string.Format(Strings.LoreContentTooLong, LoreEntry.ContentMaxLength);

    public static bool IsValidTitle(string? title) => title is not null && title.Trim().Length is >= 1 and <= LoreEntry.TitleMaxLength;
}
