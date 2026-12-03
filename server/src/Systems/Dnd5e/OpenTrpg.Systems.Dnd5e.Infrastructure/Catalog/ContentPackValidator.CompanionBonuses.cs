using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private CompanionBonuses? CompanionBonusValues(string path, PackCompanionBonusesJson bonusJson)
    {
        var valid = true;
        string? Bonus(string name, JsonElement? element)
        {
            if (element is not { } value || value.ValueKind == JsonValueKind.Null)
            {
                return null;
            }

            var text = value.ValueKind switch
            {
                JsonValueKind.String => value.GetString(),
                JsonValueKind.Number => value.GetRawText(),
                _ => null,
            };
            if (text is null || !CompanionBonuses.IsValid(text))
            {
                AddError($"{path}.bonuses.{name}", string.Format(Strings.PackBonusRange, CompanionBonuses.ProficiencyBonus));
                valid = false;
                return null;
            }

            return text;
        }

        var bonuses = new CompanionBonuses(
            Bonus("armorClass", bonusJson.ArmorClass),
            Bonus("savingThrows", bonusJson.SavingThrows),
            Bonus("attack", bonusJson.Attack),
            Bonus("damage", bonusJson.Damage));

        return valid ? bonuses : null;
    }
}
