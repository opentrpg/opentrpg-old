using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ReplacePolicyPackTests
{
    [Fact]
    public async Task A_short_rest_request_carries_the_on_rest_replacement_and_the_approval_applies_it()
    {
        var (s, hero) = await LevelTwoAsync();

        var choices = (await RestReplacementsAsync(s.Player, hero.Id, "Short")).Choices;
        var onRest = Assert.Single(choices);
        Assert.Equal(("senas-descanso", 0, 0, "onRest", "short", 2), (onRest.Key, onRest.Choose, onRest.Required, onRest.Replace?.Policy, onRest.Replace?.Rest, onRest.Replace?.Count));
        Assert.Equal([I("sena-c"), I("sena-e")], onRest.Known.Select(k => k.Index).Order());
        Assert.DoesNotContain(onRest.Options, o => o.Index == I("sena-c"));
        Assert.Empty((await RestReplacementsAsync(s.Player, hero.Id, "Long")).Choices);

        var url = $"{ItemTestHelpers.CharacterUrl(hero.Id)}/rest-requests";
        var wrongKey = await s.Player.Client.PostAsJsonAsync(url, new
        {
            kind = "short",
            replacements = new[] { new { key = "senas-nivel", selected = new[] { I("sena-d") }, replaced = new[] { I("sena-a") } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, wrongKey.StatusCode);
        var longRest = await s.Player.Client.PostAsJsonAsync(url, new
        {
            kind = "long",
            replacements = new[] { new { key = "senas-descanso", selected = new[] { I("sena-d") }, replaced = new[] { I("sena-c") } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, longRest.StatusCode);

        var tooMany = await s.Player.Client.PostAsJsonAsync(url, new
        {
            kind = "short",
            replacements = new[] { new { key = "senas-descanso", selected = new[] { I("sena-d"), I("sena-f"), I("sena-g") }, replaced = new[] { I("sena-c"), I("sena-e"), I("sena-a") } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);

        var created = await s.Player.Client.PostAsJsonAsync(url, new
        {
            kind = "short",
            replacements = new[] { new { key = "senas-descanso", selected = new[] { I("sena-d"), I("sena-f") }, replaced = new[] { I("sena-c"), I("sena-e") } } },
        });
        Assert.True(created.StatusCode == HttpStatusCode.Created, await created.Content.ReadAsStringAsync());
        using (var body = JsonDocument.Parse(await created.Content.ReadAsStringAsync()))
        {
            var replacement = Assert.Single(body.RootElement.GetProperty("replacements").EnumerateArray());
            Assert.Equal("senas-descanso", replacement.GetProperty("key").GetString());
            Assert.Equal(["Seña D", "Seña F"], replacement.GetProperty("selected").EnumerateArray().Select(e => e.GetProperty("name").GetString()));
            Assert.Equal(["Seña C", "Seña E"], replacement.GetProperty("replaced").EnumerateArray().Select(e => e.GetProperty("name").GetString()));
        }

        var pending = (await s.Player.GetCharacterAsync(hero.Id)).PendingRest!;
        Assert.Equal([I("sena-d"), I("sena-f")], Assert.Single(pending.Replacements).Selected.Select(i => i.Index));

        var requestId = JsonDocument.Parse(await created.Content.ReadAsStringAsync()).RootElement.GetProperty("id").GetGuid();
        var approved = await s.Dm.Client.PostAsync($"/api/v1/rest-requests/{requestId}/approve", null);
        Assert.True(approved.StatusCode == HttpStatusCode.OK, await approved.Content.ReadAsStringAsync());

        var rested = await s.Player.GetCharacterAsync(hero.Id);
        var replaced = Assert.Single(rested.Choices, c => c.Key == "senas-descanso" && c.Replaced.Count == 2);
        Assert.Equal(2, replaced.Level);
        var after = Assert.Single((await RestReplacementsAsync(s.Player, hero.Id, "Short")).Choices);
        Assert.Equal([I("sena-d"), I("sena-f")], after.Known.Select(k => k.Index).Order());
    }
}
