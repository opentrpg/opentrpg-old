using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Counters;

internal static class CounterPack
{
    public const string PacksUrl = "/api/v1/admin/content-packs";
    public const string Key = "rabia-ejemplo-reserva";
    public const string Subclass = "rabia-ejemplo-bestia";

    public const string Counter = """
        {"key":"rabia-ejemplo-reserva","name":"Reserva de ejemplo","max":"100",
         "sources":[{"on":"DamageTaken"},{"on":"DamageDealt"}],
         "reset":{"idleRounds":2,"on":["ShortRest"]},
         "thresholds":[
          {"at":10,"until":50,"label":"Despertar","modifiers":[{"kind":"DamageBonus","value":2}],
           "naturalWeapons":[{"name":"Garras de ejemplo","damage":"1d6","damageType":"slashing"}]},
          {"at":20,"modifiers":[{"kind":"DamageResistance","target":"bludgeoning"}]},
          {"at":40,"modifiers":[{"kind":"Speed","target":"climb","value":"speed:walk"},{"kind":"Sense","target":"blindsight","value":10}]},
          {"at":50,"label":"Cumbre","modifiers":[{"kind":"DamageBonus","value":3}]}]}
        """;

    public const string Panel = """[{"id":"aullido","kind":"action","label":"Aullido","effects":[{"kind":"counter","key":"rabia-ejemplo-reserva","add":"2d6"}]}]""";

    public const string Sources = """[{"counter":"rabia-ejemplo-reserva","on":"DamagePrevented"}]""";

    public const string Modifiers = """[{"kind":"AttacksPerAction","value":3,"condition":{"counter":{"key":"rabia-ejemplo-reserva","min":51}}}]""";

    public static string PackJson(string counters = $"[{Counter}]", string sources = Sources, string modifiers = Modifiers, string panel = Panel) => $$"""
        {"formatVersion":1,"id":"rabia-ejemplo","name":"Rabia de ejemplo","version":"1.0.0",
         "classes":[{"extends":"fighter","subclasses":[{"index":"{{Subclass}}","name":"Bestia de ejemplo","description":["Texto de ejemplo."],
           "panel":{{panel}},
           "levels":[{"level":3,"features":[
             {"index":"rabia-ejemplo-aspecto","name":"Aspecto de ejemplo","description":["Texto de ejemplo."],"counters":{{counters}},"modifiers":{{modifiers}}},
             {"index":"rabia-ejemplo-sed","name":"Sed de ejemplo","description":["Texto de ejemplo."],"counterSources":{{sources}}}]}]}]}]}
        """;

    public static StringContent Content(string json) => new(json, Encoding.UTF8, "application/json");

    public static async Task<(CampaignScenario Scenario, CharacterDetailDto Hero)> HeroAsync(ApiFactory factory)
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync($"{PacksUrl}?confirm=true", Content(PackJson()));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Bestia");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = Subclass, level = 3 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 10, wis = 10, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var activate = await s.Dm.ActivateAsync(hero.Id);
        Assert.True(activate.StatusCode == HttpStatusCode.OK, await activate.Content.ReadAsStringAsync());
        return (s, (await activate.Content.ReadFromJsonAsync<CharacterDetailDto>())!);
    }

    public static CounterDto Of(CharacterDetailDto detail) => Assert.Single(detail.Combat.Counters);

    public static async Task<CharacterDetailDto> SetAsync(SignedInUser actor, Guid id, int value)
    {
        var response = await actor.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/counters/{Key}", new { value });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    public static Task<HttpResponseMessage> EventAsync(SignedInUser actor, Guid id, string on, int amount) =>
        actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/counters/events", new { on, amount });
}
