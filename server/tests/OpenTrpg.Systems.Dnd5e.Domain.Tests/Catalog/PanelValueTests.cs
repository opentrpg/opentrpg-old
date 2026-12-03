using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestVariables;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog;

public class PanelValueTests
{
    [Fact]
    public void A_value_by_level_takes_the_highest_entry_not_above_the_level()
    {
        var value = new PanelValue(new Dictionary<int, string> { [1] = "2", [9] = "3", [16] = "4" }, null);

        Assert.Equal(("2", "3", "4"), (value.At(Level(8)), value.At(Level(9)), value.At(Level(20))));
    }
}
