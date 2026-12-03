using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static class SrdSpellcasting
{
    public static string Preparation(string classIndex) => classIndex switch
    {
        "cleric" or "druid" or "paladin" or "wizard" => "prepared",
        "bard" or "ranger" or "sorcerer" or "warlock" => "known",
        _ => throw new InvalidOperationException($"Class '{classIndex}': no SRD spell preparation."),
    };

    public static JsonObject? Spellbook(string classIndex) =>
        classIndex == "wizard" ? new JsonObject { ["startingSpells"] = 6 } : null;
}
