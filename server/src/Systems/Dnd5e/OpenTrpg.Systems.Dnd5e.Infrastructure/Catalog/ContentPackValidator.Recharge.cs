using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private RechargeKind? RechargeValue(string path, string? value)
    {
        if (value is not null && EnumNames.TryParse(value.Trim(), out RechargeKind kind))
        {
            return kind;
        }

        AddError(path, string.Format(Strings.PackRechargeUnknown, string.Join(", ", Enum.GetNames<RechargeKind>())));
        return null;
    }

    private string? RechargeText(string path, string? value, bool custom)
    {
        var text = value?.Trim();
        if (string.IsNullOrEmpty(text))
        {
            if (custom)
            {
                AddError(path, Strings.PackRechargeTextRequired);
            }

            return null;
        }

        if (!custom)
        {
            AddError(path, Strings.PackRechargeTextOnlyCustom);
            return null;
        }

        if (text.Length > GrantUses.RechargeTextMaxLength)
        {
            AddError(path, string.Format(Strings.PackMaxCharacters, GrantUses.RechargeTextMaxLength));
            return null;
        }

        return text;
    }

    private Dictionary<string, object?>? Uses(string path, PackUsesJson? uses, bool item = false)
    {
        if (uses is null)
        {
            return null;
        }

        var max = RequiredInt($"{path}.max", uses.Max, GrantUses.MinMax, GrantUses.MaxMax);
        var recharge = string.IsNullOrWhiteSpace(uses.Recharge) ? RechargeKind.LongRest : RechargeValue($"{path}.recharge", uses.Recharge);
        var text = RechargeText($"{path}.rechargeText", uses.RechargeText, recharge == RechargeKind.Custom);
        var regain = Regain($"{path}.regain", uses.Regain, item);
        if (max is null || recharge is null)
        {
            return null;
        }

        var result = new Dictionary<string, object?> { ["max"] = max, ["recharge"] = recharge.Value.ToString() };
        if (text is not null)
        {
            result["rechargeText"] = text;
        }

        if (regain is not null)
        {
            result["regain"] = regain;
        }

        if (Nested(path, uses, uses.Localized) is { } localized)
        {
            result["localized"] = localized;
        }

        return result;
    }

    private static GrantUses? GrantUsesOf(Dictionary<string, object?>? uses) =>
        uses is null
            ? null
            : new GrantUses((int)uses["max"]!, Enum.Parse<RechargeKind>((string)uses["recharge"]!)) { RechargeText = uses.GetValueOrDefault("rechargeText") as string, Regain = uses.GetValueOrDefault("regain") as string, Localized = uses.GetValueOrDefault("localized") as System.Text.Json.Nodes.JsonObject };
}
