using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class PanelEffectRunner
{
    private List<PanelEffectResultDto> End(IReadOnlyList<PanelEffect> effects)
    {
        var states = effects.Where(e => e.Kind == PanelEffectKinds.State && e.Key is not null).ToList();
        states.ForEach(state => character.EndState(state.Key!, now));
        var concentrating = effects.Any(e => e.Kind == PanelEffectKinds.Concentrate && e.Spell is not null && e.Spell == character.ConcentratingOnSpellIndex);
        if (concentrating)
        {
            character.SetConcentration(null, now);
        }

        List<PanelEffectResultDto> results = states.Count > 0 || !concentrating ? [new PanelEffectResultDto(PanelEffectKinds.State) { Success = false }] : [];
        if (concentrating)
        {
            results.Add(new PanelEffectResultDto(PanelEffectKinds.Concentrate) { Success = false });
        }

        return results;
    }

    private PanelEffectResultDto Counter(PanelEffect effect)
    {
        var counter = sheet.Counters.FirstOrDefault(c => c.Key == effect.Key)
            ?? throw AppException.Validation("row", string.Format(Strings.CharCounterNotFound, effect.Key));
        var amount = Rolled(effect.Expr!);
        var total = character.AddToCounter(counter, amount, Round, now);
        return new PanelEffectResultDto(effect.Kind) { Key = counter.Key, Value = amount, Total = total, Dice = context.Evaluate(effect.Expr)?.Text };
    }
}
