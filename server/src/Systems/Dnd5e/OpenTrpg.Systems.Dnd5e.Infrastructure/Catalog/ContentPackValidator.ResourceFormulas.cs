using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? ResourceExpression(string path, string? value) =>
        value is null ? null : FormulaText(path, value, ResourceFormulas.Vocabulary)?.Text;

    private string? Scale(string path, string? value)
    {
        if (value is null)
        {
            return null;
        }

        if (ScaleVariables.IsValid(value.Trim()))
        {
            return value.Trim();
        }

        AddError(path, Strings.PackScaleUnknown);
        return null;
    }

    private string? Regain(string path, string? value, bool diceOnly)
    {
        var text = value?.Trim();
        switch (text)
        {
            case null:
                return null;
            case ResourceRegain.All or ResourceRegain.Half:
                return text;
        }

        if (diceOnly && Formula.Parse(text, ResourceFormulas.DiceOnly).Formula is null && Formula.Parse(text, ResourceFormulas.Vocabulary).Formula is not null)
        {
            AddError(path, Strings.PackRegainItemDiceOnly);
            return null;
        }

        return FormulaText(path, text, diceOnly ? ResourceFormulas.DiceOnly : ResourceFormulas.Vocabulary)?.Text;
    }

    private bool ResourceMaxFormula(string path, string formula, int min)
    {
        if (FormulaText(path, formula, ResourceFormulas.Vocabulary) is not { } parsed)
        {
            return false;
        }

        if (ResourceFormulas.HasDice(parsed))
        {
            AddError(path, Strings.PackFormulaNoDice);
            return false;
        }

        if (!OptionResource.IsValidMax(formula, min))
        {
            AddError(path, string.Format(Strings.PackFormulaInvalidMustBe, ResourceMaxHelp));
            return false;
        }

        return true;
    }

    private object? Spend(string path, PackSpendJson? spend)
    {
        if (spend is null)
        {
            return null;
        }

        string? max = null;
        if (spend.Max is null)
        {
            AddError($"{path}.max", Strings.PackRequiredField);
        }
        else if (FormulaText($"{path}.max", spend.Max, ResourceFormulas.Vocabulary) is { } formula)
        {
            if (ResourceFormulas.HasDice(formula))
            {
                AddError($"{path}.max", Strings.PackFormulaNoDice);
            }
            else
            {
                max = formula.Text;
            }
        }

        var onMiss = ResourceOnMiss.Spend;
        if (spend.OnMiss is not null && !EnumNames.TryParse(spend.OnMiss.Trim(), out onMiss))
        {
            AddError($"{path}.onMiss", string.Format(Strings.PackOnMissUnknown, string.Join(", ", Enum.GetNames<ResourceOnMiss>())));
            return null;
        }

        return max is null ? null : new { max, onMiss = onMiss.ToString() };
    }
}
