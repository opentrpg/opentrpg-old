using System.Text.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? Resource(string path, PackResourceJson? resource)
    {
        if (resource is null)
        {
            return null;
        }

        var key = Reference($"{path}.key", resource.Key);
        if (key is null)
        {
            AddError($"{path}.key", Strings.PackRequiredField);
        }

        var name = RequiredText($"{path}.name", resource.Name, CharacterResource.NameMaxLength);
        var max = ResourceMax($"{path}.max", resource.Max);

        var recharge = string.IsNullOrWhiteSpace(resource.Recharge) ? RechargeKind.LongRest : RechargeValue($"{path}.recharge", resource.Recharge);

        object? rollOnRest = null;
        if (resource.RollOnRest is { } roll)
        {
            var die = RollOnRest.ParseDie(roll.Dice);
            if (die is null)
            {
                AddError($"{path}.rollOnRest.dice", string.Format(Strings.PackDieInvalid, string.Join(", ", RollOnRest.AllowedDice.Select(d => $"d{d}"))));
            }

            var count = RequiredInt($"{path}.rollOnRest.count", roll.Count, 1, RollOnRest.MaxCount);
            var rest = RollOnRest.ParseRest(roll.Rest);
            if (rest is null)
            {
                AddError($"{path}.rollOnRest.rest", Strings.PackShortOrLong);
            }

            rollOnRest = new { dice = die is null ? null : $"d{die}", count, rest = rest == RestKind.Short ? "short" : "long" };
        }

        object? rechargeRoll = null;
        if (resource.RechargeRoll is { } rechargeJson)
        {
            var die = RollOnRest.ParseDie(rechargeJson.Dice);
            if (die is null)
            {
                AddError($"{path}.rechargeRoll.dice", string.Format(Strings.PackDieInvalid, string.Join(", ", RollOnRest.AllowedDice.Select(d => $"d{d}"))));
            }

            var minimum = RequiredInt($"{path}.rechargeRoll.min", rechargeJson.Min, 1, die ?? 100);
            if (die is not null && minimum is not null)
            {
                rechargeRoll = new { dice = $"d{die}", min = minimum };
            }
        }

        var dice = ResourceExpression($"{path}.dice", resource.Dice);
        var scale = Scale($"{path}.scale", resource.Scale);
        if (resource.Scale is not null && resource.DiceByLevel is null && resource.RechargeByLevel is null)
        {
            AddError($"{path}.scale", Strings.PackScaleNeedsTable);
        }

        SortedDictionary<string, string>? diceByLevel = null;
        if (resource.DiceByLevel is { } diceTable)
        {
            diceByLevel = LevelTable($"{path}.diceByLevel", diceTable, (entryPath, value) => value is null ? null : ResourceExpression(entryPath, value), scale);
        }

        SortedDictionary<string, string>? rechargeByLevel = null;
        if (resource.RechargeByLevel is { } rechargeTable)
        {
            rechargeByLevel = LevelTable($"{path}.rechargeByLevel", rechargeTable, (entryPath, value) => RechargeValue(entryPath, value)?.ToString(), scale);
        }

        var regain = Regain($"{path}.regain", resource.Regain, diceOnly: false);
        var spend = Spend($"{path}.spend", resource.Spend);

        var custom = recharge == RechargeKind.Custom || rechargeByLevel?.ContainsValue(nameof(RechargeKind.Custom)) == true;
        var rechargeText = RechargeText($"{path}.rechargeText", resource.RechargeText, custom);
        var timing = Timing($"{path}.timing", resource.Timing);
        var allows = Allows($"{path}.allows", resource.Allows);

        var result = new Dictionary<string, object?>
        {
            ["key"] = key,
            ["name"] = name,
            ["max"] = max,
            ["recharge"] = (recharge ?? RechargeKind.LongRest).ToString(),
        };
        if (rechargeText is not null)
        {
            result["rechargeText"] = rechargeText;
        }

        if (timing is not null)
        {
            result["timing"] = timing;
        }

        if (allows is not null)
        {
            result["allows"] = allows;
        }

        if (rollOnRest is not null)
        {
            result["rollOnRest"] = rollOnRest;
        }

        if (rechargeRoll is not null)
        {
            result["rechargeRoll"] = rechargeRoll;
        }

        if (dice is not null)
        {
            result["dice"] = dice;
        }

        if (diceByLevel is not null)
        {
            result["diceByLevel"] = diceByLevel;
        }

        if (rechargeByLevel is not null)
        {
            result["rechargeByLevel"] = rechargeByLevel;
        }

        if (scale is not null)
        {
            result["scale"] = scale;
        }

        if (regain is not null)
        {
            result["regain"] = regain;
        }

        if (spend is not null)
        {
            result["spend"] = spend;
        }

        if (resource.PlayerRestore == true)
        {
            result["playerRestore"] = true;
        }

        if (Nested(path, resource, resource.Localized) is { } localized)
        {
            result["localized"] = localized;
        }

        return LevelChoiceJson.Serialize(result);
    }

    private static string ResourceMaxHelp => Strings.PackResourceMaxHelp;

    private object? ResourceMax(string path, JsonElement? max)
    {
        switch (max)
        {
            case { ValueKind: JsonValueKind.Number } number:
                if (number.TryGetInt32(out var value) && value is >= 1 and <= CharacterResource.MaxUses)
                {
                    return value.ToString(System.Globalization.CultureInfo.InvariantCulture);
                }

                break;
            case { ValueKind: JsonValueKind.String } text:
                if (text.GetString()?.Trim() is { Length: > 0 } formula)
                {
                    return ResourceMaxFormula(path, formula, 1) ? formula : null;
                }

                break;
            case { ValueKind: JsonValueKind.Object } maxObject:
                return ResourceMaxObject(path, maxObject);
        }

        AddError(path, string.Format(Strings.PackMustBe, ResourceMaxHelp));
        return null;
    }
}
