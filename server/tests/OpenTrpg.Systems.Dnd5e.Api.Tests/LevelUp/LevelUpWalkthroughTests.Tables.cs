using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.LevelUp;

public partial class LevelUpWalkthroughTests
{
    private static int[] AsiLevels(string classIndex) => classIndex switch
    {
        "fighter" => [4, 6, 8, 12, 14, 16, 19],
        "rogue" => [4, 8, 10, 12, 16, 19],
        _ => [4, 8, 12, 16, 19],
    };

    private static int SubclassLevel(string classIndex) => classIndex switch
    {
        "cleric" or "sorcerer" or "warlock" => 1,
        "druid" or "wizard" => 2,
        _ => 3,
    };

    private static IReadOnlyList<(string Key, string Kind, int Choose)> Expected(string classIndex, int level) => (classIndex, level) switch
    {
        ("bard", 3) or ("bard", 10) => [("expertise", "Expertise", 2)],
        ("rogue", 6) => [("expertise", "Expertise", 2)],
        ("paladin", 2) or ("ranger", 2) => [("fighting-style", "OptionSet", 1)],
        ("warlock", 2) => [("eldritch-invocations", "OptionSet", 2)],
        ("warlock", 3) => [("pact-boon", "OptionSet", 1)],
        ("warlock", 5) or ("warlock", 7) or ("warlock", 9) or ("warlock", 12) or ("warlock", 15) or ("warlock", 18) =>
            [("eldritch-invocations", "OptionSet", 1)],
        ("sorcerer", 3) => [("metamagic", "OptionSet", 2)],
        ("sorcerer", 10) or ("sorcerer", 17) => [("metamagic", "OptionSet", 1)],
        ("ranger", 6) => [("favored-enemy", "OptionSet", 1), ("natural-explorer", "OptionSet", 1)],
        ("ranger", 10) => [("natural-explorer", "OptionSet", 1)],
        ("ranger", 14) => [("favored-enemy", "OptionSet", 1)],
        ("wizard", 18) => [("spell-mastery", "Custom", 2)],
        ("wizard", 20) => [("signature-spells", "Custom", 2)],
        _ => [],
    };

    private static int? MysticArcanumLevel(string classIndex, int level) =>
        classIndex == "warlock" ? level switch { 11 => 6, 13 => 7, 15 => 8, 17 => 9, _ => null } : null;
}
