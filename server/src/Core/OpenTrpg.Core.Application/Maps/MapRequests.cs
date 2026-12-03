using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Maps;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Maps;

public sealed record CreateMapRequest(string Name, Guid FileId, string Visibility, bool StartCovered = true);

public sealed class CreateMapRequestValidator : AbstractValidator<CreateMapRequest>
{
    public CreateMapRequestValidator()
    {
        RuleFor(x => x.Name).Must(MapRules.IsValidName).WithMessage(_ => MapRules.NameMessage);
        RuleFor(x => x.FileId).NotEmpty().WithMessage(_ => Strings.MapImageRequired);
        RuleFor(x => x.Visibility).Must(EnumNames.IsValid<ContentVisibility>).WithMessage(_ => MapRules.VisibilityMessage);
    }
}

public sealed record UpdateMapRequest(string? Name = null, string? Visibility = null, int? SortOrder = null, Guid? FileId = null);

public sealed class UpdateMapRequestValidator : AbstractValidator<UpdateMapRequest>
{
    public UpdateMapRequestValidator()
    {
        RuleFor(x => x.Name).Must(MapRules.IsValidName).When(x => x.Name is not null).WithMessage(_ => MapRules.NameMessage);
        RuleFor(x => x.Visibility).Must(EnumNames.IsValid<ContentVisibility>).When(x => x.Visibility is not null).WithMessage(_ => MapRules.VisibilityMessage);
        RuleFor(x => x.SortOrder).InclusiveBetween(0, Map.MaxSortOrder).WithMessage(_ => string.Format(Strings.MapSortOrderRange, Map.MaxSortOrder));
        RuleFor(x => x.FileId).NotEqual(Guid.Empty).WithMessage(_ => Strings.MapFileInvalid);
    }
}

public sealed record CreatePinRequest(
    double? X,
    double? Y,
    string Title,
    string? Note,
    string Icon,
    string? Color,
    Guid? LoreEntryId,
    string Visibility,
    double? LabelOffsetX = null,
    double? LabelOffsetY = null,
    Guid? LinkedMapId = null);

public sealed class CreatePinRequestValidator : AbstractValidator<CreatePinRequest>
{
    public CreatePinRequestValidator()
    {
        RuleFor(x => x.X).NotNull().WithMessage(_ => Strings.MapPinXRequired)
            .Must(MapRules.IsRelative).WithMessage(_ => MapRules.CoordinateMessage);
        RuleFor(x => x.Y).NotNull().WithMessage(_ => Strings.MapPinYRequired)
            .Must(MapRules.IsRelative).WithMessage(_ => MapRules.CoordinateMessage);
        RuleFor(x => x.Title).Must(MapRules.IsValidPinTitle).WithMessage(_ => MapRules.PinTitleMessage);
        RuleFor(x => x.Note).MaximumLength(MapPin.NoteMaxLength).WithMessage(_ => MapRules.NoteMessage);
        RuleFor(x => x.Icon).Must(MapPinIcons.IsValid).WithMessage(_ => MapRules.IconMessage);
        RuleFor(x => x.Color).Must(MapPin.IsValidColor).When(x => x.Color is not null).WithMessage(_ => MapRules.ColorMessage);
        RuleFor(x => x.Visibility).Must(EnumNames.IsValid<ContentVisibility>).WithMessage(_ => MapRules.VisibilityMessage);
        RuleFor(x => x.LabelOffsetX).Must(MapPin.IsValidLabelOffset).WithMessage(_ => MapRules.LabelOffsetMessage);
        RuleFor(x => x.LabelOffsetY).Must(MapPin.IsValidLabelOffset).WithMessage(_ => MapRules.LabelOffsetMessage);
    }
}

public sealed record UpdatePinRequest
{
    public double? X { get; init; }

    public double? Y { get; init; }

    public string? Title { get; init; }

    public string? Note { get; init; }

    public string? Icon { get; init; }

    public Optional<string?> Color { get; init; }

    public Optional<Guid?> LoreEntryId { get; init; }

    public string? Visibility { get; init; }

    public double? LabelOffsetX { get; init; }

    public double? LabelOffsetY { get; init; }

    public Optional<Guid?> LinkedMapId { get; init; }
}

public sealed class UpdatePinRequestValidator : AbstractValidator<UpdatePinRequest>
{
    public UpdatePinRequestValidator()
    {
        RuleFor(x => x.X).Must(MapRules.IsRelative).When(x => x.X is not null).WithMessage(_ => MapRules.CoordinateMessage);
        RuleFor(x => x.Y).Must(MapRules.IsRelative).When(x => x.Y is not null).WithMessage(_ => MapRules.CoordinateMessage);
        RuleFor(x => x.Title).Must(MapRules.IsValidPinTitle).When(x => x.Title is not null).WithMessage(_ => MapRules.PinTitleMessage);
        RuleFor(x => x.Note).MaximumLength(MapPin.NoteMaxLength).WithMessage(_ => MapRules.NoteMessage);
        RuleFor(x => x.Icon).Must(MapPinIcons.IsValid).When(x => x.Icon is not null).WithMessage(_ => MapRules.IconMessage);
        RuleFor(x => x.Color)
            .Must(c => !c.IsSet || c.Value is null || MapPin.IsValidColor(c.Value))
            .WithMessage(_ => MapRules.ColorMessage);
        RuleFor(x => x.Visibility).Must(EnumNames.IsValid<ContentVisibility>).When(x => x.Visibility is not null).WithMessage(_ => MapRules.VisibilityMessage);
        RuleFor(x => x.LabelOffsetX).Must(MapPin.IsValidLabelOffset).WithMessage(_ => MapRules.LabelOffsetMessage);
        RuleFor(x => x.LabelOffsetY).Must(MapPin.IsValidLabelOffset).WithMessage(_ => MapRules.LabelOffsetMessage);
    }
}

internal static class MapRules
{
    public static string VisibilityMessage => string.Format(Strings.MapVisibilityInvalid, EnumNames.Describe<ContentVisibility>());
    public static string NameMessage => string.Format(Strings.MapNameInvalid, Map.NameMaxLength);
    public static string PinTitleMessage => string.Format(Strings.MapPinTitleTooLong, MapPin.TitleMaxLength);
    public static string NoteMessage => string.Format(Strings.MapPinNoteTooLong, MapPin.NoteMaxLength);
    public static string IconMessage => string.Format(Strings.MapPinIconInvalid, string.Join(", ", MapPinIcons.All));
    public static string ColorMessage => Strings.MapPinColorInvalid;
    public static string CoordinateMessage => Strings.MapCoordinateRange;
    public static string LabelOffsetMessage => Strings.MapLabelOffsetRange;

    public static bool IsValidName(string? name) => name is not null && name.Trim().Length is >= 1 and <= Map.NameMaxLength;

    public static bool IsValidPinTitle(string? title) => (title ?? string.Empty).Trim().Length <= MapPin.TitleMaxLength;

    public static bool IsRelative(double? value) => value is >= 0 and <= 1;
}
