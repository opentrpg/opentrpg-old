using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class MeasurementTable : IAsyncDisposable
{
    private static readonly TimeSpan Timeout = TimeSpan.FromSeconds(30);
    private static readonly string[] Names = ["Brisa", "Corvo", "Dalia", "Ezra"];

    private readonly CampaignEventLog _log;

    private MeasurementTable(CampaignEventLog log, MeasurementLedger ledger, CampaignScenario scenario, IReadOnlyList<SignedInUser> players, IReadOnlyList<CharacterDetailDto> heroes, MeasuredClient dm, IReadOnlyList<MeasuredClient> playerClients)
    {
        _log = log;
        (Ledger, Scenario, Players, Heroes, Dm, PlayerClients) = (ledger, scenario, players, heroes, dm, playerClients);
    }

    public MeasurementLedger Ledger { get; }

    public CampaignScenario Scenario { get; }

    public IReadOnlyList<SignedInUser> Players { get; }

    public IReadOnlyList<CharacterDetailDto> Heroes { get; }

    public MeasuredClient Dm { get; }

    public IReadOnlyList<MeasuredClient> PlayerClients { get; }

    public IEnumerable<MeasuredClient> Clients => [Dm, .. PlayerClients];

    public static async Task<MeasurementTable> CreateAsync(MeasurementApiFactory factory, MeasurementMode mode, int playerCount = 4)
    {
        var ledger = new MeasurementLedger();
        var s = await factory.CreateCampaignScenarioAsync();
        var players = new List<SignedInUser> { s.Player };
        foreach (var name in Names.Take(playerCount).Skip(1))
        {
            var player = await factory.CreateSignedInUserAsync($"{name} Player");
            await s.Owner.AddMemberAsync(s.CampaignId, player, CampaignScenario.PlayerRole);
            players.Add(player);
        }

        var heroes = new List<CharacterDetailDto>();
        for (var i = 0; i < players.Count; i++)
        {
            heroes.Add(await ItemTestHelpers.ActiveFighterAsync(players[i], s.Dm, s.CampaignId, Names[i]));
        }

        var dm = new MeasuredClient(factory, "dm", Token(s.Dm), ledger, mode) { CampaignId = s.CampaignId, UserId = s.Dm.Id, Screen = RefetchPolicy.DmScreen };
        var playerClients = players
            .Select((p, i) => new MeasuredClient(factory, $"player{i + 1}", Token(p), ledger, mode)
            {
                CampaignId = s.CampaignId,
                UserId = p.Id,
                CharacterId = heroes[i].Id,
                Screen = RefetchPolicy.PlayerScreen,
            })
            .ToList();
        var table = new MeasurementTable(factory.Services.GetRequiredService<CampaignEventLog>(), ledger, s, players, heroes, dm, playerClients);
        foreach (var client in table.Clients)
        {
            await client.ConnectAsync();
            await client.LoadAsync();
        }

        return table;
    }

    public async Task ActAsync(string action, Func<Task> act)
    {
        Ledger.Clock.StartAction(action);
        await act();
        await IdleAsync();
    }

    public async Task IdleAsync()
    {
        var expected = await ExpectedSeqsAsync();
        var deadline = DateTime.UtcNow + Timeout;
        while (!Clients.All(c => c.HasSettled(expected.GetValueOrDefault(c.UserId))))
        {
            Assert.True(DateTime.UtcNow < deadline, "The clients did not settle in time.");
            await Task.Delay(10);
        }
    }

    private async Task<Dictionary<Guid, long?>> ExpectedSeqsAsync()
    {
        var stream = _log.Stream(Scenario.CampaignId);
        await stream.Gate.WaitAsync();
        try
        {
            return Clients.ToDictionary(
                c => c.UserId,
                c => stream.Ring.Where(e => e.Audience.Reaches(c.UserId)).Select(e => (long?)e.Seq).Max());
        }
        finally
        {
            stream.Gate.Release();
        }
    }

    public async ValueTask DisposeAsync()
    {
        foreach (var client in Clients)
        {
            await client.DisposeAsync();
        }
    }

    private static string Token(SignedInUser user) => user.Client.DefaultRequestHeaders.Authorization!.Parameter!;
}
