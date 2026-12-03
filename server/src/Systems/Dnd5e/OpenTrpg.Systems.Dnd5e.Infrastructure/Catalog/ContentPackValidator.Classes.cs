using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public const string DefaultSubclassFlavor = "Subclass";

    public const int MaxClassSpecificEntries = 30;

    public const int MaxLevels = 20;

    public static readonly IReadOnlyList<int> StandardAsiLevels = [4, 8, 12, 16, 19];

    private static readonly IReadOnlyList<int> HitDice = [4, 6, 8, 10, 12];

    private readonly List<(string Path, string Index)> _classSpellListReferences = [];

    public static int StandardProficiencyBonus(int level) => 2 + ((Math.Clamp(level, 1, 20) - 1) / 4);

    public static int[] PactSlots(int classLevel) => SpellSlotTables.PactSlots(classLevel);

    private void RequiresOf(List<string?>? requires)
    {
        var result = new List<string>();
        ForEachText("requires", requires, (path, value) =>
        {
            if (value == _id)
            {
                AddError(path, Strings.PackRequiresSelf);
            }
            else if (_context.Packs is not { } packs || !packs.TryGetValue(value, out var system))
            {
                AddError(path, string.Format(Strings.PackRequiredNotImported, value));
            }
            else if (system != Dnd5eCatalogSources.SystemId)
            {
                AddError(path, string.Format(Strings.PackRequiredOtherSystem, value));
            }
            else if (!result.Contains(value))
            {
                result.Add(value);
            }
        });
        Requires = result;
    }
}
