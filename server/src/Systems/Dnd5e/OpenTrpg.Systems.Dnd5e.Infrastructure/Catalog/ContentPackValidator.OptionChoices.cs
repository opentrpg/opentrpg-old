using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void LevelChoice(string path, PackLevelChoiceJson rule, string classIndex, string? subclassIndex, ContentPackRows rows, SubclassSpellcasting? spellcasting = null)
    {
        var parsed = ParseLevelChoice(path, rule, levelRequired: true, spellcasting);
        OnlyInOptionChoices(path, rule);
        if (parsed is not { Level: { } level, Kind: { } kind, Choose: { } choose } || parsed.Key.Length == 0)
        {
            return;
        }

        var key = parsed.Key;
        if (parsed.After is { } after)
        {
            _afterReferences.Add(($"{path}.after", classIndex, subclassIndex, level, key, after));
        }

        var id = LevelChoiceRule.IdFor(classIndex, subclassIndex, level, key);
        if (!Record("levelChoiceRules", id, path))
        {
            return;
        }

        rows.LevelChoiceRules.Add(new LevelChoiceRule
        {
            Id = id,
            ClassIndex = classIndex,
            SubclassIndex = subclassIndex,
            Level = level,
            Key = key,
            Name = parsed.Name,
            LocalizedJson = Localized(path, rule, rule.Localized),
            Kind = kind,
            SetId = parsed.SetId,
            Choose = choose,
            FromJson = parsed.FromJson,
            FilterJson = parsed.Filter,
            ReplacePolicy = parsed.Replace?.Policy,
            ReplaceLevelsJson = parsed.Replace?.LevelsJson,
            ReplaceRest = parsed.Replace?.Rest,
            ReplaceCount = parsed.Replace?.Count,
            Cumulative = parsed.Cumulative,
            Note = parsed.Note,
            After = parsed.After,
            AlsoFromJson = parsed.AlsoFromJson,
            Source = _id,
        });
    }

    private static readonly LevelChoiceKind[] OptionChoiceKinds =
    [
        LevelChoiceKind.OptionSet, LevelChoiceKind.Skill, LevelChoiceKind.Expertise, LevelChoiceKind.Tool, LevelChoiceKind.Language,
        LevelChoiceKind.CantripsKnown, LevelChoiceKind.SpellsKnown, LevelChoiceKind.SavingThrow, LevelChoiceKind.Weapon, LevelChoiceKind.Resistance,
        LevelChoiceKind.Custom,
    ];

    private string? OptionChoices(string path, List<PackLevelChoiceJson?>? rules, string? optionIndex, bool atLevels, bool abilityIncrease)
    {
        if (rules is null)
        {
            return null;
        }

        var result = new List<OptionChoiceRule>();
        var linked = new List<(string Path, OptionChoiceRule Rule)>();
        var keys = new HashSet<string>(StringComparer.Ordinal);
        ForEach(path, rules, (rulePath, rule) =>
        {
            if (rule.After is not null)
            {
                AddError($"{rulePath}.after", Strings.PackNotAllowedInOptionChoices);
            }

            var parsed = ParseLevelChoice(rulePath, rule, levelRequired: atLevels, allowedKinds: OptionChoiceKinds);
            if (parsed is not { Kind: { } kind, Choose: { } choose } || parsed.Key.Length == 0)
            {
                return;
            }

            if (!keys.Add(atLevels ? $"{parsed.Key}@{parsed.Level}" : parsed.Key))
            {
                AddError($"{rulePath}.key", Strings.PackKeyRepeatedInOption);
                return;
            }

            if (optionIndex is not null && OptionChoiceRule.KeyFor(optionIndex, parsed.Key).Length > Dnd5eCharacter.IndexMaxLength)
            {
                AddError($"{rulePath}.key", string.Format(Strings.PackOptionKeyTooLong, Dnd5eCharacter.IndexMaxLength));
                return;
            }

            var option = new OptionChoiceRule(parsed.Level, parsed.Key, parsed.Name, kind, parsed.SetId, choose, parsed.FromJson, parsed.Filter, parsed.Note, parsed.Replace, parsed.Cumulative, parsed.AlsoFromJson)
            {
                Fixed = OptionChoiceFixed($"{rulePath}.fixed", rule.Fixed, kind),
                Label = NullableText($"{rulePath}.label", rule.Label, NameMaxLength),
                LinkedTo = LinkOf($"{rulePath}.linkedTo", rule.LinkedTo),
                Localized = LocalizedNode($"{rulePath}.localized", rule, rule.Localized),
            };
            result.Add(option);
            linked.Add((rulePath, option));
        });

        CheckLinks(linked, abilityIncrease, atLevels);

        return result.Count == 0 ? null : OptionChoiceRule.Serialize(result);
    }

    private string? Reference(string path, string? value)
    {
        var index = value?.Trim();
        if (string.IsNullOrEmpty(index))
        {
            return null;
        }

        if (index.Length > IndexMaxLength || !IndexPattern().IsMatch(index))
        {
            AddError(path, string.Format(Strings.PackIndexInvalid, IndexMaxLength));
            return null;
        }

        return index;
    }
}
