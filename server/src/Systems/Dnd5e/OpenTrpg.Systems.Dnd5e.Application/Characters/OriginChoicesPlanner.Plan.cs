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
        IReadOnlyList<SpellDefinition> spells,
        IReadOnlyList<OptionDefinition> feats,
        GroupContext groups,
        CharacterSheet? sheet,
        string? size = null)
    {
        var origin = source == BreakdownSources.Background ? Strings.CharOriginSourceBackground : source == BreakdownSources.Subrace ? Strings.CharOriginSourceSubrace : Strings.CharOriginSourceRace;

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

        foreach (var choice in PlanGroups(groups, prefix, source, choices, origin))
        {
            yield return choice;
        }

        if (choices.Cantrip is { } cantrip)
        {
            var allowed = cantrip.From.Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
            var options = spells
                .Where(s => s.Level == 0)
                .Where(s => allowed.Count > 0 ? allowed.Contains(s.Index) : cantrip.SpellList == ChoiceFilter.AnyList || s.ClassIndexes.Contains(cantrip.SpellList, StringComparer.Ordinal))
                .OrderBy(s => s.Name, StringComparer.Ordinal)
                .Select(s => new PlannedOption(s.Index, s.Name, s.Description.Count > 0 ? s.Description.Take(1).ToList() : [Strings.CharOriginCantripDescription], null, true, null, 0, null, [], s.Category.ToString())
                {
                    TextSource = s.Source,
                    LocalizedJson = s.LocalizedJson,
                })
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
                cantrip.SpellList == ChoiceFilter.AnyList ? Strings.CharOriginAlwaysPrepared : string.Format(Strings.CharOriginAlwaysPreparedFromList, groups.ClassName(cantrip.SpellList)),
                options);
        }

        if (choices.Feats is { } featChoice)
        {
            var setId = featChoice.SetId ?? OptionSets.Feats;
            var options = FeatOptions(character, prefix + OriginChoiceKeys.Feat, feats.Where(f => f.SetId == setId && !f.Starter).ToList(), sheet, size, groups.PrerequisiteName);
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
                .Select(o => new PlannedOption(o.Index, o.Name, o.Description, null, true, null, null, null, [])
                {
                    DamageType = o.DamageType,
                    TextSource = choices.TextSource,
                    LocalizedJson = o.Localized?.ToJsonString(),
                })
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
                options)
            {
                NameLocalized = trait.Localized,
                TextSource = choices.TextSource,
            };
        }
    }
}
