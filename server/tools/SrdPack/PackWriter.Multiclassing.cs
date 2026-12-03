using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal sealed partial class PackWriter
{
    private static JsonObject Multiclassing(ClassMulticlassing m)
    {
        var prerequisites = new JsonObject();
        foreach (var (ability, score) in m.Prerequisites)
        {
            prerequisites[ability] = score;
        }

        if (m.AnyOf.Count > 0)
        {
            prerequisites["anyOf"] = new JsonArray(m.AnyOf.Select(group => (JsonNode)Scores(group)).ToArray());
        }

        var proficiencies = new JsonObject();
        Put(proficiencies, "armor", Strings(m.Armor));
        Put(proficiencies, "weapons", Strings(m.Weapons));
        Put(proficiencies, "tools", Strings(m.Tools));
        if (m.Skills > 0)
        {
            proficiencies["skills"] = m.Skills;
            proficiencies["skillsFrom"] = m.SkillsFromAnySkill ? "any" : "class";
        }

        var json = new JsonObject { ["prerequisites"] = prerequisites };
        Put(json, "proficiencies", proficiencies);
        return json;
    }

    private static JsonObject Scores(IReadOnlyDictionary<string, int> group)
    {
        var json = new JsonObject();
        foreach (var (ability, score) in group)
        {
            json[ability] = score;
        }

        return json;
    }
}
