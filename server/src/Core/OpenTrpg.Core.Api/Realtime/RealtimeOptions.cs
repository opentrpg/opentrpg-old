namespace OpenTrpg.Core.Api.Realtime;

public sealed class RealtimeOptions
{
    public const string SectionName = "Realtime";

    public int MaxConnectionsPerUser { get; set; } = 5;

    public int ReplayEvents { get; set; } = 256;

    public int ReplayMinutes { get; set; } = 60;
}
