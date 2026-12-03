using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

public sealed record SearchCampaignItemsQuery(
    string? Search,
    string? Category,
    string? Rarity,
    string? Source,
    int? Page,
    int? PageSize,
    string? Subcategory,
    string? Indexes,
    string? AlsoIndexes = null,
    bool? Magic = null,
    string? Sort = null)
{
    public static ItemSort? SortOf(string? value) => value?.Trim().ToLowerInvariant() switch
    {
        null or "" or "name" => ItemSort.Name,
        "price" => ItemSort.Price,
        "price-desc" => ItemSort.PriceDescending,
        _ => null,
    };

    public const int MaxIndexes = 200;

    public static IReadOnlyList<string>? SearchIndexesOf(string? value)
    {
        var indexes = SplitList(value).Select(i => i.ToLowerInvariant()).Distinct().ToList();
        return indexes.Count == 0 ? null : indexes;
    }

    public static IReadOnlyList<string> SplitList(string? value) =>
        string.IsNullOrWhiteSpace(value)
            ? []
            : value.Split(',', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries);
}

public sealed class SearchCampaignItemsQueryValidator : AbstractValidator<SearchCampaignItemsQuery>
{
    public SearchCampaignItemsQueryValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Search).MaximumLength(CatalogQueryDefaults.SearchMaxLength).WithMessage(_ => Strings.ItemSearchTooLong);
        RuleFor(x => x.Category)
            .Must(c => SearchCampaignItemsQuery.SplitList(c).All(part => CatalogQueryDefaults.TryParseEnum<ItemCategory>(part, out _)))
            .When(x => !string.IsNullOrWhiteSpace(x.Category))
            .WithMessage(_ => string.Format(Strings.ItemCategoryListInvalid, string.Join(", ", Enum.GetNames<ItemCategory>())));
        RuleFor(x => x.Rarity)
            .Custom((rarity, context) =>
            {
                if (systems.Default.Items.CatalogFilterProblem(ItemCatalogFilters.Rarity, rarity!) is { } problem)
                {
                    context.AddFailure(problem);
                }
            })
            .When(x => !string.IsNullOrWhiteSpace(x.Rarity));
        RuleFor(x => x.Page).GreaterThanOrEqualTo(1).WithMessage(_ => Strings.ItemPageInvalid);
        RuleFor(x => x.PageSize)
            .InclusiveBetween(1, CatalogQueryDefaults.MaxPageSize)
            .WithMessage(_ => string.Format(Strings.ItemPageSizeOutOfRange, CatalogQueryDefaults.MaxPageSize));
        RuleFor(x => x.Subcategory).MaximumLength(ItemLimits.SubcategoryMaxLength).WithMessage(_ => Strings.ItemSubcategoryTooLong);
        RuleFor(x => x.Indexes)
            .Must(i => SearchCampaignItemsQuery.SplitList(i).Count <= SearchCampaignItemsQuery.MaxIndexes)
            .WithMessage(_ => string.Format(Strings.ItemIndexesTooMany, SearchCampaignItemsQuery.MaxIndexes));
        RuleFor(x => x.AlsoIndexes)
            .Must(i => SearchCampaignItemsQuery.SplitList(i).Count <= SearchCampaignItemsQuery.MaxIndexes)
            .WithMessage(_ => string.Format(Strings.ItemIndexesTooMany, SearchCampaignItemsQuery.MaxIndexes));
        RuleFor(x => x.Sort)
            .Must(s => SearchCampaignItemsQuery.SortOf(s) is not null)
            .WithMessage(_ => Strings.ItemSortInvalid);
        RuleFor(x => x.Source)
            .Must(s => CatalogQueryDefaults.TryParseEnum<ItemSource>(s, out _))
            .When(x => !string.IsNullOrWhiteSpace(x.Source))
            .WithMessage(_ => Strings.ItemSourceInvalid);
    }
}
