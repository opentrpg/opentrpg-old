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

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner
{
    private sealed partial class PlanContext
    {
        private IEnumerable<(string Skill, OptionRequirementDto? Requires)> SameLevelSkills()
        {
            IEnumerable<(string Skill, OptionRequirementDto? Requires)> Picked(string key, string index, IEnumerable<string> gained)
            {
                if (PendingChoices is null)
                {
                    return gained.Select(s => (SkillKey(s), (OptionRequirementDto?)new OptionRequirementDto(key, index)));
                }

                return PendingChoices.TryGetValue(key, out var picks) && picks.Contains(index, StringComparer.Ordinal)
                    ? gained.Select(s => (SkillKey(s), (OptionRequirementDto?)null))
                    : [];
            }

            IEnumerable<string> SubclassSkills(string subclass) => SubclassLevels
                .Where(l => l.SubclassIndex == subclass && l.Level <= newLevel)
                .SelectMany(l => l.Grants.Skills);

            if (CurrentSubclass is { } current)
            {
                foreach (var skill in SubclassSkills(current))
                {
                    yield return (SkillKey(skill), null);
                }
            }

            foreach (var choice in _planned)
            {
                var key = choice.Rule.Key;
                IEnumerable<(string, OptionRequirementDto?)> gained = choice.Rule.Kind switch
                {
                    LevelChoiceKind.Subclass => choice.Options.SelectMany(o => Picked(key, o.Index, SubclassSkills(o.Index))),
                    LevelChoiceKind.Skill => choice.Options.Where(o => o.Eligible).SelectMany(o => Picked(key, o.Index, [o.Index])),
                    LevelChoiceKind.OptionSet or LevelChoiceKind.Custom or LevelChoiceKind.AsiOrFeat => choice.Options
                        .Where(o => o.Eligible && o.Definition?.Grants.Skills is { Count: > 0 })
                        .SelectMany(o => Picked(key, o.Index, o.Definition!.Grants.Skills)),
                    _ => [],
                };
                foreach (var item in gained)
                {
                    yield return item;
                }
            }
        }

        private List<PlannedOption> SpellCandidates(LevelChoiceRule rule, ChoiceFilter filter)
        {
            var subclassIndex = rule.SubclassIndex ?? character.Classes.FirstOrDefault(c => c.ClassIndex == definition.Index)?.SubclassIndex;
            var casting = SubclassCasting(definition, subclasses, subclassIndex);
            var classList = casting?.SpellList ?? definition.Index;
            var list = filter.SpellList ?? classList;
            var expanding = list == classList ? subclasses.FirstOrDefault(s => s.Index == subclassIndex) : null;
            var maxSpellLevel = casting is not null ? SheetCalculator.MaxSpellLevel(casting.SlotsAt(newLevel)) : ClassMaxSpellLevel(definition, classLevel);
            IReadOnlyList<int> levels = rule.Kind == LevelChoiceKind.CantripsKnown || filter.CantripsOnly
                ? [0]
                : filter.SpellLevels.Count > 0
                    ? filter.SpellLevels
                    : Enumerable.Range(1, Math.Max(0, maxSpellLevel)).ToList();
            var known = character.Spells.Where(s => s.ClassIndex == definition.Index && !IsOwn(rule, s.SpellIndex)).Select(s => s.SpellIndex).ToHashSet(StringComparer.Ordinal);
            var schoolsReason = filter.Schools.Count > 0 ? filter.SchoolsReason() : null;
            return spells
                .Where(s => levels.Contains(s.Level) && !known.Contains(s.Index))
                .Where(s => list == ChoiceFilter.AnyList || s.ClassIndexes.Contains(list, StringComparer.Ordinal) || expanding?.Expands(s) == true)
                .Where(s => !filter.RitualOnly || (definition.Spellcasting?.CastsAsRitual(s.Index, s.Ritual) ?? s.Ritual))
                .Where(filter.AllowsTags)
                .Select(s => filter.AllowsSchool(s.School, newLevel) ? SpellOption(s) : SpellOption(s) with { Eligible = false, Reason = schoolsReason })
                .OrderBy(o => o.Eligible ? 0 : 1)
                .ToList();
        }

        private List<ChoiceItem> Known(LevelChoiceRule rule)
        {
            if (rule.Kind is LevelChoiceKind.SpellsKnown or LevelChoiceKind.CantripsKnown)
            {
                var cantrips = rule.Kind == LevelChoiceKind.CantripsKnown;
                return character.Spells
                    .Where(s => s.ClassIndex == definition.Index && !s.AlwaysPrepared)
                    .Select(s => _spells.GetValueOrDefault(s.SpellIndex))
                    .OfType<SpellDefinition>()
                    .Where(s => cantrips ? s.Level == 0 : s.Level > 0)
                    .OrderBy(s => s.Level)
                    .ThenBy(s => s.Name, StringComparer.Ordinal)
                    .Select(s => new ChoiceItem(s.Index, s.Name))
                    .ToList();
            }

            return _active.Where(p => p.ClassIndex == definition.Index && p.Key == rule.Key).Select(p => p.Item).ToList();
        }

        private static PlannedOption Simple(string index, string name, IReadOnlyList<string> description) =>
            new(index, name, description, null, true, null, null, null, []);

        private static PlannedOption SpellOption(SpellDefinition spell) =>
            new(spell.Index, spell.Name, spell.Description.Take(1).ToList(), null, true, null, spell.Level, null, [], spell.Category.ToString())
            {
                TextSource = spell.Source,
                LocalizedJson = spell.LocalizedJson,
            };

        private static PlannedOption SkillOption(SkillDefinition skill, string? name = null, IReadOnlyList<string>? description = null) =>
            Simple(skill.Index, name ?? skill.Name, description ?? skill.Description) with { TextSource = Dnd5eCatalogSources.Srd, LocalizedJson = skill.LocalizedJson };

        private static PlannedOption ItemOption(string index, ItemTemplate item, IReadOnlyList<string> description) =>
            Simple(index, item.Name, description) with { ItemId = item.Id.ToString(), TextSource = item.Source, LocalizedJson = item.LocalizedJson };

        private List<EffectPreviewDto> Preview(OptionDefinition option) =>
            option.Modifiers.Select(m => PreviewOf(m, sheet)).ToList();
    }
}
