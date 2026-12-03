using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public sealed partial class RaceGrantsTests
{
    [Fact]
    public void Grants_json_reads_the_spellcasting_ability_and_uses_per_long_rest()
    {
        var grants = LevelChoiceJson.ParseGrants("""{"spells":[{"index":"veil-of-dusk","minLevel":3,"uses":{"max":1,"recharge":"Dawn"}}],"spellcastingAbility":"cha"}""");

        Assert.Equal("cha", grants.SpellcastingAbility);
        var spell = Assert.Single(grants.Spells);
        Assert.Equal(3, spell.MinLevel);
        Assert.Equal(new GrantUses(1, RechargeKind.Dawn), spell.Uses);
    }

    [Fact]
    public void Race_info_merges_the_grants_of_the_packs_that_extend_it()
    {
        var race = new RaceDefinition { Index = "mountain-folk", Name = "Mountain Folk", Speed = 25, GrantsJson = """{"weapons":["battleaxes"]}""" };
        var extension = new RaceExtensionDefinition
        {
            Id = RaceExtensionDefinition.IdFor("tales", "mountain-folk"),
            RaceIndex = "mountain-folk",
            GrantsJson = """{"weapons":["battleaxes","warpicks"],"skills":["history"]}""",
            Source = "tales",
        };

        var info = RaceInfo.From(race, [extension]);

        Assert.Equal(["battleaxes", "warpicks"], info.Grants.Weapons);
        Assert.Equal(["history"], info.Grants.Skills);
    }

    [Fact]
    public void Natural_weapons_with_uses_become_automatic_resources()
    {
        var grants = LevelChoiceJson.ParseGrants(
            """{"naturalWeapons":[{"name":"Aguijón","damage":"1d6","damageType":"piercing","uses":{"max":2,"recharge":"Custom","rechargeText":"Al mudar la piel"}},{"name":"Cola","damage":"1d4","damageType":"bludgeoning"}]}""");
        var subrace = new SubraceInfo([]) { Name = "Scaled Folk", Grants = grants };

        var resource = Assert.Single(Sheet(Fighter(1), MountainFolk, subrace).ChoiceResources, r => r.SourceKind == ResourceSourceKinds.NaturalWeapon);

        Assert.Equal(("naturalWeapon.aguijón", "Aguijón", 2, RechargeKind.Custom), (resource.Key, resource.Name, resource.Max, resource.Recharge));
        Assert.Equal(("Aguijón", "Al mudar la piel", "Scaled Folk"), (resource.SourceIndex, resource.RechargeText, resource.Source));
    }
}
