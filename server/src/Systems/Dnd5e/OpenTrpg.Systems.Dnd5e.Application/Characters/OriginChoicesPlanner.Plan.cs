using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class OriginChoicesPlanner
{
    private static IEnumerable<PlannedOriginChoice> Plan(
        Dnd5eCharacter character,
        string prefix,
        string source,
        RaceChoices choices,
        IReadOnlyList<SkillDefinition> skills,
        IReadOnlyList<SpellDefinition> spells,
        IReadOnlyList<OptionDefinition> feats,
        IReadOnlyList<ItemTemplate> tools,
        CharacterSheet? sheet,
        string? size = null)
    {
        var origin = source == BreakdownSources.Background ? "trasfondo" : source == BreakdownSources.Subrace ? "subraza" : "raza";

        PlannedOption Proficiency(string key, ProficiencyType type, string index, string name, IReadOnlyList<string> description, ItemTemplate? item = null)
        {
            var own = character.OriginChoice(key)?.Selection.Selected.Any(s => s.Index == index) ?? false;
            var taken = !own && character.FindProficiency(type, index) is not null;
            return new PlannedOption(index, name, description, null, !taken, taken ? Strings.CharPlanProficiencyAlreadyHave : null, null, null, [])
            {
                ItemId = item?.Id.ToString(),
            };
        }

        PlannedOriginChoice Picks(string key, string name, string kind, PickChoice pick, IReadOnlyList<PlannedOption> options, bool freeText, int required, string note) =>
            new(key, name, kind, source, pick.Choose, required, null, freeText, note, options);

        if (choices.AbilityBonuses is { } bonuses)
        {
            yield return new PlannedOriginChoice(
                prefix + OriginChoiceKeys.AbilityBonuses,
                string.Format(Strings.CharOriginAbilityBonusName, origin),
                OriginChoiceKeys.AbilityBonusKind,
                source,
                bonuses.Choose,
                bonuses.Choose,
                bonuses.Amount,
                false,
                string.Format(Strings.CharOriginAbilityBonusNote, bonuses.Amount, bonuses.Choose),
                bonuses.From.Select(o => new PlannedOption(o.Index, BreakdownLabels.Ability(o.Index), OriginOptionDescriptions.Ability(o.Index), null, true, null, null, null, [])).ToList());
        }

        if (choices.Skills is { } skillChoice)
        {
            var key = prefix + OriginChoiceKeys.Skills;
            var allowed = skillChoice.From.Count == 0
                ? skills.Select(s => (s.Index, s.Name, Description: OriginOptionDescriptions.Skill(s, s.Name))).ToList()
                : skillChoice.From
                    .Select(o => (Option: o, Skill: skills.FirstOrDefault(s => s.Index == o.Index)))
                    .Select(p => (p.Option.Index, Name: p.Skill?.Name ?? p.Option.Name, Description: OriginOptionDescriptions.Skill(p.Skill, p.Skill?.Name ?? p.Option.Name)))
                    .ToList();
            var options = allowed.Select(s => Proficiency(key, ProficiencyType.Skill, s.Index, s.Name, s.Description)).ToList();
            yield return Picks(key, string.Format(Strings.CharOriginSkillsName, origin), OriginChoiceKeys.SkillKind, skillChoice, options, false, Math.Min(skillChoice.Choose, options.Count(o => o.Eligible)), string.Empty);
        }

        if (choices.Tools is { } toolChoice)
        {
            var key = prefix + OriginChoiceKeys.Tools;
            var options = toolChoice.From
                .Select(o => (Option: o, Item: tools.FirstOrDefault(t => string.Equals(t.Index, o.Index, StringComparison.Ordinal))))
                .Select(p => Proficiency(key, ProficiencyType.Tool, p.Option.Index, p.Item?.Name ?? p.Option.Name, OriginOptionDescriptions.Tool(p.Item), p.Item))
                .ToList();
            var required = options.Count == 0 ? toolChoice.Choose : Math.Min(toolChoice.Choose, options.Count(o => o.Eligible));
            yield return Picks(key, string.Format(Strings.CharOriginToolsName, origin), OriginChoiceKeys.ToolKind, toolChoice, options, options.Count == 0, required, OriginOptionDescriptions.ToolChoiceNote(toolChoice.Choose));
        }

        if (choices.Languages is { } languageChoice)
        {
            var key = prefix + OriginChoiceKeys.Languages;
            var names = languageChoice.From.Count == 0 ? SrdLanguages.All : languageChoice.From.Select(o => o.Index).ToList();
            var options = names.Select(n => Proficiency(key, ProficiencyType.Language, n, n, OriginOptionDescriptions.Language(n))).ToList();
            yield return Picks(
                key,
                string.Format(Strings.CharOriginLanguagesName, origin),
                OriginChoiceKeys.LanguageKind,
                languageChoice,
                options,
                languageChoice.From.Count == 0,
                0,
                Strings.CharOriginLanguagesOptional);
        }

        if (choices.Cantrip is { } cantrip)
        {
            var allowed = cantrip.From.Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
            var options = spells
                .Where(s => s.Level == 0)
                .Where(s => allowed.Count > 0 ? allowed.Contains(s.Index) : cantrip.SpellList == ChoiceFilter.AnyList || s.ClassIndexes.Contains(cantrip.SpellList, StringComparer.Ordinal))
                .OrderBy(s => s.Name, StringComparer.Ordinal)
                .Select(s => new PlannedOption(s.Index, s.Name, s.Description.Count > 0 ? s.Description.Take(1).ToList() : ["Truco."], null, true, null, 0, null, [], s.Category.ToString()))
                .ToList();
            yield return new PlannedOriginChoice(
                prefix + OriginChoiceKeys.Cantrip,
                string.Format(Strings.CharOriginCantripName, origin),
                OriginChoiceKeys.CantripKind,
                source,
                cantrip.Choose,
                Math.Min(cantrip.Choose, options.Count),
                null,
                false,
                cantrip.SpellList == ChoiceFilter.AnyList ? Strings.CharOriginAlwaysPrepared : string.Format(Strings.CharOriginAlwaysPreparedFromList, BreakdownLabels.Class(cantrip.SpellList)),
                options);
        }

        if (choices.Feats is { } featChoice)
        {
            var setId = featChoice.SetId ?? OptionSets.Feats;
            var options = FeatOptions(character, prefix + OriginChoiceKeys.Feat, feats.Where(f => f.SetId == setId && !f.Starter).ToList(), sheet, size);
            yield return new PlannedOriginChoice(
                prefix + OriginChoiceKeys.Feat,
                string.Format(Strings.CharOriginFeatName, origin),
                OriginChoiceKeys.FeatKind,
                source,
                featChoice.Choose,
                Math.Min(featChoice.Choose, options.Count(o => o.Eligible)),
                null,
                false,
                string.Empty,
                options);
        }

        foreach (var trait in choices.TraitOptions)
        {
            var options = trait.Options
                .Select(o => new PlannedOption(o.Index, o.Name, o.Description, null, true, null, null, null, []) { DamageType = o.DamageType })
                .ToList();
            yield return new PlannedOriginChoice(
                prefix + OriginChoiceKeys.TraitPrefix + trait.Key,
                trait.Name,
                OriginChoiceKeys.TraitOptionKind,
                source,
                trait.Choose,
                Math.Min(trait.Choose, options.Count),
                null,
                false,
                string.Empty,
                options);
        }
    }
}
