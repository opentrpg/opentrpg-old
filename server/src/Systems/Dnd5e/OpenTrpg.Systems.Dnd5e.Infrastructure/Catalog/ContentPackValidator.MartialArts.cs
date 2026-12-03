using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int MaxMartialArtsWeapons = 20;

    private void MartialArts(string path, PackChoiceModifierJson modifier, Dictionary<string, object?> entry)
    {
        if (modifier.DieByLevel is not { Count: > 0 } table)
        {
            AddError($"{path}.dieByLevel", Strings.PackRequiredField);
        }
        else
        {
            entry["dieByLevel"] = LevelTable($"{path}.dieByLevel", table, (entryPath, value) =>
            {
                if (RollOnRest.ParseDie(value) is { } die)
                {
                    return $"d{die}";
                }

                AddError(entryPath, string.Format(Strings.PackDieInvalid, string.Join(", ", RollOnRest.AllowedDice.Select(d => $"d{d}"))));
                return null;
            });
        }

        entry["weapons"] = TextList($"{path}.weapons", modifier.Weapons, MaxMartialArtsWeapons, IndexMaxLength);
        entry["simpleMelee"] = modifier.SimpleMelee ?? false;
    }
}
