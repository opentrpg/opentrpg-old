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
    private sealed partial class PlanContext(
        Dnd5eCharacter character,
        CharacterSheet sheet,
        ClassDefinition definition,
        int newLevel,
        IReadOnlySet<string> pendingPicks,
        IReadOnlyList<OptionDefinition> options,
        IReadOnlyList<SpellDefinition> spells,
        IReadOnlyList<SkillDefinition> skills,
        IReadOnlyList<SubclassDefinition> subclasses,
        ClassLevel? classLevel,
        IReadOnlyDictionary<string, string> races)
    {
        private readonly IReadOnlyList<ActivePick> _active = character.ActivePicks();
        private readonly Dictionary<string, OptionDefinition> _options = options.ToDictionary(o => o.Index, StringComparer.Ordinal);
        private readonly Dictionary<string, SpellDefinition> _spells = spells.ToDictionary(s => s.Index, StringComparer.Ordinal);
        private readonly List<PlannedChoice> _planned = [];
        private PrerequisiteFacts? _facts;

        public IReadOnlyDictionary<string, string> Names { get; init; } = new Dictionary<string, string>(StringComparer.Ordinal);

        public string? Size { get; init; }

        public IReadOnlyDictionary<string, string> ResourceNames { get; init; } = new Dictionary<string, string>(StringComparer.Ordinal);

        public Func<string, bool> IsPactClass { get; init; } = _ => false;

        public IReadOnlyList<ItemTemplate> Weapons { get; init; } = [];

        public IReadOnlyList<ItemTemplate> Tools { get; init; } = [];

        public IReadOnlyList<ReferenceEntry> Languages { get; init; } = [];

        public IReadOnlyDictionary<string, IReadOnlyList<string>>? PendingChoices { get; init; }

        public IReadOnlyList<SubclassLevel> SubclassLevels { get; init; } = [];

        public string? CurrentSubclass { get; init; }

        public int? CharacterLevel { get; init; }

        public string? Rest { get; init; }

        public IReadOnlyDictionary<string, IReadOnlySet<string>> Own { get; init; } = new Dictionary<string, IReadOnlySet<string>>(StringComparer.Ordinal);

        private bool IsOwn(LevelChoiceRule rule, string index) => Own.TryGetValue(rule.Key, out var own) && own.Contains(index);

        public PlannedChoice Plan(LevelChoiceRule rule)
        {
            var planned = PlanRule(rule);
            _planned.Add(planned);
            return planned;
        }

        private PlannedChoice PlanRule(LevelChoiceRule rule)
        {
            var filter = rule.Filter;
            var freeText = false;
            List<PlannedOption> list;
            switch (rule.Kind)
            {
                case LevelChoiceKind.Subclass:
                    list = subclasses.Select(SubclassOption).ToList();
                    break;
                case LevelChoiceKind.AsiOrFeat:
                    list = SetOptions(rule, OptionSets.Feats, null, rule.AlsoFrom, rule.SubclassIndex);
                    break;
                case LevelChoiceKind.OptionSet:
                    list = rule.SetId is null ? [] : SetOptions(rule, rule.SetId, rule.From, rule.AlsoFrom, rule.SubclassIndex);
                    break;
                case LevelChoiceKind.Custom when rule.SetId is not null:
                    list = SetOptions(rule, rule.SetId, rule.From, [], rule.SubclassIndex);
                    break;
                case LevelChoiceKind.Custom when filter.Source is ChoiceFilter.SpellbookSource or ChoiceFilter.KnownSource:
                    list = character.Spells
                        .Where(s => s.ClassIndex == definition.Index)
                        .Select(s => _spells.GetValueOrDefault(s.SpellIndex))
                        .OfType<SpellDefinition>()
                        .Where(s => filter.SpellLevels.Count == 0 || filter.SpellLevels.Contains(s.Level))
                        .OrderBy(s => s.Level)
                        .ThenBy(s => s.Name, StringComparer.Ordinal)
                        .Select(SpellOption)
                        .ToList();
                    break;
                case LevelChoiceKind.Expertise:
                    list = ExpertiseOptions(rule);
                    break;
                case LevelChoiceKind.SavingThrow:
                    list = Abilities.All
                        .Where(a => rule.From is null || rule.From.Contains(a, StringComparer.Ordinal))
                        .Select(a =>
                        {
                            var has = !IsOwn(rule, a)
                                && (character.FindProficiency(ProficiencyType.SavingThrow, a) is not null
                                    || (sheet.SavingThrows.TryGetValue(a, out var save) && save.Proficient && !save.Overridden));
                            return new PlannedOption(a, BreakdownLabels.Ability(a), [], null, !has, has ? Strings.CharPlanProficiencyAlreadyHave : null, null, null, []);
                        })
                        .ToList();
                    break;
                case LevelChoiceKind.Weapon:
                    list = WeaponOptions(rule, filter);
                    break;
                case LevelChoiceKind.Resistance:
                    list = (rule.From is { Count: > 0 } types ? types.Select(t => t.ToLowerInvariant()) : DamageTypes.All)
                        .Select(t =>
                        {
                            var has = !IsOwn(rule, t) && sheet.Resistances.Any(r => r.DamageType == t);
                            return new PlannedOption(t, DamageTypes.Spanish(t), [], null, !has, has ? Strings.CharPlanResistanceAlreadyHave : null, null, null, []);
                        })
                        .ToList();
                    break;
                case LevelChoiceKind.Skill:
                    list = skills
                        .Where(s => character.FindProficiency(ProficiencyType.Skill, s.Index) is null || IsOwn(rule, s.Index))
                        .Where(s => rule.From is null || rule.From.Contains(s.Index, StringComparer.Ordinal))
                        .Select(s => Simple(s.Index, s.Name, s.Description))
                        .ToList();
                    break;
                case LevelChoiceKind.CantripsKnown or LevelChoiceKind.SpellsKnown or LevelChoiceKind.SpellbookSpells:
                    list = SpellCandidates(rule, filter);
                    break;
                case LevelChoiceKind.Tool:
                    var toolsFrom = rule.From ?? [];
                    list = toolsFrom.Select(ToolOption).ToList();
                    freeText = toolsFrom.Count == 0;
                    break;
                case LevelChoiceKind.Language when rule.From is not { Count: > 0 }:
                    list = LanguageOptions(rule);
                    break;
                default:
                    var from = rule.From ?? [];
                    list = from.Select(f => Simple(f, f, [])).ToList();
                    freeText = from.Count == 0;
                    break;
            }

            var eligible = list.Count(o => o.Eligible);
            var required = rule.Choose <= 0 || rule.LinkedTo is { IsSame: true } ? 0
                : freeText || rule.Kind == LevelChoiceKind.AsiOrFeat ? rule.Choose
                : Math.Min(rule.Choose, eligible);
            var replace = rule.Replace is { } r && (Rest is { } rest ? r.AllowsOnRest(rest) : r.AllowsAtLevelUp(rule.Level, rule.Choose > 0)) ? r : null;
            var known = replace is null ? [] : Known(rule).Where(k => !rule.Fixed.Contains(k.Index, StringComparer.Ordinal)).ToList();
            var fixedItems = rule.Fixed.Select(f => new ChoiceItem(f, FixedName(rule.Kind, f))).ToList();
            var held = Rest is null ? _active.Where(p => p.ClassIndex == definition.Index && p.Key == rule.Key).Select(p => p.Item.Index).ToHashSet(StringComparer.Ordinal) : null;
            return new PlannedChoice(rule, required, freeText, WithoutFixed(list, rule.Fixed), known)
            {
                Replace = replace,
                Fixed = fixedItems,
                FixedPending = held is null ? [] : fixedItems.Where(f => !held.Contains(f.Index)).ToList(),
                Note = rule.Kind == LevelChoiceKind.Tool ? ToolNote(rule) : GeneratedChoiceNotes.Resolve(rule),
                LinkedTo = rule.LinkedTo is { } link ? new LinkedChoiceDto(link.Choice, link.Rule) : null,
            };
        }
    }
}
