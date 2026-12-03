using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void GenerateLevelChoices(
        string path,
        string classIndex,
        string flavor,
        int? subclassLevel,
        IReadOnlySet<int> asiLevels,
        ClassCasting? casting,
        ContentPackRows rows)
    {
        void Add(int level, string key, string name, LevelChoiceKind kind, int choose, string? filter = null, ChoiceReplace? replace = null)
        {
            var id = LevelChoiceRule.IdFor(classIndex, null, level, key);
            if ((_seen.TryGetValue("levelChoiceRules", out var seen) && seen.Contains(id))
                || rows.LevelChoiceRules.Any(r => r.ClassIndex == classIndex && r.SubclassIndex is null && r.Kind == kind
                    && (r.Level == level || kind == LevelChoiceKind.Subclass)))
            {
                return;
            }

            Record("levelChoiceRules", id, $"{path}.levels");
            rows.LevelChoiceRules.Add(new LevelChoiceRule
            {
                Id = id,
                ClassIndex = classIndex,
                Level = level,
                Key = key,
                Name = name,
                Kind = kind,
                Choose = choose,
                FilterJson = filter,
                ReplacePolicy = replace?.Policy,
                ReplaceCount = replace?.Count,
                Note = string.Empty,
                Source = _id,
            });
        }

        if (subclassLevel is { } subclass)
        {
            Add(subclass, "subclass", flavor, LevelChoiceKind.Subclass, 1);
        }

        foreach (var level in asiLevels.Order())
        {
            Add(level, "asi", "Ability Score Improvement", LevelChoiceKind.AsiOrFeat, 1);
        }

        if (casting is not { } spellcasting)
        {
            return;
        }

        for (var level = 2; level <= MaxLevels; level++)
        {
            var cantrips = (Domain.Catalog.SubclassSpellcasting.At(spellcasting.Cantrips, level) ?? 0) - (Domain.Catalog.SubclassSpellcasting.At(spellcasting.Cantrips, level - 1) ?? 0);
            if (cantrips > 0)
            {
                Add(level, "cantrips", "Cantrips Known", LevelChoiceKind.CantripsKnown, cantrips,
                    $$"""{"spellList":"{{classIndex}}","cantripsOnly":true}""");
            }

            var spells = (Domain.Catalog.SubclassSpellcasting.At(spellcasting.Spells, level) ?? 0) - (Domain.Catalog.SubclassSpellcasting.At(spellcasting.Spells, level - 1) ?? 0);
            if (spellcasting.Info.Preparation == ClassSpellcastingInfo.Known && spells > 0)
            {
                Add(level, "spells-known", "Spells Known", LevelChoiceKind.SpellsKnown, spells,
                    $$"""{"spellList":"{{classIndex}}","maxSpellLevelBySlots":true}""", replace: new ChoiceReplace(ChoiceReplace.EveryLevel));
            }
        }
    }

    private string ClassSkillChoices(string path, PackPickChoiceJson? choices)
    {
        if (choices is null)
        {
            return "{\"choose\":0,\"from\":[]}";
        }

        var from = new List<string>();
        ForEachText($"{path}.from", choices.From?.Select(o => o?.Index).ToList(), (itemPath, value) =>
        {
            var key = value.ToLowerInvariant();
            if (!_skills.ContainsKey(key))
            {
                AddError(itemPath, string.Format(Strings.PackSkillUnknown, value));
            }
            else if (!from.Contains(key))
            {
                from.Add(key);
            }
        });
        if (from.Count == 0)
        {
            from.AddRange(_skills.Keys.Order(StringComparer.Ordinal));
        }

        var choose = RequiredInt($"{path}.choose", choices.Choose, 0, from.Count) ?? 0;
        return JsonSerializer.Serialize(new { choose, from });
    }

    private ClassMulticlassing? Multiclassing(string path, PackMulticlassingJson? multiclassing, bool required)
    {
        if (multiclassing is null)
        {
            if (required)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return null;
        }

        var prerequisites = new Dictionary<string, int>(StringComparer.Ordinal);
        var anyOf = new List<IReadOnlyDictionary<string, int>>();
        foreach (var (key, value) in multiclassing.Prerequisites ?? [])
        {
            if (key == "anyOf")
            {
                if (value.ValueKind != JsonValueKind.Array || value.GetArrayLength() < 2)
                {
                    AddError($"{path}.prerequisites.anyOf", Strings.PackAnyOfAlternatives);
                    continue;
                }

                var position = 0;
                foreach (var alternative in value.EnumerateArray())
                {
                    var group = AbilityScores($"{path}.prerequisites.anyOf[{position++}]", alternative);
                    if (group.Count > 0)
                    {
                        anyOf.Add(group);
                    }
                }

                continue;
            }

            var ability = key.Trim().ToLowerInvariant();
            if (!Abilities.IsValid(ability))
            {
                AddError($"{path}.prerequisites.{key}", Strings.PackAbilityUnknownOrAnyOf);
            }
            else if (value.ValueKind != JsonValueKind.Number || !value.TryGetInt32(out var score) || score is < 1 or > 30)
            {
                AddError($"{path}.prerequisites.{key}", Strings.PackIntegerRange1To30);
            }
            else
            {
                prerequisites[ability] = score;
            }
        }

        var byLevel = new Dictionary<int, MulticlassLevelProficiencies>();
        foreach (var (key, value) in multiclassing.ProficienciesByLevel ?? [])
        {
            var levelPath = $"{path}.proficienciesByLevel.{key}";
            if (!int.TryParse(key, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var level) || level is < 2 or > MaxLevels)
            {
                AddError(levelPath, Strings.PackKeyMustBeLevel2To20);
                continue;
            }

            if (value is null)
            {
                AddError(levelPath, Strings.PackRequiredField);
                continue;
            }

            byLevel[level] = new MulticlassLevelProficiencies(
                TextList($"{levelPath}.armor", value.Armor, 50, ShortTextMaxLength).Select(a => ProficiencyKeys.NormalizeArmor(a) ?? a).ToList(),
                TextList($"{levelPath}.weapons", value.Weapons, 50, ShortTextMaxLength).Select(ProficiencyKeys.NormalizeWeapon).ToList(),
                TextList($"{levelPath}.tools", value.Tools, 50, ShortTextMaxLength));
        }

        var proficiencies = multiclassing.Proficiencies;
        var skills = OptionalInt($"{path}.proficiencies.skills", proficiencies?.Skills, 0, 4) ?? 0;
        return new ClassMulticlassing(
            prerequisites,
            TextList($"{path}.proficiencies.armor", proficiencies?.Armor, 50, ShortTextMaxLength),
            TextList($"{path}.proficiencies.weapons", proficiencies?.Weapons, 50, ShortTextMaxLength),
            TextList($"{path}.proficiencies.tools", proficiencies?.Tools, 50, ShortTextMaxLength),
            skills)
        {
            SkillsFromAnySkill = MulticlassSkillsFrom($"{path}.proficiencies.skillsFrom", proficiencies?.SkillsFrom, skills),
            AnyOf = anyOf,
            ProficienciesByLevel = byLevel,
        };
    }
}
