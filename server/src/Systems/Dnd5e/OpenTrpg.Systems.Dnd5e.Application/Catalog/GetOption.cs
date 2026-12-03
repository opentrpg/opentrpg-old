using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record OptionDetailDto(
    string Index,
    string Name,
    string SetId,
    string SetName,
    IReadOnlyList<string> Description,
    string? PrerequisitesText,
    string? Trigger,
    string? Category,
    bool Repeatable,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public static OptionDetailDto From(OptionDefinition o, string setName) => new(
        o.Index, o.Name, o.SetId, setName, o.Description, o.PrerequisitesText, ElementConditions.Trigger(o.Trigger), o.Category, o.Repeatable, o.Source)
    {
        Provenance = CatalogProvenance.Parse(o.ProvenanceJson),
    };
}

public sealed class GetOptionHandler(ICatalogRepository catalog)
{
    public async Task<OptionDetailDto> HandleAsync(string index, CancellationToken cancellationToken = default)
    {
        var option = await catalog.GetOptionAsync(index, cancellationToken) ?? throw CatalogErrors.OptionNotFound();
        var set = (await catalog.ListOptionSetsAsync([option.SetId], cancellationToken)).FirstOrDefault();
        return OptionDetailDto.From(option, set?.Name ?? option.SetId);
    }
}
