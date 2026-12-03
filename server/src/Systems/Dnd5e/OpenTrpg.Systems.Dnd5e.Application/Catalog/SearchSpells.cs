using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record SearchSpellsQuery(
    string? Search,
    int? Level,
    string? Class,
    string? School,
    bool? Ritual,
    bool? Concentration,
    int? Page,
    int? PageSize,
    string? Tag = null);

public sealed class SearchSpellsQueryValidator : AbstractValidator<SearchSpellsQuery>
{
    public SearchSpellsQueryValidator()
    {
        RuleFor(x => x.Search).MaximumLength(CatalogQueryDefaults.SearchMaxLength).WithMessage(_ => Strings.CatalogSearchTooLong);
        RuleFor(x => x.Level).InclusiveBetween(0, 9).WithMessage(_ => Strings.CatalogLevelRange);
        RuleFor(x => x.Class).MaximumLength(100).WithMessage(_ => Strings.CatalogClassInvalid);
        RuleFor(x => x.School).MaximumLength(100).WithMessage(_ => Strings.CatalogSchoolInvalid);
        RuleFor(x => x.Tag).MaximumLength(100).WithMessage(_ => Strings.CatalogTagInvalid);
        RuleFor(x => x.Page).GreaterThanOrEqualTo(1).WithMessage(_ => Strings.CatalogPageMinimum);
        RuleFor(x => x.PageSize)
            .InclusiveBetween(1, CatalogQueryDefaults.MaxPageSize)
            .WithMessage(_ => string.Format(Strings.CatalogPageSizeRange, CatalogQueryDefaults.MaxPageSize));
    }
}

public sealed class SearchSpellsHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<PagedResult<SpellSummaryDto>> HandleAsync(SearchSpellsQuery query, CancellationToken cancellationToken = default)
    {
        var page = query.Page ?? 1;
        var pageSize = query.PageSize ?? CatalogQueryDefaults.DefaultPageSize;
        var filter = new SpellFilter(
            CatalogQueryDefaults.NormalizeSearch(query.Search),
            query.Level,
            string.IsNullOrWhiteSpace(query.Class) ? null : query.Class.Trim().ToLowerInvariant(),
            string.IsNullOrWhiteSpace(query.School) ? null : query.School.Trim().ToLowerInvariant(),
            query.Ritual,
            query.Concentration)
        {
            Tag = string.IsNullOrWhiteSpace(query.Tag) ? null : query.Tag.Trim().ToLowerInvariant(),
        };

        var (items, total) = await catalog.SearchSpellsAsync(filter, (page - 1) * pageSize, pageSize, cancellationToken);
        var resolved = await texts.GetAsync(cancellationToken);
        var expansions = SpellExpansionDto.Lookup(await catalog.ListSubclassesWithExpandedSpellsAsync(cancellationToken), resolved, items);
        return new PagedResult<SpellSummaryDto>(items.Select(s => SpellSummaryDto.From(s, resolved, expansions[s.Index].ToList())).ToList(), total, page, pageSize);
    }
}
