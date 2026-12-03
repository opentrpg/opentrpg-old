using System.Net;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Party.LevelGrantDeliveryTests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

public sealed class LevelGrantEventTests(RecordingCatalogApiFactory factory) : IClassFixture<RecordingCatalogApiFactory>
{
    [Fact]
    public async Task Seeing_a_granted_level_tells_only_the_DMs_and_only_the_first_time()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await FirstLevelFighterAsync(s, "Jozan");
        await GrantAsync(s.Dm, s.CampaignId, hero.Id);

        Assert.Equal(HttpStatusCode.NoContent, (await SeenAsync(s.Player, hero.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await SeenAsync(s.Player, hero.Id)).StatusCode);

        var seen = factory.Notifier.Of(s.CampaignId, Dnd5eEventTypes.LevelUpSeen);
        Assert.Equal(new[] { s.Owner.Id, s.Dm.Id }.Order(), seen.SelectMany(e => e.Audience.Users).Order());
        Assert.All(seen, e => Assert.Equal((false, hero.Id), (e.Audience.Members, e.Event.CharacterId)));
    }
}

public sealed class RecordingCatalogApiFactory : ApiFactory
{
    public RecordingNotifier Notifier { get; } = new();

    protected override bool SeedCatalog => true;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<ICampaignNotifier>();
            services.AddSingleton<ICampaignNotifier>(Notifier);
        });
    }
}

public sealed class RecordingNotifier : ICampaignNotifier
{
    private readonly List<(CampaignEvent Event, CampaignAudience Audience)> _events = [];

    public IReadOnlyList<(CampaignEvent Event, CampaignAudience Audience)> Of(Guid campaignId, string type)
    {
        lock (_events)
        {
            return _events.Where(e => e.Event.CampaignId == campaignId && e.Event.Type == type).ToList();
        }
    }

    public Task PublishAsync(CampaignEvent e, CampaignAudience audience, CancellationToken cancellationToken = default)
    {
        lock (_events)
        {
            _events.Add((e, audience));
        }

        return Task.CompletedTask;
    }
}
