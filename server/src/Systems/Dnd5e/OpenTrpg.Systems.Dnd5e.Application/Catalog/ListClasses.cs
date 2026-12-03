using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class ListClassesHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<ClassSummaryDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var resolved = await texts.GetAsync(cancellationToken);
        return (await catalog.ListClassesAsync(cancellationToken)).Select(c => ClassSummaryDto.From(c, resolved)).ToList();
    }
}
