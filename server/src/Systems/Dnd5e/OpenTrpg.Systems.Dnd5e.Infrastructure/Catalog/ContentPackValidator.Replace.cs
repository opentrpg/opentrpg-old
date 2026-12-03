using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private ChoiceReplace? Replace(string path, PackReplaceJson? replace)
    {
        if (replace is null)
        {
            return null;
        }

        var policy = replace.Policy?.Trim();
        if (string.IsNullOrEmpty(policy))
        {
            AddError($"{path}.policy", Strings.PackRequiredField);
            return null;
        }

        if (!ChoiceReplace.Policies.Contains(policy, StringComparer.Ordinal))
        {
            AddError($"{path}.policy", string.Format(Strings.PackAllowedHere, string.Join(", ", ChoiceReplace.Policies)));
            return null;
        }

        var levels = ReplaceLevels($"{path}.levels", replace.Levels, policy);
        var rest = ReplaceRest($"{path}.rest", replace.Rest, policy);
        var count = replace.Count is null ? ChoiceReplace.DefaultCount : RequiredInt($"{path}.count", replace.Count, 1, ChoiceReplace.MaxCount);
        if (count is null || (policy == ChoiceReplace.AtLevels && levels is null) || (policy == ChoiceReplace.OnRest && rest is null))
        {
            return null;
        }

        return new ChoiceReplace(policy, levels, rest, count.Value);
    }

    private List<int>? ReplaceLevels(string path, List<int?>? values, string policy)
    {
        if (policy != ChoiceReplace.AtLevels)
        {
            if (values is not null)
            {
                AddError(path, string.Format(Strings.PackReplaceOnlyWithPolicy, ChoiceReplace.AtLevels));
            }

            return null;
        }

        if (values is not { Count: > 0 })
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        var levels = new List<int>();
        for (var i = 0; i < values.Count; i++)
        {
            if (RequiredInt($"{path}[{i}]", values[i], 1, 20) is { } level && !levels.Contains(level))
            {
                levels.Add(level);
            }
        }

        return levels.Count == 0 ? null : levels.Order().ToList();
    }

    private string? ReplaceRest(string path, string? value, string policy)
    {
        var rest = value?.Trim();
        if (policy != ChoiceReplace.OnRest)
        {
            if (rest is not null)
            {
                AddError(path, string.Format(Strings.PackReplaceOnlyWithPolicy, ChoiceReplace.OnRest));
            }

            return null;
        }

        if (string.IsNullOrEmpty(rest))
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        if (!ChoiceReplace.Rests.Contains(rest, StringComparer.Ordinal))
        {
            AddError(path, string.Format(Strings.PackAllowedHere, string.Join(", ", ChoiceReplace.Rests)));
            return null;
        }

        return rest;
    }
}
