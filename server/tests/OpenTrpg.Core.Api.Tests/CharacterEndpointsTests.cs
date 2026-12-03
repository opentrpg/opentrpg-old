using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

[Collection(CatalogCollection.Name)]
public partial class CharacterEndpointsTests(CatalogApiFactory factory)
{
    private static readonly object Wizard5 = new
    {
        classes = new[] { new { classIndex = "wizard", level = 5 } },
        baseAbilities = new { str = 8, dex = 14, con = 12, @int = 18, wis = 10, cha = 10 },
        applyRacialBonuses = false,
    };

    [Fact]
    public async Task Member_creates_own_draft_with_default_scores()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "  Aria  " });

        Assert.Equal("Aria", character.Name);
        Assert.Equal("Draft", character.Status);
        Assert.Equal(s.Player.Id, character.OwnerUserId);
        Assert.Equal("Player User", character.OwnerDisplayName);
        Assert.All(new[] { character.BaseStr, character.BaseDex, character.BaseCon, character.BaseInt, character.BaseWis, character.BaseCha }, v => Assert.Equal(10, v));
        Assert.Equal(0, character.Sheet.Abilities["str"].Modifier);
        Assert.Empty(character.PendingChangeRequests);
    }

    [Fact]
    public async Task Outsider_cannot_create_or_list_characters()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var create = await s.Outsider.Client.PostAsJsonAsync(CharactersUrl(s.CampaignId), new { name = "Intruso" });
        var list = await s.Outsider.Client.GetAsync(CharactersUrl(s.CampaignId));

        Assert.Equal(HttpStatusCode.NotFound, create.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, list.StatusCode);
    }

    [Fact]
    public async Task Create_requires_a_name()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var response = await s.Player.Client.PostAsJsonAsync(CharactersUrl(s.CampaignId), new { name = " " });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.True((await response.ReadProblemAsync()).HasFieldError("name"));
    }

    [Fact]
    public async Task Owner_user_id_absent_makes_the_player_the_owner()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Propio" });

        Assert.Equal(s.Player.Id, character.OwnerUserId);
    }

    [Theory]
    [InlineData(CampaignScenario.DmRole, false)]
    [InlineData(CampaignScenario.DmRole, true)]
    [InlineData(CampaignScenario.OwnerRole, false)]
    [InlineData(CampaignScenario.OwnerRole, true)]
    public async Task Dm_cannot_own_a_character(string role, bool explicitSelf)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var actor = s.As(role);

        object body = explicitSelf ? new { name = "Propio", ownerUserId = actor.Id } : new { name = "Propio" };
        var response = await actor.Client.PostAsJsonAsync(CharactersUrl(s.CampaignId), body);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("ownerUserId"));
        Assert.Equal(
            "A DM has no characters of their own: create an NPC or assign it to a player.",
            problem.GetProperty("errors").GetProperty("ownerUserId")[0].GetString());
        Assert.Empty(await ListAsync(s.Dm, s.CampaignId));
    }

    [Theory]
    [InlineData(CampaignScenario.DmRole, CampaignScenario.OwnerRole)]
    [InlineData(CampaignScenario.OwnerRole, CampaignScenario.DmRole)]
    public async Task Dm_cannot_create_a_character_for_another_dm(string actorRole, string ownerRole)
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var response = await s.As(actorRole).Client.PostAsJsonAsync(
            CharactersUrl(s.CampaignId), new { name = "Ajeno", ownerUserId = s.As(ownerRole).Id });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("ownerUserId"));
        Assert.Equal(
            "The owner must be a player of the campaign.",
            problem.GetProperty("errors").GetProperty("ownerUserId")[0].GetString());
        Assert.Empty(await ListAsync(s.Dm, s.CampaignId));
    }

    [Fact]
    public async Task Dm_creates_a_character_for_another_member()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var character = await CreateAsync(s.Dm, s.CampaignId, new { name = "Para el jugador", ownerUserId = s.Player.Id });

        Assert.Equal(s.Player.Id, character.OwnerUserId);
        var detail = await s.Player.Client.GetAsync(CharacterUrl(character.Id));
        Assert.Equal(HttpStatusCode.OK, detail.StatusCode);
    }

    [Fact]
    public async Task Dm_cannot_assign_a_character_to_a_non_member()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var response = await s.Dm.Client.PostAsJsonAsync(CharactersUrl(s.CampaignId), new { name = "Ajeno", ownerUserId = s.Outsider.Id });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.True((await response.ReadProblemAsync()).HasFieldError("ownerUserId"));
    }

    [Fact]
    public async Task Explicit_null_owner_creates_an_npc_only_the_dm_sees_in_full()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var npc = await CreateAsync(s.Dm, s.CampaignId, new { name = "Tabernero", ownerUserId = (Guid?)null });

        Assert.Null(npc.OwnerUserId);
        Assert.Null(npc.OwnerDisplayName);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.GetAsync(CharacterUrl(npc.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Owner.Client.GetAsync(CharacterUrl(npc.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.GetAsync(CharacterUrl(npc.Id))).StatusCode);

        var summary = Assert.Single(await ListAsync(s.Player, s.CampaignId), c => c.Id == npc.Id);
        Assert.Null(summary.HitPointsCurrent);
        Assert.Null(summary.HitPointsMax);
    }

    [Fact]
    public async Task Player_cannot_create_an_npc_or_a_character_for_someone_else()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var npc = await s.Player.Client.PostAsJsonAsync(CharactersUrl(s.CampaignId), new { name = "PNJ", ownerUserId = (Guid?)null });
        var other = await s.Player.Client.PostAsJsonAsync(CharactersUrl(s.CampaignId), new { name = "Otro", ownerUserId = s.Dm.Id });
        var self = await s.Player.Client.PostAsJsonAsync(CharactersUrl(s.CampaignId), new { name = "Yo", ownerUserId = s.Player.Id });

        Assert.Equal(HttpStatusCode.Forbidden, npc.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, other.StatusCode);
        Assert.Equal(HttpStatusCode.Created, self.StatusCode);
    }
}
