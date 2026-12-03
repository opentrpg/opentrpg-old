using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackPanelRowJson
{
    public string? Id { get; set; }

    public string? Kind { get; set; }

    public string? Feature { get; set; }

    public int? MinLevel { get; set; }

    public int? MaxLevel { get; set; }

    public string? ActionKind { get; set; }

    public string? Icon { get; set; }

    public string? Resource { get; set; }

    public JsonElement? Spend { get; set; }

    public List<string?>? Targets { get; set; }

    public Dictionary<string, string?>? ByLevel { get; set; }

    public string? Scale { get; set; }

    public string? Bonus { get; set; }

    public bool? Crit { get; set; }

    public string? Label { get; set; }

    public PackPanelCostJson? Cost { get; set; }

    public List<PackPanelEffectJson?>? Effects { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, JsonElement>? Values { get; set; }

    public string? Source { get; set; }

    public string? Filter { get; set; }

    public Dictionary<string, string?>? Labels { get; set; }

    public Dictionary<string, PackPanelRowTextsJson?>? Localized { get; set; }

    public string? Key { get; set; }

    public int? Rounds { get; set; }

    public List<string?>? Clears { get; set; }

    public string? EndsOn { get; set; }

    public List<PackPanelStateModifierJson?>? Modifiers { get; set; }

    public string? Spell { get; set; }

    public string? Dice { get; set; }
}

internal sealed class PackPanelCostJson
{
    public string? Resource { get; set; }

    public int? Amount { get; set; }
}

internal sealed class PackPanelEffectJson
{
    public string? Kind { get; set; }

    public string? Resource { get; set; }

    public int? Amount { get; set; }

    public string? Expr { get; set; }

    public string? Target { get; set; }

    public bool? ResetDeathSaves { get; set; }

    public string? From { get; set; }

    public string? To { get; set; }

    public Dictionary<string, int?>? Table { get; set; }

    public string? Budget { get; set; }

    public int? MaxSlotLevel { get; set; }

    public string? Label { get; set; }

    public Dictionary<string, PackPanelEffectTextsJson?>? Localized { get; set; }

    public bool? Crit { get; set; }

    public PackPanelCompareJson? Compare { get; set; }

    public string? Key { get; set; }

    public int? Rounds { get; set; }

    public List<string?>? Clears { get; set; }

    public string? EndsOn { get; set; }

    public string? Spell { get; set; }

    public string? Dice { get; set; }

    public string? BaseDice { get; set; }

    public string? DicePerLevel { get; set; }

    public int? Cap { get; set; }

    public string? BonusVs { get; set; }

    public List<PackPanelStateModifierJson?>? Modifiers { get; set; }

    public string? Add { get; set; }
}

internal sealed class PackPanelStateModifierJson
{
    public string? Kind { get; set; }

    public JsonElement? Value { get; set; }

    public JsonElement? Condition { get; set; }
}

internal sealed class PackPanelCompareJson
{
    public string? Op { get; set; }

    public string? Value { get; set; }
}
