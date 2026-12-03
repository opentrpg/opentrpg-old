using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Library;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Library;

public sealed record ListLibraryQuery(string? Search, string? Category);

public sealed class ListLibraryQueryValidator : AbstractValidator<ListLibraryQuery>
{
    public ListLibraryQueryValidator()
    {
        RuleFor(x => x.Search).MaximumLength(100).WithMessage(_ => Strings.LibrarySearchTooLong);
        RuleFor(x => x.Category).Must(EnumNames.IsValid<LibraryCategory>)
            .When(x => !string.IsNullOrEmpty(x.Category))
            .WithMessage(_ => LibraryRules.CategoryMessage);
    }
}

public sealed record CreateLibraryDocumentRequest(string Title, string? Description, string Category, Guid FileId);

public sealed class CreateLibraryDocumentRequestValidator : AbstractValidator<CreateLibraryDocumentRequest>
{
    public CreateLibraryDocumentRequestValidator()
    {
        RuleFor(x => x.Title).Must(LibraryRules.IsValidTitle).WithMessage(_ => LibraryRules.TitleMessage);
        RuleFor(x => x.Description).MaximumLength(LibraryDocument.DescriptionMaxLength).WithMessage(_ => LibraryRules.DescriptionMessage);
        RuleFor(x => x.Category).Must(EnumNames.IsValid<LibraryCategory>).WithMessage(_ => LibraryRules.CategoryMessage);
        RuleFor(x => x.FileId).NotEmpty().WithMessage(_ => Strings.LibraryFileRequired);
    }
}

public sealed record UpdateLibraryDocumentRequest(string? Title = null, string? Description = null, string? Category = null);

public sealed class UpdateLibraryDocumentRequestValidator : AbstractValidator<UpdateLibraryDocumentRequest>
{
    public UpdateLibraryDocumentRequestValidator()
    {
        RuleFor(x => x.Title).Must(LibraryRules.IsValidTitle).When(x => x.Title is not null).WithMessage(_ => LibraryRules.TitleMessage);
        RuleFor(x => x.Description).MaximumLength(LibraryDocument.DescriptionMaxLength).WithMessage(_ => LibraryRules.DescriptionMessage);
        RuleFor(x => x.Category).Must(EnumNames.IsValid<LibraryCategory>).When(x => x.Category is not null).WithMessage(_ => LibraryRules.CategoryMessage);
    }
}

public sealed record RecommendDocumentRequest(string? Note = null);

public sealed class RecommendDocumentRequestValidator : AbstractValidator<RecommendDocumentRequest>
{
    public RecommendDocumentRequestValidator()
    {
        RuleFor(x => x.Note).MaximumLength(CampaignDocument.NoteMaxLength)
            .WithMessage(_ => string.Format(Strings.LibraryNoteTooLong, CampaignDocument.NoteMaxLength));
    }
}

internal static class LibraryRules
{
    public static string CategoryMessage => string.Format(Strings.LibraryCategoryInvalid, EnumNames.Describe<LibraryCategory>());
    public static string TitleMessage => string.Format(Strings.LibraryTitleInvalid, LibraryDocument.TitleMaxLength);
    public static string DescriptionMessage => string.Format(Strings.LibraryDescriptionTooLong, LibraryDocument.DescriptionMaxLength);

    public static bool IsValidTitle(string? title) => title is not null && title.Trim().Length is >= 1 and <= LibraryDocument.TitleMaxLength;
}
