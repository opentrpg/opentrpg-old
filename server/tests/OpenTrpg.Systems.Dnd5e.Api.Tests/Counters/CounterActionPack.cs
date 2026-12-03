using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Counters.CounterPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Counters;

internal static class CounterActionPack
{
    public const string Race = "brio-ejemplo-pueblo";
    public const string Counter = "brio-ejemplo-reserva";
    public const string Strike = "brio-ejemplo-golpe";
    public const string Calm = "brio-ejemplo-calma";

    public const string Actions = """
        [{"key":"brio-ejemplo-golpe","name":"Golpe de ejemplo","counter":"brio-ejemplo-reserva","add":"4d6","timing":"BonusAction",
          "uses":{"max":"1","recharge":"ShortRest"}},
         {"key":"brio-ejemplo-calma","name":"Calma de ejemplo","counter":"brio-ejemplo-reserva","add":"2","timing":"Free"}]
        """;

    public static string PackJson(string actions = Actions) => $$"""
        {"formatVersion":1,"id":"brio-ejemplo","name":"Brío de ejemplo","version":"1.0.0",
         "races":[{"index":"{{Race}}","name":"Pueblo de ejemplo","speed":30,"size":"Medium","languages":["Common"],
           "traits":[{"index":"brio-ejemplo-furia","name":"Furia de ejemplo","description":["Rasgo ficticio."],
             "counters":[{"key":"{{Counter}}","name":"Reserva de brío","max":"20","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":10}]}],
             "counterActions":{{actions}}}]}]}
        """;

    public static async Task<(CampaignScenario Scenario, CharacterDetailDto Hero)> HeroAsync(ApiFactory factory)
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync($"{PacksUrl}?confirm=true", Content(PackJson()));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Brío");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = Race,
            classes = new[] { new { classIndex = "fighter", level = 1 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 10, wis = 10, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var activate = await s.Dm.ActivateAsync(hero.Id);
        Assert.True(activate.StatusCode == HttpStatusCode.OK, await activate.Content.ReadAsStringAsync());
        return (s, (await activate.Content.ReadFromJsonAsync<CharacterDetailDto>())!);
    }

    public static Task<HttpResponseMessage> RunAsync(SignedInUser actor, Guid id, string key, int? value = null) =>
        actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/counter-actions/{key}", new { value });
}
