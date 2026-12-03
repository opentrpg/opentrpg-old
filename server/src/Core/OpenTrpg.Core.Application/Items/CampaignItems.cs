using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

public static class ItemErrors
{
    public static AppException ItemNotFound() => AppException.NotFound(Strings.ItemNotFound);

    public static AppException ShopNotFound() => AppException.NotFound(Strings.ItemShopNotFound);

    public static AppException UnknownTemplate() =>
        AppException.Validation("templateId", Strings.ItemUnknownTemplate);
}

public sealed class SearchCampaignItemsHandler(ICampaignAccess access, IItemTemplateRepository templates, CampaignSystems systems, IContentTextSource texts)
{
    public async Task<PagedResult<ItemSummaryDto>> HandleAsync(Guid currentUserId, Guid campaignId, SearchCampaignItemsQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var items = (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items;

        var page = query.Page ?? 1;
        var pageSize = query.PageSize ?? CatalogQueryDefaults.DefaultPageSize;
        var categories = SearchCampaignItemsQuery.SplitList(query.Category)
            .Select(c => ItemRules.MatchCategory(items, c))
            .OfType<string>()
            .Distinct()
            .ToList();
        var indexes = SearchCampaignItemsQuery.SplitList(query.Indexes).Select(i => i.ToLowerInvariant()).Distinct().ToList();
        var tags = (query.Filter ?? [])
            .Select(f => SearchCampaignItemsQuery.FilterOf(items, f))
            .OfType<(string Key, string Value)>()
            .Select(f => items.CatalogFilterTag(f.Key, f.Value))
            .OfType<string>()
            .Distinct(StringComparer.Ordinal)
            .ToList();
        var filter = new ItemFilter(CatalogQueryDefaults.NormalizeSearch(query.Search), null)
        {
            Tags = tags.Count == 0 ? null : tags,
            Categories = categories.Count == 0 ? null : categories,
            SubcategoryPrefix = CatalogQueryDefaults.NormalizeSearch(query.Subcategory),
            Indexes = indexes.Count == 0 ? null : indexes,
            SearchIndexes = SearchCampaignItemsQuery.SearchIndexesOf(query.AlsoIndexes),
            Sort = SearchCampaignItemsQuery.SortOf(query.Sort) ?? ItemSort.Name,
        };
        var source = CatalogQueryDefaults.TryParseEnum<ItemSource>(query.Source, out var parsed) ? parsed : ItemSource.All;

        var resolved = await texts.GetAsync(cancellationToken);
        var (found, total) = await templates.SearchAsync(campaignId, filter, source, (page - 1) * pageSize, pageSize, cancellationToken);
        return new PagedResult<ItemSummaryDto>(found.Select(i => ItemSummaryDto.From(i, items, resolved)).ToList(), total, page, pageSize);
    }
}

public sealed class GetCampaignItemHandler(ICampaignAccess access, IItemTemplateRepository templates, CampaignSystems systems, IContentTextSource texts)
{
    public async Task<ItemDetailDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid templateId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var template = await templates.GetVisibleAsync(campaignId, templateId, cancellationToken) ?? throw ItemErrors.ItemNotFound();
        return ItemDetailDto.From(template, (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items, await texts.GetAsync(cancellationToken));
    }
}

public sealed class CreateHomebrewItemHandler(
    ICampaignAccess access,
    IItemTemplateRepository templates,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<ItemDetailDto> HandleAsync(Guid currentUserId, Guid campaignId, ItemTemplateInput input, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var items = (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items;
        var template = ItemTemplate.CreateHomebrew(campaignId, input.ToData(items), clock.UtcNow);
        templates.Add(template);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return ItemDetailDto.From(template, items, ContentTexts.Originals);
    }
}

public sealed class UpdateHomebrewItemHandler(
    ICampaignAccess access,
    IItemTemplateRepository templates,
    CampaignSystems systems,
    IValidator<ItemTemplateInput> validator,
    IUnitOfWork unitOfWork)
{
    public async Task<ItemDetailDto> HandleAsync(Guid currentUserId, Guid campaignId, Guid templateId, ItemTemplatePatch patch, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var template = await templates.GetHomebrewAsync(campaignId, templateId, cancellationToken) ?? throw ItemErrors.ItemNotFound();

        var items = (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items;
        var merged = patch.ApplyTo(ItemTemplateInput.From(template, items));
        var validation = await validator.ValidateAsync(merged, cancellationToken);
        if (!validation.IsValid)
        {
            var error = validation.Errors[0];
            throw AppException.Validation(System.Text.Json.JsonNamingPolicy.CamelCase.ConvertName(error.PropertyName), error.ErrorMessage);
        }

        template.UpdateHomebrew(merged.ToData(items));
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return ItemDetailDto.From(template, items, ContentTexts.Originals);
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
