namespace OpenTrpg.Core.Api.Realtime;

public sealed class RealtimeOptions
{
    public const string SectionName = "Realtime";

    public int MaxConnectionsPerUser { get; set; } = 5;
}
