using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class MeasurementTable : IAsyncDisposable
{
    private const double QuietMs = 100;
    private static readonly TimeSpan Timeout = TimeSpan.FromSeconds(30);
    private static readonly string[] Names = ["Brisa", "Corvo", "Dalia", "Ezra"];

    private MeasurementTable(MeasurementLedger ledger, CampaignScenario scenario, IReadOnlyList<SignedInUser> players, IReadOnlyList<CharacterDetailDto> heroes, MeasuredClient dm, IReadOnlyList<MeasuredClient> playerClients)
    {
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

        var dm = new MeasuredClient(factory, "dm", Token(s.Dm), ledger, mode) { CampaignId = s.CampaignId, Screen = RefetchPolicy.DmScreen };
        var playerClients = players
            .Select((p, i) => new MeasuredClient(factory, $"player{i + 1}", Token(p), ledger, mode)
            {
                CampaignId = s.CampaignId,
                CharacterId = heroes[i].Id,
                Screen = RefetchPolicy.PlayerScreen,
            })
            .ToList();
        var table = new MeasurementTable(ledger, s, players, heroes, dm, playerClients);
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
        var deadline = DateTime.UtcNow + Timeout;
        while (!Clients.All(c => c.IsIdle(Ledger.Clock.Now, QuietMs)))
        {
            Assert.True(DateTime.UtcNow < deadline, "The clients did not settle in time.");
            await Task.Delay(10);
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
