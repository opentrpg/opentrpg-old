using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class SheetCatalog
{
    public string ChoiceName(CharacterChoice choice)
    {
        ArgumentNullException.ThrowIfNull(choice);
        var selection = choice.Selection;
        if (selection.Kind == CharacterChoice.GrantedKind)
        {
            return CharacterChoice.GrantedName;
        }

        if (selection.Name.Length == 0)
        {
            return Strings.CharReplacementName;
        }

        var shown = choice.IsOrigin ? OriginChoiceName(choice.Key, selection.Name) : RuleName(choice.ClassIndex, choice.Key, choice.Level, selection.Name);
        return shown ?? selection.Name;
    }

    public string ChoiceItemName(CharacterChoice choice, ChoiceItem item)
    {
        ArgumentNullException.ThrowIfNull(choice);
        ArgumentNullException.ThrowIfNull(item);
        if (Option(item.Index) is { } option)
        {
            return Texts.Name(option.Source, option.LocalizedJson, option.Name);
        }

        return choice.Selection.Kind switch
        {
            nameof(LevelChoiceKind.Resistance) => DamageTypes.Label(item.Index),
            nameof(LevelChoiceKind.SavingThrow) or OriginChoiceKeys.SavingThrowKind => BreakdownLabels.Ability(item.Index),
            nameof(LevelChoiceKind.Skill) or nameof(LevelChoiceKind.Expertise) or OriginChoiceKeys.SkillKind
                when _skillTexts.GetValueOrDefault(item.Index) is { } skill => Texts.Name(Dnd5eCatalogSources.Srd, skill.LocalizedJson, skill.Name),
            _ when Spell(item.Index) is { } spell => Texts.Name(spell.Source, spell.LocalizedJson, spell.Name),
            _ => item.Name,
        };
    }

    private string? RuleName(string? classIndex, string key, int level, string stored)
    {
        var slash = key.IndexOf('/', StringComparison.Ordinal);
        if (slash > 0 && Option(key[..slash]) is { } option)
        {
            var sub = key[(slash + 1)..];
            return option.Choices.Concat(option.LevelChoices).FirstOrDefault(r => r.Key == sub && r.Name == stored) is { } own
                ? Texts.For(option.Source, own.Localized).Text("name", own.Name)
                : null;
        }

        var rule = _rules
            .Where(r => (classIndex is null || r.ClassIndex == classIndex) && r.Key == key && r.Name == stored)
            .OrderBy(r => r.Level == level ? 0 : 1)
            .FirstOrDefault();
        return rule is null ? null : Texts.Name(rule.Source, rule.LocalizedJson, rule.Name);
    }

    private string? OriginChoiceName(string key, string stored)
    {
        if (key == OriginChoiceKeys.StarterFeat)
        {
            return Strings.CharOriginStarterFeatName;
        }

        if (key.StartsWith(OriginChoicesPlanner.ClassPrefix, StringComparison.Ordinal))
        {
            return RuleName(null, key[OriginChoicesPlanner.ClassPrefix.Length..], 1, stored);
        }

        var (prefix, origin, choices) = key.StartsWith(OriginChoiceKeys.SubracePrefix, StringComparison.Ordinal) ? (OriginChoiceKeys.SubracePrefix, Strings.CharOriginSourceSubrace, _subraces.Values.Select(s => s.Choices))
            : key.StartsWith(OriginChoiceKeys.RacePrefix, StringComparison.Ordinal) ? (OriginChoiceKeys.RacePrefix, Strings.CharOriginSourceRace, _races.Values.Select(r => r.Choices))
            : key.StartsWith(OriginChoiceKeys.BackgroundPrefix, StringComparison.Ordinal) ? (OriginChoiceKeys.BackgroundPrefix, Strings.CharOriginSourceBackground, _backgrounds.Values.Select(b => b.Choices))
            : (string.Empty, string.Empty, []);
        var rest = key[prefix.Length..];
        if (prefix.Length == 0 || rest.EndsWith(OriginChoiceKeys.InsteadSuffix, StringComparison.Ordinal))
        {
            return null;
        }

        var segment = rest.Split('.')[0];
        return segment switch
        {
            OriginChoiceKeys.AbilityBonuses => string.Format(Strings.CharOriginAbilityBonusName, origin),
            OriginChoiceKeys.Cantrip => string.Format(Strings.CharOriginCantripName, origin),
            OriginChoiceKeys.Feat => string.Format(Strings.CharOriginFeatName, origin),
            OriginChoiceKeys.Skills => string.Format(Strings.CharOriginSkillsName, origin),
            OriginChoiceKeys.Tools => string.Format(Strings.CharOriginToolsName, origin),
            OriginChoiceKeys.Languages => string.Format(Strings.CharOriginLanguagesName, origin),
            _ when rest.StartsWith(OriginChoiceKeys.TraitPrefix, StringComparison.Ordinal) => choices
                .SelectMany(c => c.TraitOptions.Select(t => (Choices: c, Trait: t)))
                .FirstOrDefault(x => x.Trait.Key == rest[OriginChoiceKeys.TraitPrefix.Length..]) is { Trait: { } trait } found
                    ? Texts.For(found.Choices.TextSource, trait.Localized).Text("name", trait.Name)
                    : null,
            _ => null,
        };
    }
}
