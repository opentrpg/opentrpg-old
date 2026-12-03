using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static partial class PanelResolver
{
    public static IReadOnlyList<PanelDto> Resolve(Dnd5eCharacter character, CharacterSheet sheet, SheetCatalog catalog, IReadOnlyList<CharacterResourceDto> resources, PanelListData lists)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(catalog);
        ArgumentNullException.ThrowIfNull(resources);
        ArgumentNullException.ThrowIfNull(lists);
        var result = new List<PanelDto>();
        foreach (var entry in character.Classes.OrderBy(c => c.Order))
        {
            var context = Context(sheet, entry.ClassIndex, entry.Level, character);
            var subclass = catalog.Subclass(entry.SubclassIndex);
            var rows = PanelTexts.Merged(catalog.Class(entry.ClassIndex), subclass, catalog.Texts)
                .Where(r => r.AppliesAt(entry.Level))
                .OrderBy(r => PanelKinds.Group(r.Kind))
                .Select(r => Row(r, character, context, resources, new PanelListContext(entry.ClassIndex, catalog, lists) { SubclassIndex = entry.SubclassIndex }))
                .Select(r => r.Kind == PanelKinds.HitPointCast ? WithCastLevels(r, catalog.Class(entry.ClassIndex)?.Spellcasting, entry.Level, resources) : r)
                .Where(Resolved)
                .ToList();
            if (rows.Count > 0)
            {
                result.Add(new PanelDto(entry.ClassIndex, entry.SubclassIndex, entry.Level, rows));
            }
        }

        return result;
    }

    public static PanelVariables Context(CharacterSheet sheet, string classIndex, int classLevel, Dnd5eCharacter? character = null)
    {
        ArgumentNullException.ThrowIfNull(sheet);
        return new PanelVariables(sheet, classIndex, classLevel, character is null ? null : SheetVariables.RemainingOf(character), character is null ? null : character.CounterValue);
    }

    private static PanelRowDto Row(PanelRow row, Dnd5eCharacter character, PanelVariables context, IReadOnlyList<CharacterResourceDto> resources, PanelListContext list)
    {
        CharacterResourceDto? Resource(string? key) => key is null ? null : resources.FirstOrDefault(r => r.IsAuto && r.Key == key);
        var resource = Resource(row.Resource);
        var costResource = Resource(row.Cost?.Resource);
        var values = row.Values?.ToDictionary(v => v.Key, v => Value(v.Value, context), StringComparer.Ordinal);
        var states = row.Effects?.Where(e => e.Kind == PanelEffectKinds.State && e.Key is not null).Select(e => e.Key!).ToList() ?? [];
        return new PanelRowDto(row.Id, row.Kind, row.Feature, row.ActionKind, row.Icon)
        {
            Label = row.Label,
            Text = row.Text,
            Resource = row.Resource,
            Uses = resource is null ? null : new UsesDto(resource.Max, resource.Used),
            Spend = row.Spend is { } spend && int.TryParse(spend, NumberStyles.None, CultureInfo.InvariantCulture, out var fixedAmount) ? fixedAmount : row.Spend,
            Targets = row.Targets,
            Die = row.ByLevel is { } dice ? new PanelValue(dice, null) { Scale = row.Scale }.At(context) : resource?.RollOnRest?.Dice ?? resource?.Dice,
            Bonus = row.Bonus is null ? null : context.Evaluate(row.Bonus)?.Text,
            Crit = row.Crit,
            Cost = row.Cost is { } cost ? new PanelCostDto(cost.Resource, cost.Amount) : null,
            Effects = row.Effects?.Select(e => Effect(e, context)).ToList(),
            Values = values,
            ValueLabels = row.Labels,
            CostUses = costResource is null ? null : new UsesDto(costResource.Max, costResource.Used),
            Source = row.Source,
            Filter = row.Filter,
            Items = row.Kind == PanelKinds.List ? PanelLists.Items(row, character, list, values) : null,
            Available = row.Cost is not { } needed || (costResource is not null && costResource.Max - costResource.Used >= needed.Amount),
            Active = IsActive(row, character, states),
            TargetName = row.Kind == PanelKinds.Target && IsActive(row, character, states) ? character.StateOf(states[0])?.Target : null,
            Rolls = row.Kind == PanelKinds.StoredRolls ? resource?.Rolls ?? [] : null,
            RollsPending = row.Kind == PanelKinds.StoredRolls ? resource?.RollsPending ?? false : null,
        };
    }

    public static IReadOnlyList<StateAttackModifier> StateModifiers(Dnd5eCharacter character, CharacterSheet sheet, SheetCatalog catalog)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(catalog);
        var result = new List<StateAttackModifier>();
        foreach (var entry in character.Classes)
        {
            var context = Context(sheet, entry.ClassIndex, entry.Level, character);
            var rows = PanelTexts.Merged(catalog.Class(entry.ClassIndex), catalog.Subclass(entry.SubclassIndex), catalog.Texts)
                .Where(r => r.AppliesAt(entry.Level));
            foreach (var row in rows)
            {
                foreach (var effect in (row.Effects ?? []).Where(e => e.Kind == PanelEffectKinds.State && e.Modifiers is not null && character.HasState(e.Key!)))
                {
                    var label = row.Label ?? row.Id;
                    result.AddRange(effect.Modifiers!.Select(m => new StateAttackModifier(m.Kind, IntValue(m.Value, context), m.Condition, label)));
                }
            }
        }

        return result;
    }

    private static int IntValue(PanelValue value, PanelVariables context) =>
        int.TryParse(Value(value, context), NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out var number) ? number : 0;

    private static string Value(PanelValue value, PanelVariables context)
    {
        var text = value.At(context) ?? string.Empty;
        return value.Expr is null ? text : context.Evaluate(text)?.Text ?? text;
    }

    private static PanelEffectDto Effect(PanelEffect effect, PanelVariables context)
    {
        var expr = effect.Expr is null ? null : context.Evaluate(effect.Expr);
        return new PanelEffectDto(effect.Kind)
        {
            Resource = effect.Resource,
            Amount = effect.Amount,
            Expr = expr?.Text,
            Min = expr?.Min,
            Max = expr?.Max,
            Target = effect.Target,
            From = effect.From,
            To = effect.To,
            Table = effect.Table,
            Budget = effect.Budget is null ? null : context.Evaluate(effect.Budget)?.Max,
            MaxSlotLevel = effect.MaxSlotLevel,
            Label = effect.Label,
            Crit = effect.Crit,
            CompareOp = effect.Compare?.Op,
            CompareValue = effect.Compare is { } compare ? context.Evaluate(compare.Value)?.Max : null,
            Key = effect.Key,
            Rounds = effect.Rounds,
            EndsOn = effect.EndsOn,
            Spell = effect.Spell,
            Dice = effect.Dice,
            BaseDice = effect.BaseDice,
            DicePerLevel = effect.DicePerLevel,
            Cap = effect.Cap,
            BonusVs = effect.BonusVs,
            Modifiers = effect.Modifiers?.Select(m => new PanelStateModifierDto(m.Kind, IntValue(m.Value, context), ConditionText.Describe(m.Condition))).ToList(),
        };
    }
}
