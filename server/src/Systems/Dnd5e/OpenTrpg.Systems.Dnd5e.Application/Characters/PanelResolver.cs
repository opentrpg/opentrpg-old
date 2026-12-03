using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class PanelResolver
{
    public static IReadOnlyList<PanelDto> Resolve(Dnd5eCharacter character, CharacterSheet sheet, SheetCatalog catalog, IReadOnlyList<CharacterResourceDto> resources)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(catalog);
        ArgumentNullException.ThrowIfNull(resources);
        var result = new List<PanelDto>();
        foreach (var entry in character.Classes.OrderBy(c => c.Order))
        {
            var context = Context(sheet, entry.Level);
            var subclass = catalog.Subclass(entry.SubclassIndex);
            var rows = (catalog.Class(entry.ClassIndex)?.Panel ?? []).Concat(subclass?.Panel ?? [])
                .Where(r => r.AppliesAt(entry.Level))
                .Select(r => Row(r, character, context, resources, entry.ClassIndex))
                .ToList();
            if (rows.Count > 0)
            {
                result.Add(new PanelDto(entry.ClassIndex, entry.SubclassIndex, entry.Level, rows));
            }
        }

        return result;
    }

    public static PanelExprContext Context(CharacterSheet sheet, int classLevel)
    {
        ArgumentNullException.ThrowIfNull(sheet);
        return new PanelExprContext(sheet.ProficiencyBonus, classLevel, sheet.TotalLevel, sheet.Modifier);
    }

    public static string Localized(string? text, IReadOnlyDictionary<string, string>? localized) =>
        localized?.GetValueOrDefault(CultureInfo.CurrentUICulture.TwoLetterISOLanguageName) ?? text ?? string.Empty;

    private static PanelRowDto Row(PanelRow row, Dnd5eCharacter character, PanelExprContext context, IReadOnlyList<CharacterResourceDto> resources, string classIndex)
    {
        CharacterResourceDto? Resource(string? key) => key is null ? null : resources.FirstOrDefault(r => r.IsAuto && r.Key == key);
        var resource = Resource(row.Resource);
        var costResource = Resource(row.Cost?.Resource);
        var states = row.Effects?.Where(e => e.Kind == PanelEffectKinds.State && e.Key is not null).Select(e => e.Key!).ToList() ?? [];
        return new PanelRowDto(row.Id, row.Kind, row.Feature, row.ActionKind, row.Icon)
        {
            Label = row.Label is null ? null : Localized(row.Label, row.LocalizedLabel),
            Text = row.Text is null ? null : Localized(row.Text, row.LocalizedText),
            Resource = row.Resource,
            Uses = resource is null ? null : new UsesDto(resource.Max, resource.Used),
            Spend = row.Spend,
            Targets = row.Targets,
            Die = row.ByLevel is { } dice ? new PanelValue(dice, null).At(context.ClassLevel) : resource?.Dice,
            Bonus = row.Bonus is null ? null : PanelExpr.Evaluate(row.Bonus, context)?.Text,
            Crit = row.Crit,
            Cost = row.Cost is { } cost ? new PanelCostDto(cost.Resource, cost.Amount) : null,
            Effects = row.Effects?.Select(e => Effect(e, context)).ToList(),
            Values = row.Values?.ToDictionary(v => v.Key, v => Value(v.Value, context), StringComparer.Ordinal),
            Source = row.Source,
            Filter = row.Filter,
            Items = row.Kind == PanelKinds.List ? Items(row, character, classIndex) : null,
            Available = row.Cost is not { } needed || (costResource is not null && costResource.Max - costResource.Used >= needed.Amount),
            Active = states.Any(character.HasState),
        };
    }

    private static string Value(PanelValue value, PanelExprContext context)
    {
        var text = value.At(context.ClassLevel) ?? string.Empty;
        return value.Expr is not null || !int.TryParse(text, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out _)
            ? PanelExpr.Evaluate(text, context)?.Text ?? text
            : text;
    }

    private static PanelEffectDto Effect(PanelEffect effect, PanelExprContext context)
    {
        var expr = effect.Expr is null ? null : PanelExpr.Evaluate(effect.Expr, context);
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
            Budget = effect.Budget is null ? null : PanelExpr.Evaluate(effect.Budget, context)?.Max,
            MaxSlotLevel = effect.MaxSlotLevel,
            Label = effect.Label,
            Crit = effect.Crit,
            CompareOp = effect.Compare?.Op,
            CompareValue = effect.Compare is { } compare ? PanelExpr.Evaluate(compare.Value, context)?.Max : null,
            Key = effect.Key,
            Rounds = effect.Rounds,
            Spell = effect.Spell,
            BaseDice = effect.BaseDice,
            DicePerLevel = effect.DicePerLevel,
            Cap = effect.Cap,
            BonusVs = effect.BonusVs,
        };
    }

    private static IReadOnlyList<string> Items(PanelRow row, Dnd5eCharacter character, string classIndex) => row.Source switch
    {
        "classFeatures" => character.ActivePicks().Where(p => row.Filter is null || p.SetId == row.Filter).Select(p => p.Item.Index).Distinct(StringComparer.Ordinal).ToList(),
        "spellbook" => character.Spells.Where(s => s.ClassIndex == classIndex).Select(s => s.SpellIndex).Distinct(StringComparer.Ordinal).ToList(),
        _ => [],
    };
}
