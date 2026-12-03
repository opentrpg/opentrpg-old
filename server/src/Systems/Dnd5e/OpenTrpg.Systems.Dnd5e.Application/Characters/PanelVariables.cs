using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class PanelVariables(CharacterSheet sheet, string classIndex, int classLevel, Func<string, int>? resource = null, Func<string, int>? counter = null) : IFormulaVariables
{
    public int ClassLevel => classLevel;

    public FormulaValue? Evaluate(string? text) =>
        text is null ? null : Formula.Parse(text, FormulaVocabulary.Character).Formula?.Evaluate(this);

    public int Value(FormulaScope scope, string name)
    {
        if (scope != FormulaScope.Unscoped)
        {
            throw new ArgumentOutOfRangeException(nameof(scope), scope, "Panels only use unscoped names.");
        }

        var spellcasting = sheet.Spellcasting.FirstOrDefault(s => s.ClassIndex == classIndex);
        return name switch
        {
            FormulaVocabulary.Proficiency => sheet.ProficiencyBonus,
            ScaleVariables.CharacterLevel => sheet.TotalLevel,
            _ when name.StartsWith(ScaleVariables.ClassLevelPrefix, StringComparison.Ordinal) =>
                sheet.HitDice.FirstOrDefault(h => h.ClassIndex == name[ScaleVariables.ClassLevelPrefix.Length..])?.Total ?? 0,
            _ when name.StartsWith(ScaleVariables.ResourcePrefix, StringComparison.Ordinal) => resource?.Invoke(name[ScaleVariables.ResourcePrefix.Length..]) ?? 0,
            _ when name.StartsWith(ScaleVariables.CounterPrefix, StringComparison.Ordinal) => counter?.Invoke(name[ScaleVariables.CounterPrefix.Length..]) ?? 0,
            FormulaVocabulary.ClassLevel => classLevel,
            "spellAttack" => spellcasting?.AttackBonus ?? 0,
            "spellDc" => spellcasting?.SaveDc ?? 0,
            "ac" => sheet.ArmorClass,
            "hpMax" => sheet.HitPointsMax,
            _ when name.StartsWith("mod:", StringComparison.Ordinal) && Abilities.IsValid(name[4..]) => sheet.Modifier(name[4..]),
            _ when name.StartsWith("score:", StringComparison.Ordinal) && Abilities.IsValid(name[6..]) => sheet.Abilities[name[6..]].Score,
            _ => throw new ArgumentOutOfRangeException(nameof(name), name, "Panels do not provide this name."),
        };
    }
}
