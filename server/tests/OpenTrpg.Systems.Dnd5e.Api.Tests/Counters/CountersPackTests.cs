using System.Net;
using OpenTrpg.Core.Api.Tests;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Counters.CounterPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Counters;

public class CountersPackTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Feature = "levels[0].features[0]";

    [Fact]
    public async Task A_counter_reaches_the_wire_and_its_rows_follow_the_value()
    {
        var (s, hero) = await HeroAsync(factory);

        var counter = Of(hero);
        Assert.Equal((Key, "Reserva de ejemplo", 0, 100), (counter.Key, counter.Name, counter.Value, counter.Max));
        Assert.Equal(["DamageTaken", "DamageDealt", "DamagePrevented"], counter.Sources);
        Assert.Equal(2, counter.Reset.IdleRounds);
        Assert.Equal(["ShortRest"], counter.Reset.On);
        Assert.Equal([(10, 50, "Despertar"), (20, null, null), (40, null, null), (50, null, "Cumbre")], counter.Thresholds.Select(t => (t.At, t.Until, t.Label)));
        Assert.Equal(Key, Assert.Single(hero.System().Counters).Key);

        var middle = await SetAsync(s.Player, hero.Id, 45);
        Assert.Equal([true, true, true, false], Of(middle).Thresholds.Select(t => t.Active));
        Assert.Contains(middle.Combat.Attacks, a => a.Name == "Garras de ejemplo");
        Assert.Contains(middle.Sheet.Resistances, r => (r.DamageType, r.Label) == ("bludgeoning", "Reserva de ejemplo (20+)"));
        Assert.Equal(10, middle.Sheet.Senses["blindsight"].Value);
        Assert.Equal(middle.Sheet.Speed, middle.Sheet.Speeds["climb"].Value);
        Assert.Equal(1, middle.Sheet.AttacksPerAction);

        var top = await SetAsync(s.Dm, hero.Id, 60);
        Assert.Equal([false, true, true, true], Of(top).Thresholds.Select(t => t.Active));
        Assert.DoesNotContain(top.Combat.Attacks, a => a.Name == "Garras de ejemplo");
        Assert.Equal((3, "Aspecto de ejemplo (level 3)"), (top.Sheet.AttacksPerAction, top.Sheet.AttacksPerActionSource));
    }

    [Theory]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[],"thresholds":[{"at":1}]}]""", "counters[0].sources")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"},{"on":"DamageTaken"}],"thresholds":[{"at":1}]}]""", "counters[0].sources[1].on")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"damageTaken"}],"thresholds":[{"at":1}]}]""", "counters[0].sources[0].on")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","max":"1d6","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":1}]}]""", "counters[0].max")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","max":"1000","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":1}]}]""", "counters[0].max")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"}],"thresholds":[]}]""", "counters[0].thresholds")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":20},{"at":10}]}]""", "counters[0].thresholds[1].at")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":20,"until":20}]}]""", "counters[0].thresholds[0].until")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"}],"reset":{"idleRounds":0},"thresholds":[{"at":1}]}]""", "counters[0].reset.idleRounds")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"}],"reset":{"on":["Custom"]},"thresholds":[{"at":1}]}]""", "counters[0].reset.on[0]")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":1,"naturalWeapons":[{"name":"G","damageType":"slashing"}]}]}]""", "counters[0].thresholds[0].naturalWeapons[0].damage")]
    [InlineData("""[{"key":"rabia-ejemplo-reserva","name":"R","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":1}]},{"key":"rabia-ejemplo-reserva","name":"S","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":1}]}]""", "counters[1].key")]
    public async Task Invalid_counters_are_reported_with_their_path(string counters, string path)
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsync(PacksUrl, Content(PackJson(counters)));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains($"{Feature}.{path}", await response.Content.ReadAsStringAsync());
    }

    [Theory]
    [InlineData("""[{"counter":"otro-ejemplo","on":"DamagePrevented"}]""", Modifiers, Panel, "levels[0].features[1].counterSources[0].counter")]
    [InlineData(Sources, """[{"kind":"AttacksPerAction","value":3,"condition":{"counter":{"key":"otro-ejemplo","min":51}}}]""", Panel, "levels[0].features[0].modifiers[0].condition")]
    [InlineData(Sources, Modifiers, """[{"id":"aullido","kind":"action","label":"A","effects":[{"kind":"counter","key":"otro-ejemplo","add":"2d6"}]}]""", "Unknown counter otro-ejemplo")]
    [InlineData(Sources, Modifiers, """[{"id":"aullido","kind":"action","label":"A","effects":[{"kind":"counter","key":"rabia-ejemplo-reserva"}]}]""", "effects[0].add")]
    public async Task Counter_references_must_exist(string sources, string modifiers, string panel, string expected)
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsync(PacksUrl, Content(PackJson(sources: sources, modifiers: modifiers, panel: panel)));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains(expected, await response.Content.ReadAsStringAsync());
    }
}
