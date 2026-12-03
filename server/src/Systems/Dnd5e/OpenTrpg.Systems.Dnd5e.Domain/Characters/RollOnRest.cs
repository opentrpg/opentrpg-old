using System.Globalization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record RollOnRest(int Die, int Count, RestKind Rest)
{
    public const int MaxCount = 20;

    public static IReadOnlyList<int> AllowedDice { get; } = [4, 6, 8, 10, 12, 20, 100];

    public static int? ParseDie(string? dice)
    {
        var text = (dice ?? string.Empty).Trim().ToLowerInvariant();
        if (text.StartsWith("1d", StringComparison.Ordinal))
        {
            text = text[1..];
        }

        return text.StartsWith('d') && int.TryParse(text[1..], NumberStyles.None, CultureInfo.InvariantCulture, out var die) && AllowedDice.Contains(die)
            ? die
            : null;
    }

    public static RestKind? ParseRest(string? rest) => (rest ?? string.Empty).Trim().ToLowerInvariant() switch
    {
        "short" or "shortrest" => RestKind.Short,
        "long" or "longrest" => RestKind.Long,
        _ => null,
    };

    public string Dice => $"d{Die}";

    public bool RollsAfter(RestKind kind) => kind == RestKind.Long || Rest == RestKind.Short;
}
