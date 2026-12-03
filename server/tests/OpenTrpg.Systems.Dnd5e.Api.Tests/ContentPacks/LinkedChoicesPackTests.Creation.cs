using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed partial class LinkedChoicesPackTests
{
    [Fact]
    public async Task First_class_choices_at_creation_carry_the_link_with_the_class_prefix()
    {
        var s = await ScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "wizard", level = 1 } },
            baseAbilities = Scores,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/origin-choices";

        var plan = (await s.Player.Client.GetFromJsonAsync<OriginChoicesDto>(url))!;
        var style = Assert.Single(plan.Choices, c => c.Key == $"class.{Guild("estilo")}");
        Assert.Equal(($"class.{Guild("escuela")}", "within"), (style.LinkedTo!.ChoiceKey, style.LinkedTo.Rule));
        Assert.Equal(I("escuela-marea"), Assert.Single(style.Options, o => o.Index == I("estilo-ola")).Parent);

        var guild = new { key = "class.gremio", selected = new[] { I("gremio-marea") } };
        var school = new { key = $"class.{Guild("escuela")}", selected = new[] { I("escuela-ceniza") } };
        var outside = await s.Player.Client.PutAsJsonAsync(url, new { choices = new object[] { guild, school, new { key = style.Key, selected = new[] { I("estilo-ola") } } } });
        Assert.Equal(HttpStatusCode.BadRequest, outside.StatusCode);
        var saved = await s.Player.Client.PutAsJsonAsync(url, new { choices = new object[] { guild, school, new { key = style.Key, selected = new[] { I("estilo-brasa") } } } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
    }
}
