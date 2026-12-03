using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PackSoundsTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    [Fact]
    public async Task A_valid_sound_is_listed_for_campaigns_that_enable_its_pack_and_served_with_a_strong_etag()
    {
        var tone = Tone();
        await ImportAsync(Pack("chime-serve", Sound("chime-serve-bell", tone, ToneMs)));
        var s = await factory.CreateCampaignScenarioAsync();
        var list = $"{CatalogUrl}/sounds?campaignId={s.CampaignId}";
        Assert.DoesNotContain((await s.Player.Client.GetFromJsonAsync<List<SoundDto>>(list))!, x => x.Source == "chime-serve");

        await s.EnablePacksAsync("chime-serve");
        var sound = (await s.Player.Client.GetFromJsonAsync<List<SoundDto>>(list))!.Single(x => x.Source == "chime-serve");
        var sha = Convert.ToHexStringLower(SHA256.HashData(tone));
        Assert.Equal(("chime-serve-bell", "opus", ToneMs, sha, Credit), (sound.Index, sound.Format, sound.DurationMs, sound.Sha256, sound.Attribution));
        Assert.Equal($"{CatalogUrl}/sounds/chime-serve-bell", sound.Url);

        var response = await s.Player.Client.GetAsync($"{sound.Url}?campaignId={s.CampaignId}");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("audio/ogg", response.Content.Headers.ContentType!.MediaType);
        Assert.Equal($"\"{sha}\"", response.Headers.ETag!.Tag);
        Assert.False(response.Headers.ETag.IsWeak);
        Assert.Equal(tone, await response.Content.ReadAsByteArrayAsync());

        using var cached = new HttpRequestMessage(HttpMethod.Get, sound.Url);
        cached.Headers.IfNoneMatch.Add(new EntityTagHeaderValue($"\"{sha}\""));
        Assert.Equal(HttpStatusCode.NotModified, (await s.Player.Client.SendAsync(cached)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Player.Client.GetAsync($"{CatalogUrl}/sounds/chime-serve-none")).StatusCode);
    }

    [Fact]
    public async Task Features_feats_spells_items_and_events_reference_the_pack_sounds()
    {
        await ImportAsync(WithElements(Pack("chime-refs", Sound("chime-refs-bell", Tone(), ToneMs)), "chime-refs-bell"));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("chime-refs");
        var scope = $"campaignId={s.CampaignId}";
        var client = s.Player.Client;

        Assert.Equal("chime-refs-bell", (await client.GetFromJsonAsync<FeatureDto>($"{CatalogUrl}/features/chime-refs-peal?{scope}"))!.Sound);
        Assert.Equal("chime-refs-bell", (await client.GetFromJsonAsync<OptionDetailDto>($"{CatalogUrl}/options/chime-refs-alert?{scope}"))!.Sound);
        Assert.Equal("chime-refs-bell", (await client.GetFromJsonAsync<SpellDetailDto>($"{CatalogUrl}/spells/chime-refs-ring?{scope}"))!.Sound);
        Assert.Null((await client.GetFromJsonAsync<SpellDetailDto>($"{CatalogUrl}/spells/fireball?{scope}"))!.Sound);
        var items = await client.GetFromJsonAsync<JsonObject>($"{CatalogUrl}/items?search=Tin%20Whistle&{scope}");
        var id = items!["items"]!.AsArray().Single(i => i!["index"]!.GetValue<string>() == "chime-refs-whistle")!["id"]!.GetValue<Guid>();
        var item = await client.GetFromJsonAsync<JsonObject>($"{CatalogUrl}/items/{id}");
        Assert.Equal("chime-refs-bell", item!["system"]!["sound"]!.GetValue<string>());

        var events = (await client.GetFromJsonAsync<List<EventSoundDto>>($"{CatalogUrl}/event-sounds?{scope}"))!;
        Assert.Equal(
            [new EventSoundDto("dice", "chime-refs-bell", "chime-refs"), new EventSoundDto("level-up", "chime-refs-bell", "chime-refs")],
            events.Where(e => e.Source == "chime-refs").ToList());
    }

    [Fact]
    public async Task Reimporting_a_pack_replaces_its_sounds_and_event_sounds()
    {
        await ImportAsync(WithElements(Pack("chime-again", Sound("chime-again-bell", Tone(), ToneMs)), "chime-again-bell"));
        var next = Pack("chime-again", Sound("chime-again-gong", Ogg(1200), 1200));
        next["version"] = "1.1.0";
        next["eventSounds"] = new JsonObject { ["rest"] = "chime-again-gong" };
        var admin = await ImportAsync(next);

        var sounds = (await admin.GetFromJsonAsync<List<SoundDto>>($"{CatalogUrl}/sounds"))!.Where(x => x.Source == "chime-again").ToList();
        Assert.Equal(("chime-again-gong", 1200), (sounds.Single().Index, sounds.Single().DurationMs));
        Assert.Equal(HttpStatusCode.NotFound, (await admin.GetAsync($"{CatalogUrl}/sounds/chime-again-bell")).StatusCode);
        var events = (await admin.GetFromJsonAsync<List<EventSoundDto>>($"{CatalogUrl}/event-sounds"))!.Where(e => e.Source == "chime-again");
        Assert.Equal([new EventSoundDto("rest", "chime-again-gong", "chime-again")], events.ToList());

        Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"{PacksUrl}/chime-again")).StatusCode);
        Assert.DoesNotContain((await admin.GetFromJsonAsync<List<SoundDto>>($"{CatalogUrl}/sounds"))!, x => x.Source == "chime-again");
        Assert.DoesNotContain((await admin.GetFromJsonAsync<List<EventSoundDto>>($"{CatalogUrl}/event-sounds"))!, x => x.Source == "chime-again");
    }
}
