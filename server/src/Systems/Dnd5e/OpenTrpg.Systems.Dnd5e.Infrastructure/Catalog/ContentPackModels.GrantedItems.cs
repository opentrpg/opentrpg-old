using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackNaturalWeaponJson
{
    public string? Name { get; set; }

    public Dictionary<string, PackShortNameTextsJson?>? Localized { get; set; }

    public string? Damage { get; set; }

    public Dictionary<string, string?>? DamageByLevel { get; set; }

    public string? Scale { get; set; }

    public string? DamageType { get; set; }

    public bool? Finesse { get; set; }

    public int? Reach { get; set; }

    public PackUsesJson? Uses { get; set; }

    public JsonElement? Condition { get; set; }
}

internal sealed class PackGrantedSpellJson
{
    public string? Index { get; set; }

    public int? MinLevel { get; set; }

    public PackUsesJson? Uses { get; set; }

    public bool? AtWill { get; set; }
}
