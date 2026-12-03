using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class ListConditionsHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<ConditionDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var resolved = await texts.GetAsync(cancellationToken);
        return         (await catalog.ListConditionsAsync(cancellationToken)).Select(c => ConditionDto.From(c, resolved)).ToList();
    }
}

public sealed class ListSkillsHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<SkillDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var resolved = await texts.GetAsync(cancellationToken);
        return         (await catalog.ListSkillsAsync(cancellationToken)).Select(sk => SkillDto.From(sk, resolved)).ToList();
    }
}

public sealed class ListBackgroundsHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<BackgroundDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var backgrounds = (await catalog.ListBackgroundsAsync(cancellationToken))
            .Select(b => (Definition: b, Equipment: b.StartingEquipment))
            .ToList();
        var resolved = await texts.GetAsync(cancellationToken);
        var resolve = await StartingEquipmentResolver.PrepareAsync(catalog, backgrounds.Select(b => b.Equipment), resolved, cancellationToken);
        var names = await OriginOptionNames.LoadAsync(catalog, backgrounds.Select(b => b.Definition.Choices), resolved, cancellationToken);
        return backgrounds.Select(b => BackgroundDto.From(b.Definition, resolve(b.Equipment, b.Definition.Source), resolved, names)).ToList();
    }
}

public sealed class ListRulesHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<RuleSummaryDto>> HandleAsync(string? q, string? category, CancellationToken cancellationToken = default)
    {
        var search = CatalogQueryDefaults.SearchTerm(q);
        var resolved = await texts.GetAsync(cancellationToken);
        var wanted = string.IsNullOrWhiteSpace(category) ? null : category.Trim();
        return (await catalog.ListRulesAsync(cancellationToken))
            .Where(r => wanted is null || string.Equals(r.Category, wanted, StringComparison.OrdinalIgnoreCase))
            .Where(r => search is null
                || r.SearchText.Contains(search, StringComparison.Ordinal)
                || r.Body.Any(p => SearchFolding.Fold(p).Contains(search, StringComparison.Ordinal)))
            .Select(r => RuleSummaryDto.From(r, resolved))
            .ToList();
    }
}

public sealed class GetRuleHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<RuleDto> HandleAsync(string index, CancellationToken cancellationToken = default) =>
        await catalog.GetRuleAsync(index.Trim().ToLowerInvariant(), cancellationToken) is { } rule
            ? RuleDto.From(rule, await texts.GetAsync(cancellationToken))
            : throw CatalogErrors.RuleNotFound();
}

public sealed class ListReferenceEntriesHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<ReferenceEntryDto>> HandleAsync(string kind, CancellationToken cancellationToken = default)
    {
        var known = Domain.Catalog.ReferenceEntry.Kinds.FirstOrDefault(k => string.Equals(k, kind, StringComparison.OrdinalIgnoreCase))
            ?? throw CatalogErrors.ReferenceKindNotFound();
        var resolved = await texts.GetAsync(cancellationToken);
        return (await catalog.ListReferenceEntriesAsync(known, cancellationToken)).Select(e => ReferenceEntryDto.From(e, resolved)).ToList();
    }
}
