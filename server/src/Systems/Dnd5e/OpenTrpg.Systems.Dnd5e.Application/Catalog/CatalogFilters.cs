using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record SpellFilter(string? Search, int? Level, string? ClassIndex, string? School, bool? Ritual, bool? Concentration)
{
    public string? Tag { get; init; }
}
