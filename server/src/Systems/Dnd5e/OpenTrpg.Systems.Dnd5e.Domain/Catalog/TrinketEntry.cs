using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class TrinketEntry
{
    public const int MinRoll = 1;
    public const int MaxRoll = 100;

    public required string Source { get; init; }

    public int Roll { get; init; }

    public required string ItemIndex { get; init; }
}
