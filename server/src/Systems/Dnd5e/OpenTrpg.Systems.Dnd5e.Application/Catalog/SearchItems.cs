using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using FluentValidation;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record SearchItemsQuery(string? Search, string? Category, string? Rarity, int? Page, int? PageSize, string? Group = null, string? AlsoIndexes = null);

public static class ItemGroups
{
    public const string Simple = "simple";
    public const string Martial = "martial";
    public const string Exotic = "exotic";
    public const string Firearm = "firearm";
    public const string Bomb = "bomb";

    public static IReadOnlyList<string> All { get; } = [Simple, Martial, Exotic, Firearm, Bomb];

    public static ItemFilter Apply(ItemFilter filter, string? group) => group?.Trim().ToLowerInvariant() switch
    {
        Simple or Martial => filter with { Categories = [ItemCategory.Weapon.Key()], SubcategoryPrefix = group.Trim().ToLowerInvariant() },
        Exotic => filter with
        {
            Categories = [ItemCategory.Weapon.Key(), ItemCategory.Armor.Key()],
            SubcategoryPrefix = Exotic,
            Tag = Dnd5eItemTags.Property(ProficiencyKeys.ExoticProperty),
            TagOrSubcategory = true,
        },
        Firearm => filter with { Tag = Dnd5eItemTags.Property(ProficiencyKeys.FirearmProperty) },
        Bomb => filter with { Tag = Dnd5eItemTags.Property(ProficiencyKeys.BombProperty) },
        _ => filter,
    };
}

public sealed class SearchItemsQueryValidator : AbstractValidator<SearchItemsQuery>
{
    public SearchItemsQueryValidator()
    {
        RuleFor(x => x.Search).MaximumLength(CatalogQueryDefaults.SearchMaxLength).WithMessage(_ => Strings.CatalogSearchTooLong);
        RuleFor(x => x.Category)
            .Must(c => CatalogQueryDefaults.TryParseEnum<ItemCategory>(c, out _))
            .When(x => !string.IsNullOrWhiteSpace(x.Category))
            .WithMessage(_ => string.Format(Strings.CatalogItemCategoryInvalid, string.Join(", ", Enum.GetNames<ItemCategory>())));
        RuleFor(x => x.Rarity)
            .Must(r => CatalogQueryDefaults.TryParseEnum<ItemRarity>(r, out _))
            .When(x => !string.IsNullOrWhiteSpace(x.Rarity))
            .WithMessage(_ => string.Format(Strings.CatalogItemRarityInvalid, string.Join(", ", Enum.GetNames<ItemRarity>())));
        RuleFor(x => x.Group)
            .Must(g => ItemGroups.All.Contains(g!.Trim().ToLowerInvariant(), StringComparer.Ordinal))
            .When(x => !string.IsNullOrWhiteSpace(x.Group))
            .WithMessage(_ => string.Format(Strings.CatalogItemGroupInvalid, string.Join(", ", ItemGroups.All)));
        RuleFor(x => x.AlsoIndexes)
            .Must(i => SearchCampaignItemsQuery.SplitList(i).Count <= SearchCampaignItemsQuery.MaxIndexes)
            .WithMessage(_ => string.Format(Strings.CatalogIndexCount, SearchCampaignItemsQuery.MaxIndexes));
        RuleFor(x => x.Page).GreaterThanOrEqualTo(1).WithMessage(_ => Strings.CatalogPageMinimum);
        RuleFor(x => x.PageSize)
            .InclusiveBetween(1, CatalogQueryDefaults.MaxPageSize)
            .WithMessage(_ => string.Format(Strings.CatalogPageSizeRange, CatalogQueryDefaults.MaxPageSize));
    }
}

public sealed class SearchItemsHandler(ICatalogRepository catalog, Dnd5eItemSystem itemSystem, IContentTextSource texts)
{
    public async Task<PagedResult<ItemSummaryDto>> HandleAsync(SearchItemsQuery query, CancellationToken cancellationToken = default)
    {
        var page = query.Page ?? 1;
        var pageSize = query.PageSize ?? CatalogQueryDefaults.DefaultPageSize;
        var filter = new ItemFilter(
            CatalogQueryDefaults.NormalizeSearch(query.Search),
            CatalogQueryDefaults.TryParseEnum<ItemCategory>(query.Category, out var category) ? category.Key() : null)
        {
            Tags = CatalogQueryDefaults.TryParseEnum<ItemRarity>(query.Rarity, out var rarity) ? [Dnd5eItemTags.Rarity(rarity)] : null,
        };
        filter = ItemGroups.Apply(filter, query.Group) with { SearchIndexes = SearchCampaignItemsQuery.SearchIndexesOf(query.AlsoIndexes) };

        var resolved = await texts.GetAsync(cancellationToken);
        var (items, total) = await catalog.SearchSrdItemsAsync(filter, (page - 1) * pageSize, pageSize, cancellationToken);
        return new PagedResult<ItemSummaryDto>(items.Select(i => ItemSummaryDto.From(i, itemSystem, resolved)).ToList(), total, page, pageSize);
    }
}
