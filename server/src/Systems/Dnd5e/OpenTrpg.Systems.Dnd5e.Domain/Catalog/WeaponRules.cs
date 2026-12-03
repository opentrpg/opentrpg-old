using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record WeaponRules
{
    public static WeaponRules None { get; } = new();

    public bool? AddAbilityToDamage { get; init; }

    public IReadOnlyDictionary<string, int> Requires { get; init; } = new Dictionary<string, int>();

    public IReadOnlyList<string> AttunementClasses { get; init; } = [];

    public string? FirearmEra { get; init; }

    public string? GraftSlot { get; init; }

    public static WeaponRules Parse(string? systemDataJson)
    {
        if (string.IsNullOrWhiteSpace(systemDataJson))
        {
            return None;
        }

        try
        {
            using var document = JsonDocument.Parse(systemDataJson);
            var root = document.RootElement;
            if (root.ValueKind != JsonValueKind.Object)
            {
                return None;
            }

            var requires = new Dictionary<string, int>(StringComparer.Ordinal);
            if (root.TryGetProperty("requires", out var req) && req.ValueKind == JsonValueKind.Object)
            {
                foreach (var entry in req.EnumerateObject())
                {
                    if (Abilities.IsValid(entry.Name) && entry.Value.ValueKind == JsonValueKind.Number && entry.Value.TryGetInt32(out var min))
                    {
                        requires[entry.Name] = min;
                    }
                }
            }

            return new WeaponRules
            {
                AddAbilityToDamage = root.TryGetProperty("addAbilityToDamage", out var add) && add.ValueKind is JsonValueKind.True or JsonValueKind.False ? add.GetBoolean() : null,
                Requires = requires,
                AttunementClasses = root.TryGetProperty("attunementClasses", out var classes) && classes.ValueKind == JsonValueKind.Array
                    ? classes.EnumerateArray().Where(c => c.ValueKind == JsonValueKind.String).Select(c => c.GetString()!).ToList()
                    : [],
                FirearmEra = root.TryGetProperty("firearm", out var firearm) && firearm.ValueKind == JsonValueKind.Object ? Text(firearm, "era") : null,
                GraftSlot = root.TryGetProperty("graft", out var graft) && graft.ValueKind == JsonValueKind.Object ? Text(graft, "slot") : null,
            };
        }
        catch (JsonException)
        {
            return None;
        }
    }

    private static string? Text(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String && value.GetString()?.Trim() is { Length: > 0 } text ? text : null;

    public IEnumerable<string> UnmetRequirements(Func<string, int> score, Func<string, string> abilityName)
    {
        foreach (var (ability, min) in Requires.OrderBy(r => Abilities.All.ToList().IndexOf(r.Key)))
        {
            var current = score(ability);
            if (current < min)
            {
                yield return string.Format(CultureInfo.InvariantCulture, Strings.CatalogWeaponRequirementUnmet, abilityName(ability), min, current);
            }
        }
    }
}
