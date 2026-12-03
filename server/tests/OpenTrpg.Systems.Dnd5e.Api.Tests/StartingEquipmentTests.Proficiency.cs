using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class StartingEquipmentTests
{
    [Fact]
    public async Task Options_marked_if_proficient_carry_the_proficiencies_that_allow_them()
    {
        var equipment = (await GetAsync<ClassDetailDto>($"{Base}/classes/cleric")).StartingEquipment!;

        var weapon = equipment.Choices[0].Options;
        var armor = equipment.Choices[1].Options;

        Assert.Empty(weapon[0].Proficiencies);
        Assert.Equal(["warhammer", "warhammers", "martial-weapons"], weapon[1].Proficiencies);
        Assert.Empty(armor[0].Proficiencies);
        Assert.Empty(armor[1].Proficiencies);
        Assert.Equal(["chain-mail", "chain-mails", "chains-mail", "heavy-armor", "all-armor"], armor[2].Proficiencies);
    }
}
