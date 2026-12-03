using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class LevelChoiceJson
{
    public static OptionResource? ParseResource(string? json) =>
        Parse<OptionResource>(json, root =>
        {
            if (root.ValueKind != JsonValueKind.Object || Text(Property(root, "key")) is not { } key || Text(Property(root, "name")) is not { } name)
            {
                return null;
            }

            var max = "1";
            var min = 1;
            var combined = false;
            ScaledTable<int>? byLevel = null;
            switch (Property(root, "max"))
            {
                case { ValueKind: JsonValueKind.Number } number when number.TryGetInt32(out var value):
                    max = value.ToString(CultureInfo.InvariantCulture);
                    break;
                case { ValueKind: JsonValueKind.String } text:
                    max = text.GetString() ?? "1";
                    break;
                case { ValueKind: JsonValueKind.Object } maxObject:
                    if (Property(maxObject, "byLevel") is { ValueKind: JsonValueKind.Object } table)
                    {
                        byLevel = ScaledTable(table, Int, Text(Property(maxObject, "scale")));
                    }

                    combined = byLevel is not null && Text(Property(maxObject, "formula")) is not null;
                    max = Text(Property(maxObject, "formula")) ?? "1";
                    min = Int(Property(maxObject, "min")) ?? (combined ? 0 : 1);
                    break;
            }

            var recharge = Recharge(Property(root, "recharge")) ?? RechargeKind.LongRest;
            RollOnRest? roll = null;
            if (Property(root, "rollOnRest") is { ValueKind: JsonValueKind.Object } rollJson
                && RollOnRest.ParseDie(Text(Property(rollJson, "dice"))) is { } die
                && Int(Property(rollJson, "count")) is { } count and >= 1 and <= RollOnRest.MaxCount
                && RollOnRest.ParseRest(Text(Property(rollJson, "rest"))) is { } rest)
            {
                roll = new RollOnRest(die, count, rest);
            }

            var scale = Text(Property(root, "scale"));
            var diceByLevel = Property(root, "diceByLevel") is { ValueKind: JsonValueKind.Object } diceTable
                ? ScaledTable(diceTable, Text, scale)
                : null;
            var rechargeByLevel = Property(root, "rechargeByLevel") is { ValueKind: JsonValueKind.Object } rechargeTable
                ? ScaledTable(rechargeTable, Recharge, scale)
                : null;
            var spend = Property(root, "spend") is { ValueKind: JsonValueKind.Object } spendJson ? spendJson : (JsonElement?)null;
            return new OptionResource(key, name, max, recharge)
            {
                RechargeByLevel = rechargeByLevel,
                Regain = Text(Property(root, "regain")),
                SpendMax = spend is { } cap ? Text(Property(cap, "max")) : null,
                OnMiss = spend is { } miss ? Named<ResourceOnMiss>(Property(miss, "onMiss")) ?? ResourceOnMiss.Spend : ResourceOnMiss.Spend,
                RechargeText = Text(Property(root, "rechargeText")),
                PlayerRestore = Property(root, "playerRestore") is { ValueKind: JsonValueKind.True },
                Localized = Localized(root),
                Timing = Named<ResourceTiming>(Property(root, "timing")) ?? ResourceTiming.Any,
                Allows = Property(root, "allows") is { ValueKind: JsonValueKind.Array } allows
                    ? allows.EnumerateArray().Select(e => Named<ResourceAllowance>(e)).OfType<ResourceAllowance>().Distinct().ToList()
                    : [],
                RollOnRest = roll,
                MaxByLevel = byLevel,
                Min = min,
                Dice = Text(Property(root, "dice")),
                DiceByLevel = diceByLevel,
                AddsFormulaToTable = combined,
                RechargeRoll = Property(root, "rechargeRoll") is { ValueKind: JsonValueKind.Object } rechargeJson
                    && RollOnRest.ParseDie(Text(Property(rechargeJson, "dice"))) is { } rechargeDie
                    && Int(Property(rechargeJson, "min")) is { } rechargeMin and >= 1
                    && rechargeMin <= rechargeDie
                        ? new RechargeRoll(rechargeDie, rechargeMin)
                        : null,
            };
        });

    internal static ScaledTable<T>? ScaledTable<T>(JsonElement table, Func<JsonElement?, T?> value, string? scale)
        where T : struct =>
        ScaledEntries(table, scale, e => value(e) is { } parsed ? parsed : (object?)null) is { } entries
            ? new ScaledTable<T>(entries.ToDictionary(e => e.Key, e => (T)e.Value), scale)
            : null;

    internal static ScaledTable<string>? ScaledTable(JsonElement table, Func<JsonElement?, string?> value, string? scale) =>
        ScaledEntries(table, scale, e => value(e)) is { } entries
            ? new ScaledTable<string>(entries.ToDictionary(e => e.Key, e => (string)e.Value), scale)
            : null;

    private static Dictionary<int, object>? ScaledEntries(JsonElement table, string? scale, Func<JsonElement?, object?> value)
    {
        var (min, max) = ScaleVariables.KeyRange(scale);
        var result = new Dictionary<int, object>();
        foreach (var entry in table.EnumerateObject())
        {
            if (int.TryParse(entry.Name, NumberStyles.None, CultureInfo.InvariantCulture, out var key) && key >= min && key <= max && value(entry.Value) is { } parsed)
            {
                result[key] = parsed;
            }
        }

        return result.Count > 0 ? result : null;
    }

    public static OptionResource? ParseResource(string? json, string? source) => ParseResource(json) is { } resource ? resource with { TextSource = source } : null;

    public static IReadOnlyList<OptionResource> ParseResources(string? json, string? source) => [.. ParseResources(json).Select(r => r with { TextSource = source })];

    public static IReadOnlyList<OptionResource> ParseResources(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            using var document = JsonDocument.Parse(json);
            return document.RootElement.ValueKind != JsonValueKind.Array
                ? []
                : document.RootElement.EnumerateArray().Select(e => ParseResource(e.GetRawText())).OfType<OptionResource>().ToList();
        }
        catch (JsonException)
        {
            return [];
        }
    }

    public static OptionCost? ParseCost(string? json) =>
        Parse<OptionCost>(json, root =>
            root.ValueKind == JsonValueKind.Object
            && Text(Property(root, "resource")) is { } resource
            && Int(Property(root, "amount")) is { } amount and >= OptionCost.MinAmount and <= OptionCost.MaxAmount
                ? new OptionCost(resource, amount)
                : null);

    public static ChoiceFilter ParseFilter(string? json) =>
        Parse(json, root =>
        {
            if (root.ValueKind != JsonValueKind.Object)
            {
                return ChoiceFilter.None;
            }

            var levels = Property(root, "spellLevels") is { ValueKind: JsonValueKind.Array } list
                ? list.EnumerateArray().Select(e => Int(e)).OfType<int>().Where(l => l is >= 0 and <= 9).Distinct().Order().ToList()
                : [];
            return new ChoiceFilter(
                Text(Property(root, "spellList")),
                levels,
                Bool(Property(root, "maxSpellLevelBySlots")),
                Text(Property(root, "source")),
                Bool(Property(root, "cantripsOnly")))
            {
                Tools = Property(root, "tools") is { ValueKind: JsonValueKind.Array } tools
                    ? Strings(tools).Distinct(StringComparer.Ordinal).ToList()
                    : [],
                Schools = Property(root, "schools") is { ValueKind: JsonValueKind.Array } schools
                    ? Strings(schools).Select(x => x.ToLowerInvariant()).Distinct(StringComparer.Ordinal).ToList()
                    : [],
                SchoolsExceptAt = Property(root, "schoolsExceptAt") is { ValueKind: JsonValueKind.Array } except
                    ? except.EnumerateArray().Select(e => Int(e)).OfType<int>().Where(l => l is >= 1 and <= 20).Distinct().Order().ToList()
                    : [],
                WeaponCategories = Property(root, "weaponCategories") is { ValueKind: JsonValueKind.Array } categories
                    ? Strings(categories).Select(x => x.ToLowerInvariant()).Distinct(StringComparer.Ordinal).ToList()
                    : [],
                Firearms = Property(root, "firearms") is { ValueKind: JsonValueKind.True or JsonValueKind.False } firearms ? firearms.GetBoolean() : null,
                RitualOnly = Property(root, "ritualOnly") is { ValueKind: JsonValueKind.True },
                Tags = Property(root, "tags") is { ValueKind: JsonValueKind.Array } tags
                    ? Strings(tags).Select(x => x.ToLowerInvariant()).Distinct(StringComparer.Ordinal).ToList()
                    : [],
            };
        }) ?? ChoiceFilter.None;
}
