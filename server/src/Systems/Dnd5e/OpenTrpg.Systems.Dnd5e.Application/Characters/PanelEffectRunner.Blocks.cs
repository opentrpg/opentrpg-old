using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class PanelEffectRunner
{
    public IReadOnlyList<PanelEffectResultDto> Use(PanelRow row)
    {
        character.SpendAutoResource(row.Resource!, 1, now);
        var dice = CharacterSheetService.AutoResourceTemplates(character, sheet).FirstOrDefault(t => t.Key == row.Resource)?.Dice;
        return [new PanelEffectResultDto(row.Kind) { Value = 1, Dice = dice }, .. (row.Effects ?? []).Select(Run)];
    }

    public IReadOnlyList<PanelEffectResultDto> Target(PanelRow row)
    {
        if (!parameters.End)
        {
            _targetName = string.IsNullOrWhiteSpace(parameters.Name)
                ? throw AppException.Validation("params.name", Strings.CharPanelTargetNameRequired)
                : parameters.Name;
        }

        return Action(row);
    }

    public IReadOnlyList<PanelEffectResultDto> StoredRoll(PanelRow row)
    {
        var value = parameters.Value ?? throw AppException.Validation("params.value", Strings.CharPanelStoredRollRequired);
        character.UseAutoResourceRoll(row.Resource!, value, now);
        return [new PanelEffectResultDto(row.Kind) { Value = value }];
    }

    public IReadOnlyList<PanelEffectResultDto> HitPointCast()
    {
        var level = parameters.SlotLevel ?? throw AppException.Validation("params.slotLevel", Strings.CharPanelSlotLevelRequired);
        var casting = sheet.Spellcasting.FirstOrDefault(s => s.ClassIndex == classIndex && s.Progression == ClassSpellcastingInfo.HitPoints)
            ?? throw AppException.Validation("classIndex", Strings.CharActionNoHitPointCasting);
        if (level < 1 || level > casting.MaxSpellLevel || level > casting.HitPointCost.Count)
        {
            throw AppException.Validation("params.slotLevel", string.Format(Strings.CharMaxSpellLevel, casting.MaxSpellLevel));
        }

        var resource = character.AutoResource(casting.UsesResource!);
        var lost = character.CastWithHitPoints(casting.UsesResource!, character.LabelOf(resource), casting.HitPointCost[level - 1], now);
        return [new PanelEffectResultDto(PanelKinds.HitPointCast) { Value = lost }];
    }
}
