using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed class ItemOverrides
{
    public string? Name { get; init; }

    public IReadOnlyList<string>? Description { get; init; }

    public ItemCategory? Category { get; init; }

    public decimal? WeightLb { get; init; }

    public string? SystemJson { get; init; }

    public bool IsEmpty => Name is null && Description is null && Category is null && WeightLb is null && SystemJson is null;

    public static ItemOverrides None() => new();

    public ItemOverrides Copy() => new()
    {
        Name = Name,
        Description = Description?.ToArray(),
        Category = Category,
        WeightLb = WeightLb,
        SystemJson = SystemJson,
    };

    public ItemOverrides Normalize()
    {
        var name = Text(Name, ItemLimits.NameMaxLength, Strings.LabelName);
        if (Category is { } category && !Enum.IsDefined(category))
        {
            throw DomainException.RuleViolation(Strings.ItemCategoryInvalid);
        }

        if (WeightLb is < 0 or > ItemLimits.MaxWeightLb)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ItemWeightRange, ItemLimits.MaxWeightLb));
        }

        return new ItemOverrides
        {
            Name = name,
            Description = List(Description, ItemLimits.DescriptionEntryMaxLength, Strings.LabelDescription),
            Category = Category,
            WeightLb = WeightLb,
            SystemJson = string.IsNullOrWhiteSpace(SystemJson) ? null : SystemJson,
        };
    }

    private static string? Text(string? value, int maxLength, string label)
    {
        var trimmed = value?.Trim();
        if (trimmed is { Length: > 0 } && trimmed.Length > maxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelTextTooLong, label, maxLength));
        }

        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static IReadOnlyList<string>? List(IReadOnlyList<string>? values, int entryMaxLength, string label)
    {
        if (values is null)
        {
            return null;
        }

        var result = values.Select(v => v?.Trim()).Where(v => !string.IsNullOrEmpty(v)).Cast<string>().ToArray();
        if (result.Length > ItemLimits.MaxListEntries || result.Any(v => v.Length > entryMaxLength))
        {
            throw DomainException.RuleViolation(
                string.Format(Strings.LabelListTooLong, label, ItemLimits.MaxListEntries, entryMaxLength));
        }

        return result.Length == 0 ? null : result;
    }
}
