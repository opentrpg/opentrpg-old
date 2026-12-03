using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class LevelChoiceJson
{
    public static IReadOnlyList<ChoiceModifier> ParseModifiers(string? json) =>
        Parse<IReadOnlyList<ChoiceModifier>>(json, root =>
        {
            if (root.ValueKind != JsonValueKind.Array)
            {
                return [];
            }

            var result = new List<ChoiceModifier>();
            foreach (var entry in root.EnumerateArray().Where(e => e.ValueKind == JsonValueKind.Object))
            {
                if (Text(Property(entry, "kind")) is not { } kindName
                    || !Enum.TryParse<ItemModifierKind>(kindName, ignoreCase: true, out var kind)
                    || !Enum.IsDefined(kind))
                {
                    continue;
                }

                var formula = Text(Property(entry, "formula"));
                var value = Int(Property(entry, "value"));
                var table = Property(entry, "valueByLevel") is { ValueKind: JsonValueKind.Object } valueTable
                    ? ScaledTable(valueTable, Int, Text(Property(entry, "valueScale")))
                    : null;
                if (value is null && formula is null && table is null && kind is not (ItemModifierKind.HitDiceRecovery or ItemModifierKind.MartialArts or ItemModifierKind.DamageResistance))
                {
                    continue;
                }

                Condition? condition = null;
                if (Property(entry, "condition") is { ValueKind: not JsonValueKind.Null } stored
                    && (condition = ConditionParser.TryParse(stored)) is null)
                {
                    continue;
                }

                result.Add(new ChoiceModifier(kind, Text(Property(entry, "target"))?.ToLowerInvariant(), value ?? 0, condition)
                {
                    Formula = formula,
                    ValueTable = table,
                    Abilities = Property(entry, "abilities") is { ValueKind: JsonValueKind.Array } abilities
                        ? Strings(abilities).Select(a => a.ToLowerInvariant()).Where(Abilities.IsValid).Distinct(StringComparer.Ordinal).ToList()
                        : [],
                    AllowShield = Property(entry, "allowShield") is not { ValueKind: JsonValueKind.False },
                    MartialArts = kind == ItemModifierKind.MartialArts ? ParseMartialArts(entry) : null,
                    Tags = Property(entry, "tags") is { ValueKind: JsonValueKind.Array } tags ? Strings(tags) : [],
                });
            }

            return result;
        }) ?? [];

    private static MartialArtsRule? ParseMartialArts(JsonElement entry)
    {
        var dice = Property(entry, "dieByLevel") is { ValueKind: JsonValueKind.Object } table
            ? ScaledTable(table, e => RollOnRest.ParseDie(Text(e)), Text(Property(entry, "scale")))?.Entries
            : null;
        return dice is { Count: > 0 }
            ? new MartialArtsRule(
                dice,
                Property(entry, "weapons") is { ValueKind: JsonValueKind.Array } weapons ? Strings(weapons).ToList() : [],
                Property(entry, "simpleMelee") is { ValueKind: JsonValueKind.True })
            {
                Scale = Text(Property(entry, "scale")),
            }
            : null;
    }

    public static AbilityIncrease? ParseAbilityIncrease(string? json) =>
        Parse<AbilityIncrease>(json, root =>
        {
            if (root.ValueKind != JsonValueKind.Object || Int(Property(root, "amount")) is not { } amount || amount < 1)
            {
                return null;
            }

            var from = Property(root, "from") is { ValueKind: JsonValueKind.Array } list
                ? Strings(list).Select(a => a.ToLowerInvariant()).Where(Abilities.IsValid).Distinct(StringComparer.Ordinal).ToList()
                : [];
            return new AbilityIncrease(amount, from);
        });
}
