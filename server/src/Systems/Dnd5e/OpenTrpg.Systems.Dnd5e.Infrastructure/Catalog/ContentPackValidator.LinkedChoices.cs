using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, OptionChoiceRule Rule, OptionChoiceRule Linked)> _withinLinks = [];

    private readonly List<(string Path, string Parent)> _parentReferences = [];

    private ChoiceLink? LinkOf(string path, PackLinkedToJson? link)
    {
        if (link is null)
        {
            return null;
        }

        var choice = link.Choice?.Trim();
        var rule = link.Rule?.Trim();
        var valid = true;
        if (string.IsNullOrEmpty(choice))
        {
            AddError($"{path}.choice", Strings.PackRequiredField);
            valid = false;
        }
        else if (choice != ChoiceLink.AbilityIncrease && (choice.Length > LevelChoiceRule.KeyMaxLength || !IndexPattern().IsMatch(choice)))
        {
            AddError($"{path}.choice", Strings.PackLinkedChoiceInvalid);
            valid = false;
        }

        if (rule is null || !ChoiceLink.Rules.Contains(rule))
        {
            AddError($"{path}.rule", string.Format(Strings.PackLinkedRuleUnknown, string.Join(", ", ChoiceLink.Rules)));
            valid = false;
        }

        return valid ? new ChoiceLink(choice!, rule!) : null;
    }

    private string? ParentOf(string path, string? value, string? index)
    {
        var parent = Reference(path, value);
        if (parent is null)
        {
            return null;
        }

        if (parent == index)
        {
            AddError(path, Strings.PackOptionParentSelf);
            return null;
        }

        _parentReferences.Add((path, parent));
        return parent;
    }

    private void CheckLinks(List<(string Path, OptionChoiceRule Rule)> rules, bool abilityIncrease, bool atLevels)
    {
        foreach (var (path, rule) in rules)
        {
            if (rule.LinkedTo is not { } link)
            {
                continue;
            }

            var linkPath = $"{path}.linkedTo";
            if (link.IsSame && rule.Choose != 1)
            {
                AddError($"{path}.choose", Strings.PackLinkedSameChooseOne);
            }

            if (link.IsSame && rule.Replace is not null)
            {
                AddError($"{path}.replace", Strings.PackLinkedSameNoReplace);
            }

            if (link.FromAbilityIncrease)
            {
                if (atLevels || !abilityIncrease)
                {
                    AddError($"{linkPath}.choice", Strings.PackLinkedAbilityIncreaseMissing);
                }
                else if (link.IsWithin)
                {
                    AddError($"{linkPath}.rule", Strings.PackLinkedWithinOptionSets);
                }
                else if (rule.Kind != LevelChoiceKind.SavingThrow)
                {
                    AddError($"{linkPath}.rule", Strings.PackLinkedSameKinds);
                }

                continue;
            }

            if (link.Choice == rule.Key)
            {
                AddError($"{linkPath}.choice", Strings.PackLinkedSelf);
                continue;
            }

            var sibling = Sibling(rules, rule, link.Choice);
            if (sibling is null)
            {
                AddError($"{linkPath}.choice", string.Format(Strings.PackLinkedChoiceMissing, link.Choice));
                continue;
            }

            if (Cycles(rules, rule))
            {
                AddError($"{linkPath}.choice", string.Format(Strings.PackLinkedCycle, rule.Key, link.Choice));
                continue;
            }

            if (link.IsSame && sibling.Kind != rule.Kind)
            {
                AddError($"{linkPath}.rule", Strings.PackLinkedSameKinds);
            }
            else if (link.IsSame && sibling.Choose != 1)
            {
                AddError($"{linkPath}.choice", Strings.PackLinkedSameChooseOne);
            }
            else if (link.IsWithin && (rule.Kind != LevelChoiceKind.OptionSet || sibling.Kind != LevelChoiceKind.OptionSet))
            {
                AddError($"{linkPath}.rule", Strings.PackLinkedWithinOptionSets);
            }
            else if (link.IsWithin)
            {
                _withinLinks.Add((linkPath, rule, sibling));
            }
        }
    }

    private static OptionChoiceRule? Sibling(List<(string Path, OptionChoiceRule Rule)> rules, OptionChoiceRule rule, string key) =>
        rules.Select(r => r.Rule).FirstOrDefault(r => r.Key == key && r.Level == rule.Level);

    private static bool Cycles(List<(string Path, OptionChoiceRule Rule)> rules, OptionChoiceRule rule)
    {
        var seen = new HashSet<string>(StringComparer.Ordinal) { rule.Key };
        var current = rule.LinkedTo;
        while (current is { FromAbilityIncrease: false } && Sibling(rules, rule, current.Choice) is { } next)
        {
            if (!seen.Add(next.Key))
            {
                return next.Key == rule.Key;
            }

            current = next.LinkedTo;
        }

        return false;
    }

    private void CheckLinkReferences(ContentPackRows rows)
    {
        var indexes = rows.Options.Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, parent) in _parentReferences.Where(p => !indexes.Contains(p.Parent)))
        {
            AddError(path, string.Format(Strings.PackOptionParentNotInPack, parent));
        }

        foreach (var (path, rule, linked) in _withinLinks)
        {
            var children = Offered(rows, rule);
            if (children.Count == 0 || children.Any(o => o.Parent is null))
            {
                AddError($"{path}.rule", Strings.PackLinkedWithinParents);
                continue;
            }

            var parents = Offered(rows, linked).Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
            foreach (var child in children.Where(c => !parents.Contains(c.Parent!)))
            {
                AddError($"{path}.choice", string.Format(Strings.PackLinkedWithinParentOutside, child.Index, child.Parent));
            }
        }
    }

    private static List<OptionDefinition> Offered(ContentPackRows rows, OptionChoiceRule rule)
    {
        var from = LevelChoiceJson.ParseStringList(rule.FromJson);
        return rows.Options.Where(o => from is not null ? from.Contains(o.Index, StringComparer.Ordinal) : o.SetId == rule.SetId).ToList();
    }
}
