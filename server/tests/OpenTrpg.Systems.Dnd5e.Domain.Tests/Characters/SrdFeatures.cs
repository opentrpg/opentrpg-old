using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

internal static class SrdFeatures
{
    private static readonly Lazy<IReadOnlyList<FeatureDefinition>> Features = new(Load);

    public static ChoiceEffects Effects(Dnd5eCharacter character) => ChoiceEffects.None with
    {
        Resources = [.. ChoiceEffects.FeatureResources(character, Features.Value)],
        Modifiers = [.. ChoiceEffects.FeatureModifiers(character, Features.Value)],
    };

    public static IReadOnlyList<ResourceTemplate> Resources(Dnd5eCharacter character)
    {
        var classes = TestCatalog.Classes
            .Concat(character.Classes.Where(c => TestCatalog.Classes.All(k => k.Index != c.ClassIndex)).Select(c => new ClassInfo { Index = c.ClassIndex, HitDie = 8 }))
            .ToList();
        var sheet = SheetCalculator.Calculate(new SheetInput(character, classes, null, null, TestCatalog.Skills, null, Effects(character)));
        return sheet.ChoiceResources
            .GroupBy(t => t.Key, StringComparer.Ordinal)
            .Select(g => g.MaxBy(t => t.Max)!)
            .ToList();
    }

    private static IReadOnlyList<FeatureDefinition> Load()
    {
        var pack = JsonNode.Parse(File.ReadAllText(PackPath()))!;
        var result = new List<FeatureDefinition>();
        foreach (var classNode in pack["classes"]!.AsArray())
        {
            var classIndex = classNode!["index"]!.GetValue<string>();
            Collect(result, classNode["levels"], classIndex, null);
            foreach (var subclass in classNode["subclasses"]?.AsArray() ?? [])
            {
                Collect(result, subclass!["levels"], classIndex, subclass["index"]!.GetValue<string>());
            }
        }

        return result;
    }

    private static void Collect(List<FeatureDefinition> result, JsonNode? levels, string classIndex, string? subclassIndex)
    {
        foreach (var level in levels?.AsArray() ?? [])
        {
            foreach (var feature in level!["features"]?.AsArray() ?? [])
            {
                if (feature!["resource"] is not null || feature["modifiers"] is not null)
                {
                    result.Add(new FeatureDefinition
                    {
                        Index = feature["index"]!.GetValue<string>(),
                        Name = feature["name"]!.GetValue<string>(),
                        ClassIndex = classIndex,
                        SubclassIndex = subclassIndex,
                        Level = level["level"]!.GetValue<int>(),
                        ResourceJson = feature["resource"]?.ToJsonString(),
                        ModifiersJson = feature["modifiers"]?.ToJsonString(),
                    });
                }
            }
        }
    }

    private static string PackPath()
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var path = Path.Combine(dir.FullName, "src", "Systems", "Dnd5e", "seed", "srd-5.1.pack.json");
            if (File.Exists(path))
            {
                return path;
            }
        }

        throw new FileNotFoundException("srd-5.1.pack.json");
    }
}
