using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

internal static class TestVariables
{
    public static SheetVariables Level(int level, int proficiencyBonus = 2, Func<string, int>? modifier = null) => new()
    {
        CharacterLevel = level,
        OwnerLevel = level,
        ProficiencyBonus = proficiencyBonus,
        Modifier = modifier ?? (_ => 0),
    };
}
