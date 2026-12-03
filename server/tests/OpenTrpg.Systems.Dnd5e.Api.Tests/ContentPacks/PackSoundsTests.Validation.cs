using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PackSoundsTests
{
    [Fact]
    public async Task Each_invalid_sound_is_reported_at_its_field_with_what_to_fix()
    {
        var notBase64 = Sound("chime-bad-a", [], 100);
        notBase64["data"] = "@@not base64@@";
        var wrongFormat = Sound("chime-bad-h", Tone(), ToneMs);
        wrongFormat["format"] = "mp3";
        var pack = Pack(
            "chime-bad",
            notBase64,
            Sound("chime-bad-b", Encoding.ASCII.GetBytes("RIFF fictitious wave bytes that are not ogg"), 100),
            Sound("chime-bad-c", Ogg(500, head: "OpusHeaX"), 500),
            Sound("chime-bad-d", Ogg(6000), 5000),
            Sound("chime-bad-e", Ogg(1000, padding: 130 * 1024), 1000),
            Sound("chime-bad-f", Tone(), 900),
            Sound("chime-bad-g", Tone(), ToneMs, attribution: null),
            wrongFormat);
        pack["feats"] = JsonNode.Parse("""[ { "index": "chime-bad-feat", "name": "Silent Feat", "sound": "chime-bad-missing" } ]""");
        pack["eventSounds"] = new JsonObject { ["victory"] = "chime-bad-f" };

        var errors = await ErrorsAsync(pack);

        AssertError(errors, "sounds[0].data", "base64");
        AssertError(errors, "sounds[1].data", "not an Ogg file");
        AssertError(errors, "sounds[2].data", "does not hold Opus audio");
        AssertError(errors, "sounds[3].data", "lasts 6000 ms and the maximum is 5000 ms");
        AssertError(errors, "sounds[4].data", "the maximum is 131072 bytes");
        AssertError(errors, "sounds[5].durationMs", $"lasts {ToneMs} ms");
        AssertError(errors, "sounds[6].attribution", "attribution of the pack");
        AssertError(errors, "sounds[7].format", "\"opus\"");
        AssertError(errors, "feats[0].sound", "'chime-bad-missing' does not exist");
        AssertError(errors, "eventSounds.victory", "level-up, rest, message, request, approved, rejected, turn, shop, activation, dice, spend, recover, damage, heal, down, concentration");
        Assert.DoesNotContain(errors, e => e.StartsWith("sounds[5].data", StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_pack_maps_its_sounds_to_the_game_cues()
    {
        var pack = Pack("chime-game", Sound("chime-game-thud", Tone(), ToneMs));
        pack["eventSounds"] = new JsonObject { ["down"] = "chime-game-thud", ["spend"] = "chime-game-thud" };
        var admin = await ImportAsync(pack);
        var events = await admin.GetFromJsonAsync<List<EventSoundDto>>($"{CatalogUrl}/event-sounds");
        Assert.Contains(new EventSoundDto("down", "chime-game-thud", "chime-game"), events!);
    }

    [Fact]
    public async Task A_pack_holds_at_most_fifty_sounds_and_two_megabytes_of_them()
    {
        var many = Pack("chime-many", Enumerable.Range(0, 51).Select(i => Sound($"chime-many-{i}", Tone(), ToneMs)).ToArray());
        AssertError(await ErrorsAsync(many), "sounds", "at most 50 sounds");

        var heavy = Ogg(1000, padding: 125 * 1024);
        var big = Pack("chime-big", Enumerable.Range(0, 17).Select(i => Sound($"chime-big-{i}", heavy, 1000)).ToArray());
        var errors = await ErrorsAsync(big);
        AssertError(errors, "sounds", "at most 2097152 bytes of sounds");
        Assert.DoesNotContain(errors, e => e.StartsWith("sounds[", StringComparison.Ordinal));
    }

    [Fact]
    public async Task The_pack_attribution_covers_sounds_without_their_own()
    {
        var pack = Pack("chime-credit", Sound("chime-credit-bell", Tone(), ToneMs + 40, attribution: null));
        pack["attribution"] = "All sounds by a fictitious studio, CC0.";
        await ImportAsync(pack);
    }

    [Fact]
    public async Task Sound_references_resolve_only_in_the_pack_itself_and_its_required_packs()
    {
        await ImportAsync(Pack("bell-base", Sound("bell-base-bell", Tone(), ToneMs)));
        var orphan = Pack("bell-orphan");
        orphan["eventSounds"] = new JsonObject { ["rest"] = "bell-base-bell", ["dice"] = "dice" };
        var errors = await ErrorsAsync(orphan);
        AssertError(errors, "eventSounds.rest", "'bell-base-bell' does not exist");
        AssertError(errors, "eventSounds.dice", "'dice' does not exist");

        var addon = WithElements(Pack("bell-addon"), "bell-base-bell");
        addon["requires"] = new JsonArray("bell-base");
        var admin = await ImportAsync(addon);
        var events = await admin.GetFromJsonAsync<List<EventSoundDto>>($"{CatalogUrl}/event-sounds");
        Assert.Contains(new EventSoundDto("dice", "bell-base-bell", "bell-addon"), events!);
    }

    [Fact]
    public async Task The_standalone_validator_checks_sounds_and_resolves_them_through_requires()
    {
        var validator = await StandalonePackValidator.CreateAsync();
        Assert.Empty(await validator.AddAsync(PackStream(Pack("bell-solo", Sound("bell-solo-bell", Tone(), ToneMs)))));
        var addon = WithElements(Pack("bell-solo-addon"), "bell-solo-bell");
        Assert.Contains(await validator.AddAsync(PackStream(addon)), e => e.StartsWith("eventSounds.dice:", StringComparison.Ordinal));

        addon["requires"] = new JsonArray("bell-solo");
        Assert.Empty(await validator.AddAsync(PackStream(addon)));
        var broken = Pack("bell-solo-broken", Sound("bell-solo-broken-x", Ogg(400, head: "OpusHeaX"), 400));
        Assert.Contains(await validator.AddAsync(PackStream(broken)), e => e.StartsWith("sounds[0].data:", StringComparison.Ordinal));
    }

    private static MemoryStream PackStream(JsonObject pack) => new(Encoding.UTF8.GetBytes(pack.ToJsonString()));
}
