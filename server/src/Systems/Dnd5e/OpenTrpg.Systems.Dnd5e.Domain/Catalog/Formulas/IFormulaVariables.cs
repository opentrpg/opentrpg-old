namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public interface IFormulaVariables
{
    int Value(FormulaScope scope, string name);
}
