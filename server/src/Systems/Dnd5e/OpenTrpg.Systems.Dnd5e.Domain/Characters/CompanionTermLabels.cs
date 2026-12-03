using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class CompanionTermLabels
{
    internal static void AddTerms(BreakdownBuilder builder, Formula formula, FormulaValue value, string classIndex, string? chosen = null)
    {
        ArgumentNullException.ThrowIfNull(builder);
        ArgumentNullException.ThrowIfNull(formula);
        ArgumentNullException.ThrowIfNull(value);
        for (var i = 0; i < formula.Terms.Count; i++)
        {
            var (source, label) = Label(formula.Terms[i], classIndex, chosen);
            builder.Add(source, label, int.TryParse(value.Terms[i].Value, out var number) ? number : 0);
        }
    }

    public static (string Source, string Label) Label(FormulaTerm term, string classIndex, string? chosen = null)
    {
        ArgumentNullException.ThrowIfNull(term);
        var sign = term.Negative ? "-" : string.Empty;
        return term.Node switch
        {
            FormulaNumber => (BreakdownSources.Feature, Strings.SheetCompanionFeatureBonusLabel),
            FormulaName { Scope: FormulaScope.Owner } name => Owner(name.Name, classIndex, chosen) is var (source, label) ? (source, sign + label) : default,
            FormulaName { Scope: FormulaScope.Self } name => (BreakdownSources.Base, sign + Self(name.Name, chosen)),
            _ => (BreakdownSources.Feature, term.Negative ? $"-{term.Source}" : term.Source),
        };
    }

    private static (string Source, string Label) Owner(string name, string classIndex, string? chosen) => name switch
    {
        FormulaVocabulary.Proficiency => (BreakdownSources.Proficiency, Strings.SheetCompanionCharacterProficiencyLabel),
        "level" => (BreakdownSources.Class, Strings.SheetCompanionCharacterLevel),
        FormulaVocabulary.ClassLevel => (BreakdownSources.Class, string.Format(Strings.SheetCompanionClassLevel, BreakdownLabels.Class(classIndex))),
        FormulaVocabulary.HalfClassLevel or FormulaVocabulary.HalfClassLevelUp =>
            (BreakdownSources.Class, string.Format(Strings.SheetCompanionHalfClassLevel, BreakdownLabels.Class(classIndex))),
        "spellAttack" => (BreakdownSources.Feature, Strings.SheetCompanionCharacterSpellAttack),
        "spellDc" => (BreakdownSources.Feature, Strings.SheetCompanionCharacterSpellDc),
        "ac" => (BreakdownSources.Feature, Strings.SheetCompanionCharacterArmorClass),
        "hpMax" => (BreakdownSources.Feature, Strings.SheetCompanionCharacterHitPoints),
        _ => (BreakdownSources.Ability, string.Format(Strings.SheetCompanionCharacterAbility, AbilityOf(name, chosen))),
    };

    private static string Self(string name, string? chosen) => name switch
    {
        "hp" => Strings.SheetCompanionBeastHitPointsLabel,
        "ac" => Strings.SheetCompanionBeastArmorClassLabel,
        FormulaVocabulary.Proficiency => Strings.SheetCompanionCreatureProficiency,
        _ when name.StartsWith(FormulaVocabulary.Speed + ":", StringComparison.Ordinal) => Strings.SheetCompanionCreatureSpeed,
        _ when name.StartsWith(FormulaVocabulary.Modifier + ":", StringComparison.Ordinal) || name.StartsWith(FormulaVocabulary.Score + ":", StringComparison.Ordinal) =>
            string.Format(Strings.SheetCompanionCreatureAbility, AbilityOf(name, chosen)),
        _ => name,
    };

    private static string AbilityOf(string name, string? chosen)
    {
        var key = name[(name.IndexOf(':', StringComparison.Ordinal) + 1)..];
        key = key.StartsWith(FormulaVocabulary.ChoiceMarker, StringComparison.Ordinal) ? chosen ?? key : key;
        return Abilities.IsValid(key) ? BreakdownLabels.Ability(key) : key;
    }
}
