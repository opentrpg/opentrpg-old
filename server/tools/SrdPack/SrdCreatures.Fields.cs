using System.Globalization;
using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdCreatures
{
    private const string Hover = "hover";

    private static IReadOnlyDictionary<string, SpeedDto> Speeds(JsonElement m)
    {
        var speeds = new Dictionary<string, SpeedDto>(StringComparer.Ordinal);
        if (!m.TryGetProperty("speed", out var speed) || speed.ValueKind != JsonValueKind.Object)
        {
            return speeds;
        }

        var hover = speed.TryGetProperty(Hover, out var hoverJson) && hoverJson.ValueKind == JsonValueKind.True;
        foreach (var entry in speed.EnumerateObject())
        {
            if (entry.Value.ValueKind == JsonValueKind.True && entry.Name == Hover)
            {
                continue;
            }

            var match = FeetPattern().Match(entry.Value.ToString());
            if (!match.Success)
            {
                throw new InvalidOperationException($"Creature '{Text(m, "index")}': speed '{entry.Name}' has no feet ({entry.Value}).");
            }

            speeds[entry.Name] = new SpeedDto(int.Parse(match.Value, CultureInfo.InvariantCulture), hover && entry.Name == "fly" ? [Hover] : []);
        }

        if (hover && !speeds.ContainsKey("fly"))
        {
            throw new InvalidOperationException($"Creature '{Text(m, "index")}': hover without a fly speed.");
        }

        return speeds;
    }

    private static string? ArmorClassType(JsonElement m)
    {
        var entries = Array(m, "armor_class").ToList();
        if (entries.Count == 0)
        {
            return null;
        }

        var parts = new List<string> { ArmorText(entries[0]) ?? string.Empty };
        foreach (var extra in entries.Skip(1))
        {
            var value = (int)(Number(extra, "value") ?? 0);
            parts.Add(Text(extra, "type") switch
            {
                "condition" => $"{value} while {Lower(Text(extra.GetProperty("condition"), "name"))}",
                "spell" => $"{value} with {Lower(Text(extra.GetProperty("spell"), "name"))}",
                _ => $"{value} with {ArmorText(extra)}",
            });
        }

        var text = string.Join("; ", parts);
        return text.Length == 0 ? null : text;
    }

    private static string? ArmorText(JsonElement entry) =>
        Text(entry, "type") == "armor" && Array(entry, "armor").Select(a => Lower(Text(a, "name"))).ToList() is { Count: > 0 } armor
            ? string.Join(", ", armor)
            : Text(entry, "type");

    private static string Lower(string? text) => (text ?? string.Empty).ToLowerInvariant();
}
