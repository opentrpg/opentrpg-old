using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ItemModesEndpointsTests
{
    [Fact]
    public async Task Invalid_modes_are_reported_at_their_paths()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = ConditionPack("modos-rotos", "cabeza");
        pack.Remove("feats");
        var both = ModeItem("modos-rotos");
        both["weapon"] = new JsonObject { ["category"] = "simple", ["range"] = "melee", ["damage"] = "1d4", ["damageType"] = "bludgeoning" };
        var lonely = ModeItem("modos-rotos-b");
        lonely["modes"]!.AsArray().RemoveAt(1);
        lonely["defaultMode"] = "garra";
        var custom = ModeItem("modos-rotos-c");
        custom["switchCost"] = "Custom";
        custom["modes"]![1]!["key"] = "cabeza";
        custom["modes"]![0]!["weapon"]!["requires"] = new JsonObject { ["luck"] = 12 };
        custom["modes"]![0]!["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "CriticalRange", ["value"] = 19 });
        var stray = new JsonObject { ["index"] = "modos-rotos-d", ["name"] = "Suelto", ["switchCost"] = "Swift", ["defaultMode"] = "cabeza" };
        var wrong = ModeItem("modos-rotos-e");
        wrong["switchCost"] = "Swift";
        wrong["switchText"] = "Texto";
        wrong.Remove("defaultMode");
        foreach (var (item, index) in new[] { (both, 0), (lonely, 1), (custom, 2), (stray, 3), (wrong, 4) })
        {
            item["index"] = $"modos-rotos-{index}";
        }

        pack["items"] = new JsonArray(both, lonely, custom, stray, wrong);

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);

        foreach (var path in new[]
                 {
                     "items[0].modes", "items[1].modes", "items[1].defaultMode", "items[2].modes[1].key", "items[2].switchText",
                     "items[2].modes[0].weapon.requires.luck", "items[2].modes[0].modifiers[0].kind", "items[3].modes",
                     "items[4].switchCost", "items[4].switchText", "items[4].defaultMode",
                 })
        {
            Assert.True(errors.Any(e => e.StartsWith($"{path}:", StringComparison.Ordinal)), $"{path}\n{all}");
        }
    }

    [Fact]
    public async Task The_alternate_profile_is_gone()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = ConditionPack("modos-viejos", "cabeza");
        pack.Remove("feats");
        pack["items"] = new JsonArray(new JsonObject
        {
            ["index"] = "modos-viejos-maza",
            ["name"] = "Maza vieja",
            ["weapon"] = new JsonObject
            {
                ["category"] = "simple", ["range"] = "melee", ["damage"] = "1d6", ["damageType"] = "bludgeoning",
                ["alternate"] = new JsonObject { ["damage"] = "1d4" },
            },
        });

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.Contains("alternate", StringComparison.Ordinal));
    }
}
