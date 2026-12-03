using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackTriggerJson
{
    public JsonElement? When { get; set; }

    public List<PackTriggerEffectJson?>? Effects { get; set; }
}

internal sealed class PackTriggerEffectJson
{
    public string? Kind { get; set; }

    public string? Dice { get; set; }

    public string? Table { get; set; }

    public string? Expr { get; set; }

    public PackPanelCompareJson? Compare { get; set; }

    public string? Resource { get; set; }

    public int? Amount { get; set; }
}
