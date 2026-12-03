using Xunit.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

[Trait("Category", "Measurement")]
public sealed class RealtimeMeasurementTests(ITestOutputHelper output)
{
    public const string OutputVariable = "MEASUREMENTS_OUT";

    [MeasurementFact]
    public Task A_scripted_session_with_refetch_on_every_event() => MeasureAsync(MeasurementMode.Refetch);

    [MeasurementFact]
    public Task A_scripted_session_refetching_one_list_line_per_character_event() => MeasureAsync(MeasurementMode.LineRefetch);

    [MeasurementFact]
    public Task A_scripted_session_patching_tracking_deltas() => MeasureAsync(MeasurementMode.Delta);

    private async Task MeasureAsync(MeasurementMode mode)
    {
        await using var factory = new MeasurementApiFactory { Deltas = mode == MeasurementMode.Delta };
        await using var table = await MeasurementTable.CreateAsync(factory, mode);
        var clock = table.Ledger.Clock;
        clock.Segment = MeasurementSegments.Session;
        await SessionScript.HitPointsAsync(table);
        var away = table.PlayerClients[3];
        await away.DisconnectAsync();
        await SessionScript.ResourcesAsync(table);

        clock.Segment = MeasurementSegments.Reconnect;
        await table.ActAsync(MeasurementSegments.Reconnect, away.ConnectAsync);

        clock.Segment = MeasurementSegments.Session;
        await SessionScript.ConditionsAsync(table);
        await SessionScript.RestsAsync(table);
        await SessionScript.LevelAsync(table);
        await SessionScript.MessagesAsync(table);

        clock.Segment = MeasurementSegments.Gap;
        var gapped = table.PlayerClients[2];
        await gapped.DisconnectAsync();
        gapped.LastSeq = 1;
        await table.ActAsync(MeasurementSegments.Gap, gapped.ConnectAsync);

        var divergent = new List<string>();
        foreach (var client in table.Clients)
        {
            divergent.AddRange(await client.DivergentAsync());
        }

        var report = MeasurementReport.Build(table.Ledger, mode, divergent);
        var markdown = report.ToMarkdown();
        var json = report.ToJson();
        output.WriteLine(markdown);
        output.WriteLine(json);
        var folder = Environment.GetEnvironmentVariable(OutputVariable) is { Length: > 0 } configured
            ? configured
            : Path.Combine(AppContext.BaseDirectory, "measurements");
        Directory.CreateDirectory(folder);
        var name = $"realtime-{mode.ToString().ToLowerInvariant()}";
        await File.WriteAllTextAsync(Path.Combine(folder, $"{name}.md"), markdown);
        await File.WriteAllTextAsync(Path.Combine(folder, $"{name}.json"), json);
        Assert.Empty(divergent);
    }
}
