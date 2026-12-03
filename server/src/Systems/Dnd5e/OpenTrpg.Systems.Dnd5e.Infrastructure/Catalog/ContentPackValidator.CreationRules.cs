using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int AbilityScoreCount = 6;

    private void AbilityScoreMethod(string path, PackAbilityScoreMethodJson method, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "abilityScoreMethods", method.Index);
        var kind = Closed($"{path}.kind", method.Kind, AbilityScoreMethodKinds.All, required: true);
        var name = RequiredText($"{path}.name", method.Name, NameMaxLength);
        string[] allowed = kind switch
        {
            AbilityScoreMethodKinds.Roll => ["dice", "drop"],
            AbilityScoreMethodKinds.Array => ["values"],
            AbilityScoreMethodKinds.PointBuy => ["budget", "min", "max", "costs"],
            _ => [],
        };
        foreach (var (field, present) in new[]
                 {
                     ("dice", method.Dice is not null), ("drop", method.Drop is not null), ("values", method.Values is not null),
                     ("budget", method.Budget is not null), ("min", method.Min is not null), ("max", method.Max is not null), ("costs", method.Costs is not null),
                 })
        {
            if (present && kind is not null && !allowed.Contains(field))
            {
                AddError($"{path}.{field}", string.Format(Strings.PackPanelFieldNotForKind, field, kind));
            }
        }

        var data = kind switch
        {
            AbilityScoreMethodKinds.Roll => RollMethod(path, method),
            AbilityScoreMethodKinds.Array => new AbilityScoreMethodData { Values = ArrayValues($"{path}.values", method.Values) },
            AbilityScoreMethodKinds.PointBuy => PointBuyMethod(path, method),
            _ => null,
        };
        if (index is not null && kind is not null && data is not null)
        {
            rows.AbilityScoreMethods.Add(new AbilityScoreMethodDefinition
            {
                Index = index,
                Kind = kind,
                Name = name,
                LocalizedNamesJson = LocalizedNames($"{path}.localizedNames", method.LocalizedNames),
                Description = Paragraphs($"{path}.description", method.Description),
                DataJson = data.Serialize(),
                ProvenanceJson = Provenance(path, method.Provenance),
                Source = _id,
            });
        }
    }

    private AbilityScoreMethodData RollMethod(string path, PackAbilityScoreMethodJson method)
    {
        var parts = method.Dice?.Trim().ToLowerInvariant().Split('d');
        int? count = parts is [var c, _] && int.TryParse(c, NumberStyles.None, CultureInfo.InvariantCulture, out var n) && n is >= 1 and <= 10 ? n : null;
        int? sides = parts is [_, var s] && int.TryParse(s, NumberStyles.None, CultureInfo.InvariantCulture, out var d) && d is >= 2 and <= 20 ? d : null;
        if (count is null || sides is null)
        {
            AddError($"{path}.dice", Strings.PackExpressionInvalid);
        }

        var drop = OptionalInt($"{path}.drop", method.Drop, 0, Math.Max(0, (count ?? 1) - 1));
        return new AbilityScoreMethodData { Count = count, Sides = sides, Drop = drop ?? 0 };
    }

    private List<int>? ArrayValues(string path, List<int?>? values)
    {
        if (values is not { Count: AbilityScoreCount } || values.Any(v => v is not (>= Domain.Rules.AbilityRules.MinScore and <= Domain.Rules.AbilityRules.MaxScore)))
        {
            AddError(path, string.Format(Strings.PackAbilityMethodValues, AbilityScoreCount));
            return null;
        }

        return values.Select(v => v!.Value).ToList();
    }

    private AbilityScoreMethodData PointBuyMethod(string path, PackAbilityScoreMethodJson method)
    {
        var min = RequiredInt($"{path}.min", method.Min, Domain.Rules.AbilityRules.MinScore, Domain.Rules.AbilityRules.MaxScore);
        var max = RequiredInt($"{path}.max", method.Max, min ?? Domain.Rules.AbilityRules.MinScore, Domain.Rules.AbilityRules.MaxScore);
        var budget = RequiredInt($"{path}.budget", method.Budget, 1, 999);
        var costs = new Dictionary<int, int>();
        for (var score = min ?? 0; min is not null && max is not null && score <= max; score++)
        {
            var key = score.ToString(CultureInfo.InvariantCulture);
            if (method.Costs?.GetValueOrDefault(key) is { } cost and >= 0 and <= 999)
            {
                costs[score] = cost;
            }
            else
            {
                AddError($"{path}.costs.{key}", Strings.PackRequiredField);
            }
        }

        return new AbilityScoreMethodData { Min = min, Max = max, Budget = budget, Costs = costs };
    }

    private void HitPointMode(string path, PackHitPointModeJson mode, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "hitPointModes", mode.Index);
        var kind = Closed($"{path}.kind", mode.Kind, HitPointModeKinds.All, required: true);
        var name = RequiredText($"{path}.name", mode.Name, NameMaxLength);
        if (index is not null && kind is not null)
        {
            rows.HitPointModes.Add(new HitPointModeDefinition
            {
                Index = index,
                Kind = kind,
                Name = name,
                LocalizedNamesJson = LocalizedNames($"{path}.localizedNames", mode.LocalizedNames),
                ProvenanceJson = Provenance(path, mode.Provenance),
                Source = _id,
            });
        }
    }
}
