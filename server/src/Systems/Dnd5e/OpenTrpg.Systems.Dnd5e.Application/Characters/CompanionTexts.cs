using System.Globalization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class CompanionTexts
{
    public static CompanionRule Resolve(CompanionRule rule, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(texts);
        TextResolution For(System.Text.Json.Nodes.JsonObject? localized) => texts.For(rule.TextSource, localized);
        var growth = rule.Growth;
        return rule with
        {
            Growth = growth with
            {
                FeaturesByLevel = Features(For(growth.Localized), growth.FeaturesByLevel),
                Archetypes = [.. growth.Archetypes.Select(a => a with
                {
                    Name = For(a.Localized).Text("name", a.Name),
                    FeaturesByLevel = Features(For(a.Localized), a.FeaturesByLevel),
                })],
            },
            SharedPerRound = [.. rule.SharedPerRound.Select(c => c with { Label = For(c.Localized).Text("label", c.Label) })],
            WithoutOrders = rule.WithoutOrders is { } orders ? orders with { Text = For(orders.Localized).Text("text", orders.Text) } : null,
            SpellChannel = rule.SpellChannel is { Text: { } text } channel ? channel with { Text = For(channel.Localized).Text("text", text) } : rule.SpellChannel,
        };
    }

    public static string? OriginalName(CompanionRule original, string key, string resolved) =>
        original.Archetype(key) is { } archetype && archetype.Name != resolved ? archetype.Name : null;

    private static Dictionary<int, string> Features(TextResolution t, IReadOnlyDictionary<int, string> features)
    {
        var resolved = t.Map("featuresByLevel", features.ToDictionary(f => f.Key.ToString(CultureInfo.InvariantCulture), f => f.Value, StringComparer.Ordinal));
        return features.ToDictionary(f => f.Key, f => resolved[f.Key.ToString(CultureInfo.InvariantCulture)]);
    }
}
