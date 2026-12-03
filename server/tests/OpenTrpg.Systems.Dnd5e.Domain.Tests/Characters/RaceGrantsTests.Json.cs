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
        var grants = LevelChoiceJson.ParseGrants("""{"spells":[{"index":"veil-of-dusk","minLevel":3,"usesPerLongRest":1}],"spellcastingAbility":"cha"}""");

        Assert.Equal("cha", grants.SpellcastingAbility);
        var spell = Assert.Single(grants.Spells);
        Assert.Equal(3, spell.MinLevel);
        Assert.Equal(1, spell.UsesPerLongRest);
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
}
