using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static partial class PanelResolver
{
    private static bool IsActive(PanelRow row, Dnd5eCharacter character, IReadOnlyList<string> states)
    {
        var concentrates = row.Effects?.Any(e => e.Kind == PanelEffectKinds.Concentrate && e.Spell is not null && e.Spell == character.ConcentratingOnSpellIndex) ?? false;
        if (row.Kind == PanelKinds.Target)
        {
            var spell = row.Effects?.Any(e => e.Kind == PanelEffectKinds.Concentrate) ?? false;
            return states.Any(character.HasState) && (!spell || concentrates);
        }

        return states.Any(character.HasState) || concentrates;
    }

    private static bool Resolved(PanelRowDto row)
    {
        var resourceHeld = row.Resource is null || row.Uses is not null;
        var costHeld = row.Cost is null || row.CostUses is not null;
        return row.Kind switch
        {
            PanelKinds.Counter or PanelKinds.Boxes or PanelKinds.Pool or PanelKinds.StoredRolls => row.Uses is not null && costHeld,
            PanelKinds.Die => row.Die is not null && resourceHeld,
            PanelKinds.HitPointCast => true,
            _ => resourceHeld && costHeld,
        };
    }

    private static PanelRowDto WithCastLevels(PanelRowDto row, ClassSpellcastingInfo? casting, int classLevel, IReadOnlyList<CharacterResourceDto> resources)
    {
        if (casting is not { Progression: ClassSpellcastingInfo.HitPoints, HitPointCost: { } cost })
        {
            return row with { Levels = [] };
        }

        var max = Math.Min(casting.MaxSpellLevelAt(classLevel) ?? 0, cost.Count);
        var uses = resources.FirstOrDefault(r => r.IsAuto && r.Key == casting.UsesResource);
        var from = casting.MaxSpellLevels?.Where(e => e.Value > 0).Select(e => (int?)e.Key).Min();
        return row with
        {
            Resource = casting.UsesResource,
            Uses = uses is null ? null : new UsesDto(uses.Max, uses.Used),
            Levels = [.. Enumerable.Range(1, Math.Max(0, max)).Select(level => new PanelCastLevelDto(level, cost[level - 1]))],
            FromLevel = max > 0 ? null : from,
        };
    }
}
