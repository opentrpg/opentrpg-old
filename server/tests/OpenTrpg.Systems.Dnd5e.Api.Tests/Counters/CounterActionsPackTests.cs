using System.Net;
using OpenTrpg.Core.Api.Tests;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Counters.CounterPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Counters;

public class CounterActionsPackTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Trait = "races[0].traits[0].counterActions";

    [Theory]
    [InlineData("""[{"name":"A","counter":"brio-ejemplo-reserva","add":"2"}]""", "[0].key")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"2"},{"key":"brio-ejemplo-a","name":"B","counter":"brio-ejemplo-reserva","add":"2"}]""", "[1].key")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-otro","add":"2"}]""", "[0].counter")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva"}]""", "[0].add")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"2d6+fuerza"}]""", "[0].add")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"2","timing":"bonusAction"}]""", "[0].timing")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"2","uses":{"max":"1d4"}}]""", "[0].uses.max")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"2","uses":{"max":"1","recharge":"Siempre"}}]""", "[0].uses.recharge")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"2","uses":{"max":"1","recharge":"Custom"}}]""", "[0].uses.rechargeText")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"2","uses":{"max":"1","regain":"lo que sea"}}]""", "[0].uses.regain")]
    [InlineData("""[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"1"},{"key":"brio-ejemplo-b","name":"A","counter":"brio-ejemplo-reserva","add":"1"},{"key":"brio-ejemplo-c","name":"A","counter":"brio-ejemplo-reserva","add":"1"},{"key":"brio-ejemplo-d","name":"A","counter":"brio-ejemplo-reserva","add":"1"},{"key":"brio-ejemplo-e","name":"A","counter":"brio-ejemplo-reserva","add":"1"},{"key":"brio-ejemplo-f","name":"A","counter":"brio-ejemplo-reserva","add":"1"}]""", "")]
    public async Task Invalid_counter_actions_are_reported_with_their_path(string actions, string path)
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsync(PacksUrl, Content(CounterActionPack.PackJson(actions)));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains($"{Trait}{path}", await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task Add_formulas_read_counters_and_character_names()
    {
        var admin = await factory.CreateAdminClientAsync();
        const string actions = """[{"key":"brio-ejemplo-a","name":"A","counter":"brio-ejemplo-reserva","add":"1d6+prof+counter:brio-ejemplo-reserva","uses":{"max":"prof","recharge":"LongRest"}}]""";

        var response = await admin.PostAsync(PacksUrl, Content(CounterActionPack.PackJson(actions)));

        Assert.True(response.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }
}
