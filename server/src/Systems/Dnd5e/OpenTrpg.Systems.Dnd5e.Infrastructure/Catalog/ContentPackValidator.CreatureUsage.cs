using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private CreatureUsageDto? CreatureUsage(string path, PackCreatureUsageJson? usage)
    {
        if (usage is null)
        {
            return null;
        }

        if (usage.RechargeRoll is { } roll)
        {
            if (usage.Max is not null)
            {
                AddError($"{path}.max", Strings.PackCreatureUsageShape);
            }

            if (usage.Recharge is not null)
            {
                AddError($"{path}.recharge", Strings.PackCreatureUsageShape);
            }

            var die = RollOnRest.ParseDie(roll.Dice);
            if (die is null)
            {
                AddError($"{path}.rechargeRoll.dice", string.Format(Strings.PackDieInvalid, string.Join(", ", RollOnRest.AllowedDice.Select(d => $"1d{d}"))));
            }

            var min = RequiredInt($"{path}.rechargeRoll.min", roll.Min, 2, die ?? 100);
            return die is not null && min is not null ? new CreatureUsageDto(null, null, new CreatureRechargeRollDto($"1d{die}", min.Value)) : null;
        }

        var max = RequiredInt($"{path}.max", usage.Max, GrantUses.MinMax, GrantUses.MaxMax);
        RechargeKind? recharge = null;
        if (string.IsNullOrWhiteSpace(usage.Recharge))
        {
            AddError($"{path}.recharge", Strings.PackRequiredField);
        }
        else if (EnumNames.TryParse(usage.Recharge.Trim(), out RechargeKind kind) && kind != RechargeKind.Custom)
        {
            recharge = kind;
        }
        else
        {
            AddError($"{path}.recharge", string.Format(Strings.PackRechargeUnknown, string.Join(", ", Enum.GetNames<RechargeKind>().Where(n => n != nameof(RechargeKind.Custom)))));
        }

        return max is not null && recharge is not null ? new CreatureUsageDto(max, recharge.Value.ToString(), null) : null;
    }
}
