using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private (Dictionary<int, double> Budget, string? Scale) ChallengeBudget(string path, PackCompanionJson companion, ref bool valid)
    {
        var scale = Scale($"{path}.scale", companion.Scale);
        if (companion.Scale is not null && scale is null)
        {
            valid = false;
        }
        else if (companion.Scale is not null && companion.CrBudgetByLevel is null)
        {
            AddError($"{path}.scale", Strings.PackScaleNeedsTable);
            valid = false;
        }

        var (minKey, maxKey) = ScaleVariables.KeyRange(scale);
        var budget = new Dictionary<int, double>();
        foreach (var (levelText, value) in companion.CrBudgetByLevel ?? [])
        {
            var entryPath = $"{path}.crBudgetByLevel.{levelText}";
            if (!int.TryParse(levelText, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level < minKey || level > maxKey)
            {
                AddError(entryPath, scale is null ? Strings.PackKeyMustBeLevel1To20 : string.Format(Strings.PackKeyOutOfRange, minKey, maxKey));
                valid = false;
            }
            else if (value is not { } total || total is < 0 or > 100 || double.IsNaN(total))
            {
                AddError(entryPath, Strings.PackTotalChallengeRating);
                valid = false;
            }
            else
            {
                budget[level] = total;
            }
        }

        return (budget, scale);
    }
}
