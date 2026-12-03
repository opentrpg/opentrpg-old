using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner
{
    private sealed partial class PlanContext
    {
        private static string ToolNote(LevelChoiceRule rule)
        {
            var note = OriginOptionDescriptions.ToolChoiceNote(Math.Max(1, rule.Choose));
            return rule.Note.Length == 0 ? note : $"{note} {rule.Note}";
        }

        private List<PlannedOption> SetOptions(LevelChoiceRule rule, string setId, IReadOnlyList<string>? from, IReadOnlyList<string> alsoFrom, string? subclass = null)
        {
            var facts = subclass is null || Facts.Pending.Contains(subclass) || character.Classes.Any(c => c.SubclassIndex == subclass)
                ? Facts
                : Facts with { Pending = Facts.Pending.Append(subclass).ToHashSet(StringComparer.Ordinal) };
            var allowed = from?.Select(NormalizeIndex).ToHashSet(StringComparer.Ordinal);
            var taken = _active.Select(p => p.Item.Index).Where(i => !IsOwn(rule, i)).ToHashSet(StringComparer.Ordinal);
            return options
                .Where(o => (allowed is null ? o.SetId == setId : allowed.Contains(o.Index)) || alsoFrom.Contains(o.SetId, StringComparer.Ordinal))
                .Where(o => (!taken.Contains(o.Index) || o.Repeatable) && !o.CreationOnly)
                .Select(o =>
                {
                    var reason = PrerequisiteEvaluator.WhyNot(o.Prerequisites, facts);
                    return new PlannedOption(o.Index, o.Name, o.Description, o.PrerequisitesText ?? PrerequisitesText(o.Prerequisites), reason is null, reason, null, o, Preview(o))
                    {
                        Cost = OptionCosts.Of(o, character, options, ResourceNames.GetValueOrDefault),
                        Requirements = Dnd5eRequirements.FromPrerequisites(o.Prerequisites, o.PrerequisitesText, facts),
                        Trigger = ElementConditions.Trigger(o.Trigger),
                    };
                })
                .ToList();
        }

        private List<PlannedOption> WeaponOptions(LevelChoiceRule rule, ChoiceFilter filter)
        {
            var keys = character.Proficiencies.Where(p => p.Type == ProficiencyType.Weapon).Select(p => p.Key).ToHashSet(StringComparer.Ordinal);
            return Weapons
                .Where(w => w.Index is not null && w.Dnd5e.Rarity is null)
                .Where(w => rule.From is null || rule.From.Contains(w.Index!, StringComparer.Ordinal))
                .Where(w => filter.WeaponCategories.Count == 0
                    || filter.WeaponCategories.Any(c => (w.Subcategory ?? string.Empty).StartsWith(c, StringComparison.OrdinalIgnoreCase)))
                .Where(w => filter.Firearms is null || w.Dnd5e.Properties.Contains(ProficiencyKeys.FirearmProperty, StringComparer.OrdinalIgnoreCase) == filter.Firearms)
                .Select(w =>
                {
                    var has = !IsOwn(rule, w.Index!) && (keys.Contains(w.Index!) || ProficiencyKeys.WeaponGroups(w.Subcategory, w.Dnd5e.Properties).Any(keys.Contains));
                    return new PlannedOption(w.Index!, w.Name, OriginOptionDescriptions.Weapon(w), null, !has, has ? Strings.CharPlanWeaponProficiencyAlreadyHave : null, null, null, [])
                    {
                        ItemId = w.Id.ToString(),
                        TextSource = w.Source,
                        LocalizedJson = w.LocalizedJson,
                    };
                })
                .ToList();
        }

        private PlannedOption ToolOption(string value)
        {
            var item = Tools.FirstOrDefault(t => string.Equals(t.Index, value, StringComparison.Ordinal));
            return item is null
                ? Simple(value, value, [])
                : ItemOption(value, item, OriginOptionDescriptions.Tool(item));
        }

        private List<PlannedOption> LanguageOptions(LevelChoiceRule rule)
        {
            var known = character.Proficiencies
                .Where(p => p.Type == ProficiencyType.Language)
                .Select(p => p.Key)
                .ToHashSet(StringComparer.OrdinalIgnoreCase);
            return Languages
                .Select(l =>
                {
                    var has = !IsOwn(rule, l.Name) && !IsOwn(rule, l.Index) && (known.Contains(l.Name) || known.Contains(l.Index));
                    var description = OriginOptionDescriptions.Languages.Any(k => string.Equals(k.Name, l.Name, StringComparison.OrdinalIgnoreCase))
                        ? OriginOptionDescriptions.Language(l.Name)
                        : CatalogJson.StringList(l.DescriptionJson) is { Count: > 0 } own ? own : OriginOptionDescriptions.Language(l.Name);
                    return new PlannedOption(l.Name, l.Name, description, null, !has, has ? Strings.CharPlanLanguageAlreadyKnown : null, null, null, [])
                    {
                        TextSource = l.Source,
                        LocalizedJson = l.LocalizedJson,
                    };
                })
                .ToList();
        }

        private string? PrerequisitesText(OptionPrerequisites prerequisites) => PrerequisiteEvaluator.Text(prerequisites, Name, definition.Index);

        private string Name(string index) =>
            Names(index)
            ?? _options.GetValueOrDefault(index)?.Name
            ?? _spells.GetValueOrDefault(index)?.Name
            ?? subclasses.FirstOrDefault(s => s.Index == index)?.Name
            ?? BreakdownLabels.Class(index);

        private PrerequisiteFacts Facts => _facts ??= new PrerequisiteFacts
        {
            Character = character,
            Sheet = sheet,
            ClassIndex = definition.Index,
            ClassLevel = newLevel,
            CharacterLevel = CharacterLevel ?? character.TotalLevel + 1,
            Picks = _active.Select(p => p.Item.Index).Concat(pendingPicks).ToHashSet(StringComparer.Ordinal),
            Pending = pendingPicks,
            Size = Size,
            IsPactClass = IsPactClass,
            Name = Name,
            CurrentPactBoon = _active.FirstOrDefault(p => p.SetId == OptionSets.PactBoons)?.Item is { } boon ? Names(boon.Index) ?? boon.Name
                : pendingPicks.Select(p => _options.GetValueOrDefault(p)).FirstOrDefault(o => o?.SetId == OptionSets.PactBoons) is { } pending ? Name(pending.Index) : null,
            Detailed = true,
        };

        private PlannedOption SubclassOption(SubclassDefinition subclass)
        {
            var reason = PrerequisiteEvaluator.WhyNot(subclass.Prerequisites, Facts);
            return new PlannedOption(
                subclass.Index,
                subclass.Name,
                subclass.Description,
                subclass.PrerequisitesText ?? PrerequisitesText(subclass.Prerequisites),
                reason is null,
                reason,
                null,
                null,
                [])
            {
                Requirements = Dnd5eRequirements.FromPrerequisites(subclass.Prerequisites, subclass.PrerequisitesText, Facts),
                TextSource = subclass.Source,
                LocalizedJson = subclass.LocalizedJson,
            };
        }

        private bool HasPick(string index) => _active.Any(p => p.Item.Index == index) || pendingPicks.Contains(index);

        private List<PlannedOption> ExpertiseOptions(LevelChoiceRule rule)
        {
            var known = skills.ToDictionary(s => s.Index, StringComparer.Ordinal);
            PlannedOption Skill(string key) => known.GetValueOrDefault(key) is { } s ? SkillOption(s, description: []) : Simple(key, key, []);
            var result = character.Proficiencies
                .Where(p => p.Type == ProficiencyType.Skill && (!p.Expertise || IsOwn(rule, SkillKey(p.Key))))
                .Select(p => SkillKey(p.Key))
                .Distinct(StringComparer.Ordinal)
                .OrderBy(k => k, StringComparer.Ordinal)
                .Select(Skill)
                .ToList();
            foreach (var (skill, requires) in SameLevelSkills())
            {
                if (character.FindProficiency(ProficiencyType.Skill, skill) is not null)
                {
                    continue;
                }

                var existing = result.FindIndex(o => o.Index == skill);
                if (existing < 0)
                {
                    result.Add(Skill(skill) with { Requires = requires });
                }
                else if (requires is null && result[existing].Requires is not null)
                {
                    result[existing] = result[existing] with { Requires = null };
                }
            }

            foreach (var tool in rule.Filter.Tools)
            {
                if (character.FindProficiency(ProficiencyType.Tool, tool) is { } proficiency && (!proficiency.Expertise || IsOwn(rule, tool)))
                {
                    result.Add(Tools.FirstOrDefault(t => t.Index == tool) is { } item ? ItemOption(tool, item, []) with { ItemId = null } : Simple(tool, tool, []));
                }
            }

            return rule.From is { } from ? result.Where(o => from.Contains(o.Index, StringComparer.Ordinal)).ToList() : result;
        }

        private static string SkillKey(string key) => key.StartsWith("skill-", StringComparison.Ordinal) ? key["skill-".Length..] : key;
    }
}
