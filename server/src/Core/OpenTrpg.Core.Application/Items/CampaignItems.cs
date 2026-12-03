using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

public static class ItemErrors
{
    public static AppException ItemNotFound() => AppException.NotFound(Strings.ItemNotFound);

    public static AppException ShopNotFound() => AppException.NotFound(Strings.ItemShopNotFound);

    public static AppException UnknownTemplate() =>
        AppException.Validation("templateId", Strings.ItemUnknownTemplate);
}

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
    public SearchCampaignItemsQueryValidator()
    {
        RuleFor(x => x.Search).MaximumLength(CatalogQueryDefaults.SearchMaxLength).WithMessage(_ => Strings.ItemSearchTooLong);
        RuleFor(x => x.Category)
            .Must(c => SearchCampaignItemsQuery.SplitList(c).All(part => CatalogQueryDefaults.TryParseEnum<ItemCategory>(part, out _)))
            .When(x => !string.IsNullOrWhiteSpace(x.Category))
            .WithMessage(_ => string.Format(Strings.ItemCategoryListInvalid, string.Join(", ", Enum.GetNames<ItemCategory>())));
        RuleFor(x => x.Rarity)
            .Must(r => CatalogQueryDefaults.TryParseEnum<ItemRarity>(r, out _))
            .When(x => !string.IsNullOrWhiteSpace(x.Rarity))
            .WithMessage(_ => string.Format(Strings.ItemRarityListInvalid, string.Join(", ", Enum.GetNames<ItemRarity>())));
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

public sealed class SearchCampaignItemsHandler(ICampaignAccess access, IItemTemplateRepository templates)
{
    public async Task<PagedResult<ItemSummaryDto>> HandleAsync(Guid currentUserId, Guid campaignId, SearchCampaignItemsQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);

        var page = query.Page ?? 1;
        var pageSize = query.PageSize ?? CatalogQueryDefaults.DefaultPageSize;
        var categories = SearchCampaignItemsQuery.SplitList(query.Category)
            .Select(c => CatalogQueryDefaults.TryParseEnum<ItemCategory>(c, out var parsedCategory) ? parsedCategory : (ItemCategory?)null)
            .OfType<ItemCategory>()
            .Distinct()
            .ToList();
        var indexes = SearchCampaignItemsQuery.SplitList(query.Indexes).Select(i => i.ToLowerInvariant()).Distinct().ToList();
        var filter = new ItemFilter(
            CatalogQueryDefaults.NormalizeSearch(query.Search),
            null,
            CatalogQueryDefaults.TryParseEnum<ItemRarity>(query.Rarity, out var rarity) ? rarity : null)
        {
            Categories = categories.Count == 0 ? null : categories,
            SubcategoryPrefix = CatalogQueryDefaults.NormalizeSearch(query.Subcategory),
            Indexes = indexes.Count == 0 ? null : indexes,
            SearchIndexes = SearchCampaignItemsQuery.SearchIndexesOf(query.AlsoIndexes),
            MagicOnly = query.Magic == true,
            Sort = SearchCampaignItemsQuery.SortOf(query.Sort) ?? ItemSort.Name,
        };
        var source = CatalogQueryDefaults.TryParseEnum<ItemSource>(query.Source, out var parsed) ? parsed : ItemSource.All;

        var (items, total) = await templates.SearchAsync(campaignId, filter, source, (page - 1) * pageSize, pageSize, cancellationToken);
        return new PagedResult<ItemSummaryDto>(items.Select(ItemSummaryDto.From).ToList(), total, page, pageSize);
    }
}

public sealed class GetCampaignItemHandler(ICampaignAccess access, IItemTemplateRepository templates)
{
    public async Task<ItemDetailDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid templateId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var template = await templates.GetVisibleAsync(campaignId, templateId, cancellationToken) ?? throw ItemErrors.ItemNotFound();
        return ItemDetailDto.From(template);
    }
}

public sealed class CreateHomebrewItemHandler(ICampaignAccess access, IItemTemplateRepository templates, IUnitOfWork unitOfWork, IDateTimeProvider clock)
{
    public async Task<ItemDetailDto> HandleAsync(Guid currentUserId, Guid campaignId, ItemTemplateInput input, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var template = ItemTemplate.CreateHomebrew(campaignId, input.ToData(), clock.UtcNow);
        templates.Add(template);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return ItemDetailDto.From(template);
    }
}

public sealed class UpdateHomebrewItemHandler(
    ICampaignAccess access,
    IItemTemplateRepository templates,
    IValidator<ItemTemplateInput> validator,
    IUnitOfWork unitOfWork)
{
    public async Task<ItemDetailDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid templateId, ItemTemplatePatch patch, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var template = await templates.GetHomebrewAsync(campaignId, templateId, cancellationToken) ?? throw ItemErrors.ItemNotFound();

        var merged = patch.ApplyTo(ItemTemplateInput.From(template.ToData()));
        var validation = await validator.ValidateAsync(merged, cancellationToken);
        if (!validation.IsValid)
        {
            var error = validation.Errors[0];
            throw AppException.Validation(System.Text.Json.JsonNamingPolicy.CamelCase.ConvertName(error.PropertyName), error.ErrorMessage);
        }

        template.UpdateHomebrew(merged.ToData());
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return ItemDetailDto.From(template);
    }
}

public sealed class DeleteHomebrewItemHandler(ICampaignAccess access, IItemTemplateRepository templates, IUnitOfWork unitOfWork)
{
    public async Task HandleAsync(Guid currentUserId, Guid campaignId, Guid templateId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var template = await templates.GetHomebrewAsync(campaignId, templateId, cancellationToken) ?? throw ItemErrors.ItemNotFound();
        if (await templates.IsInUseAsync(template.Id, cancellationToken))
        {
            throw AppException.Conflict(Strings.ItemInUse);
        }

        templates.Remove(template);
        await unitOfWork.SaveChangesAsync(cancellationToken);
    }
}
