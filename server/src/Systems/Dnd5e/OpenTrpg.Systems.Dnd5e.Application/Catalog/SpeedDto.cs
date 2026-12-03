namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record SpeedDto(int Value, IReadOnlyList<string> Tags)
{
    public const int MaxTags = 5;

    public const int TagMaxLength = 32;

    public static int Of(IReadOnlyDictionary<string, SpeedDto> speeds, string mode)
    {
        ArgumentNullException.ThrowIfNull(speeds);
        return speeds.GetValueOrDefault(mode)?.Value ?? 0;
    }
}
