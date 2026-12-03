using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public const int MaxAllows = 2;

    private string? Timing(string path, string? value)
    {
        if (value is null)
        {
            return null;
        }

        if (EnumNames.TryParse(value.Trim(), out ResourceTiming timing))
        {
            return timing == ResourceTiming.Any ? null : timing.ToString();
        }

        AddError(path, string.Format(Strings.PackTimingUnknown, string.Join(", ", Enum.GetNames<ResourceTiming>())));
        return null;
    }

    private List<string>? Allows(string path, List<string?>? values)
    {
        if (values is null || values.Count == 0)
        {
            return null;
        }

        if (values.Count > MaxAllows)
        {
            AddError(path, string.Format(Strings.PackAllowsTooMany, MaxAllows));
            return null;
        }

        var result = new List<string>();
        for (var i = 0; i < values.Count; i++)
        {
            if (!EnumNames.TryParse(values[i]?.Trim(), out ResourceAllowance allowance))
            {
                AddError($"{path}[{i}]", string.Format(Strings.PackAllowsUnknown, string.Join(", ", Enum.GetNames<ResourceAllowance>())));
            }
            else if (result.Contains(allowance.ToString()))
            {
                AddError($"{path}[{i}]", Strings.PackAllowsDuplicate);
            }
            else
            {
                result.Add(allowance.ToString());
            }
        }

        return result.Count == 0 ? null : result;
    }
}
