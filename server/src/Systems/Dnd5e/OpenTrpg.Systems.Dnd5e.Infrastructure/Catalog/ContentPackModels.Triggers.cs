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
}
