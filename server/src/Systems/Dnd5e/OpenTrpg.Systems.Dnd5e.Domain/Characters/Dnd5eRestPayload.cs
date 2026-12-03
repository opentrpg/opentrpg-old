using System.Text.Json;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class Dnd5eRestPayload
{
    public const int MaxHitDicePerClass = 20;

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public static string KindName(RestKind kind) => kind.ToString();

    public static RestKind? Kind(RestRequest request) =>
        Enum.TryParse<RestKind>(request.Kind, ignoreCase: false, out var kind) ? kind : null;

    public static Dictionary<string, int> Normalize(RestKind kind, IReadOnlyDictionary<string, int>? hitDice)
    {
        var dice = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (var (classIndex, count) in hitDice ?? new Dictionary<string, int>())
        {
            if (string.IsNullOrWhiteSpace(classIndex))
            {
                throw DomainException.RuleViolation(Strings.SheetHitDieClassRequired);
            }

            if (count is < 0 or > MaxHitDicePerClass)
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetHitDicePerClassRange, MaxHitDicePerClass));
            }

            if (count > 0)
            {
                var key = classIndex.Trim();
                dice[key] = dice.GetValueOrDefault(key) + count;
            }
        }

        if (kind == RestKind.Long && dice.Count > 0)
        {
            throw DomainException.RuleViolation(Strings.SheetLongRestNoHitDice);
        }

        return dice;
    }

    public static string Serialize(IReadOnlyDictionary<string, int> hitDice) =>
        JsonSerializer.Serialize(new Payload(new Dictionary<string, int>(hitDice, StringComparer.Ordinal)), JsonOptions);

    public static IReadOnlyDictionary<string, int> HitDice(RestRequest request)
    {
        try
        {
            return JsonSerializer.Deserialize<Payload>(request.PayloadJson, JsonOptions)?.HitDice ?? [];
        }
        catch (JsonException)
        {
            return new Dictionary<string, int>();
        }
    }

    private sealed record Payload(Dictionary<string, int>? HitDice);
}
