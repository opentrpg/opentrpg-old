using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

internal static class ItemRules
{
    public static IReadOnlyList<string> CategoryKeys(IItemSystem items) => items.Describe().Categories.Select(c => c.Key).ToList();

    public static bool IsCategory(IItemSystem items, string? value) =>
        value is not null && CategoryKeys(items).Contains(value, StringComparer.Ordinal);

    public static string? MatchCategory(IItemSystem items, string value)
    {
        var compact = new string(value.Where(ch => ch is not (' ' or '-' or '_')).ToArray());
        return CategoryKeys(items).FirstOrDefault(k => string.Equals(k, compact, StringComparison.OrdinalIgnoreCase));
    }

    public static string CategoryMessage(IItemSystem items) => string.Format(Strings.ItemCategoryInvalid, EnumNames.Describe(CategoryKeys(items)));

    public static string CheckedCategory(IItemSystem items, string value) =>
        IsCategory(items, value) ? value : throw AppException.Validation("category", CategoryMessage(items));

    public static string WeightMessage(IItemSystem items) =>
        string.Format(Strings.ItemWeightOutOfRange, items.FormatWeight(ItemLimits.MaxWeight));

    public static bool IsValidList(IReadOnlyList<string>? values, int entryMaxLength) =>
        values is null || (values.Count <= ItemLimits.MaxListEntries && values.All(v => v is null || v.Trim().Length <= entryMaxLength));

    public static string ListMessage(string template, int entryMaxLength) =>
        string.Format(template, ItemLimits.MaxListEntries, entryMaxLength);
}

public sealed class ItemOverridesDtoValidator : AbstractValidator<ItemOverridesDto>
{
    public ItemOverridesDtoValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Name).Must(n => n is null || n.Trim().Length <= ItemLimits.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNameTooLong, ItemLimits.NameMaxLength));
        RuleFor(x => x.Category).Must(c => ItemRules.IsCategory(systems.Default.Items, c)).When(x => x.Category is not null)
            .WithMessage(_ => ItemRules.CategoryMessage(systems.Default.Items));
        RuleFor(x => x.Description).Must(d => ItemRules.IsValidList(d, ItemLimits.DescriptionEntryMaxLength))
            .WithMessage(_ => ItemRules.ListMessage(Strings.ItemDescriptionListTooLong, ItemLimits.DescriptionEntryMaxLength));
        RuleFor(x => x.Weight).InclusiveBetween(0m, ItemLimits.MaxWeight)
            .WithMessage(_ => ItemRules.WeightMessage(systems.Default.Items));
        RuleFor(x => x)
            .Custom((overrides, context) => systems.Default.Items.ValidateOverrides(overrides.System, new ValidationContextSink<ItemOverridesDto>(context)))
            .When(x => x.System is not null);
    }
}
