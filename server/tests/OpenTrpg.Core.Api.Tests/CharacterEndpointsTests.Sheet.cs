using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Fact]
    public async Task Owner_edits_a_draft_directly()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Borrador" });

        var response = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new
        {
            name = "Nuevo nombre",
            raceIndex = "dwarf",
            classes = new[] { new { classIndex = "barbarian", level = 1 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 8, wis = 10, cha = 10 },
            proficiencies = new[] { new { type = "SavingThrow", key = "str", expertise = false } },
            overrides = new[] { new { field = "speed", value = 35, note = "Botas" } },
            money = 1500,
        });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var detail = (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal("Nuevo nombre", detail.Name);
        Assert.Equal("dwarf", detail.RaceIndex);
        Assert.Equal("Dwarf", detail.RaceName);
        Assert.Equal(16, detail.Sheet.Abilities["con"].Score);
        Assert.Equal(15, detail.Sheet.HitPointsMax);
        Assert.Equal(15, detail.HitPointsCurrent);
        Assert.Equal(5, detail.Sheet.SavingThrows["str"].Value);
        Assert.True(detail.Sheet.SavingThrows["str"].Proficient);
        Assert.Equal(35, detail.Sheet.Speed);
        Assert.Contains("speed", detail.Sheet.OverriddenFields);
        Assert.Equal(1500, detail.CopperPieces);
        var hitDice = Assert.Single(detail.Sheet.HitDice);
        Assert.Equal(12, hitDice.Die);
    }

    [Fact]
    public async Task Explicit_null_clears_the_race_and_absent_fields_do_not_change()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Sin raza" });
        await PatchSheetAsync(s.Player, character.Id, new { raceIndex = "dwarf", subraceIndex = "hill-dwarf", alignment = "Lawful Good" });

        var unchanged = await PatchSheetAsync(s.Player, character.Id, new { notes = "Notas" });
        Assert.Equal("dwarf", unchanged.RaceIndex);
        Assert.Equal("hill-dwarf", unchanged.SubraceIndex);
        Assert.Equal("Lawful Good", unchanged.Alignment);

        var cleared = await PatchSheetAsync(s.Player, character.Id, new { raceIndex = (string?)null, alignment = (string?)null });
        Assert.Null(cleared.RaceIndex);
        Assert.Null(cleared.SubraceIndex);
        Assert.Null(cleared.Alignment);
        Assert.Equal("Notas", cleared.Notes);
    }

    [Fact]
    public async Task Sheet_patch_is_validated()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Validado" });

        var scores = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { baseAbilities = new { str = 31, dex = 10, con = 10, @int = 10, wis = 10, cha = 0 } });
        var level = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { classes = new[] { new { classIndex = "wizard", level = 21 } } });
        var field = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { overrides = new[] { new { field = "luck", value = 1 } } });
        var type = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { proficiencies = new[] { new { type = "Magic", key = "x", expertise = false } } });
        var unknownClass = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { classes = new[] { new { classIndex = "gunslinger", level = 1 } } });
        var wrongSubrace = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { raceIndex = "elf", subraceIndex = "hill-dwarf" });

        Assert.True((await scores.ReadProblemAsync()).HasFieldError("baseAbilities.str"));
        Assert.Equal(HttpStatusCode.BadRequest, level.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, field.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, type.StatusCode);
        Assert.True((await unknownClass.ReadProblemAsync()).HasFieldError("classes"));
        Assert.True((await wrongSubrace.ReadProblemAsync()).HasFieldError("subraceIndex"));
    }

    [Fact]
    public async Task A_class_gets_no_spells_before_the_level_it_casts_from()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var paladin = await CreateAsync(s.Player, s.CampaignId, new { name = "Paladín" });
        var ranger = await CreateAsync(s.Player, s.CampaignId, new { name = "Explorador" });

        var early = await s.Player.Client.PatchAsJsonAsync(SheetUrl(paladin.Id), new
        {
            classes = new[] { new { classIndex = "paladin", level = 1 } },
            spells = new[] { new { spellIndex = "bless", classIndex = "paladin", isPrepared = true } },
        });
        await PatchSheetAsync(s.Player, ranger.Id, new { classes = new[] { new { classIndex = "ranger", level = 1 } } });
        var rangerEarly = await s.Player.Client.PatchAsJsonAsync(SheetUrl(ranger.Id), new { spells = new[] { new { spellIndex = "cure-wounds", classIndex = "ranger", isPrepared = true } } });
        var inTime = await PatchSheetAsync(s.Player, paladin.Id, new
        {
            classes = new[] { new { classIndex = "paladin", level = 2 } },
            spells = new[] { new { spellIndex = "bless", classIndex = "paladin", isPrepared = true } },
        });

        Assert.True((await early.ReadProblemAsync()).HasFieldError("spells"));
        Assert.Contains("Paladin casts spells from level 2, so at level 1", await early.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.True((await rangerEarly.ReadProblemAsync()).HasFieldError("spells"));
        Assert.Contains(inTime.Spells, sp => sp.SpellIndex == "bless");
    }

    [Fact]
    public async Task Edit_after_activation_needs_approval_and_the_dm_approval_applies_it()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Activo" });
        await ActivateAsync(s.Dm, character.Id);

        var response = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { name = "Renombrado", raceIndex = (string?)null, money = 50 });

        Assert.Equal(HttpStatusCode.Accepted, response.StatusCode);
        var request = (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal("EditSheet", request.Type);
        Assert.Equal("Pending", request.Status);
        Assert.Equal("Activo", request.CharacterName);
        Assert.Equal("Player User", request.RequestedByDisplayName);
        Assert.Equal("Renombrado", request.Payload.GetProperty("name").GetString());
        Assert.Equal(System.Text.Json.JsonValueKind.Null, request.Payload.GetProperty("raceIndex").ValueKind);
        Assert.False(request.Payload.TryGetProperty("notes", out _));

        var before = request.Before!.Value;
        Assert.Equal("Activo", before.GetProperty("name").GetString());
        Assert.Equal(System.Text.Json.JsonValueKind.Null, before.GetProperty("raceIndex").ValueKind);
        Assert.Equal(0, before.GetProperty("money").GetInt32());
        Assert.False(before.TryGetProperty("notes", out _));
        Assert.False(before.TryGetProperty("baseAbilities", out _));

        var pending = await GetDetailAsync(s.Player, character.Id);
        Assert.Equal("Activo", pending.Name);
        Assert.Single(pending.PendingChangeRequests);

        var approved = await ApproveAsync(s.Dm, request.Id);
        Assert.Equal("Approved", approved.Status);
        Assert.Equal("Dm User", approved.ResolvedByDisplayName);
        Assert.NotNull(approved.ResolvedAt);

        var after = await GetDetailAsync(s.Player, character.Id);
        Assert.Equal("Renombrado", after.Name);
        Assert.Equal(50, after.CopperPieces);
        Assert.Empty(after.PendingChangeRequests);
    }

    [Fact]
    public async Task Dm_edits_an_active_character_directly()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Activo" });
        await ActivateAsync(s.Dm, character.Id);

        var response = await s.Dm.Client.PatchAsJsonAsync(SheetUrl(character.Id), new { name = "Cambiado por el DM" });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Player_who_is_not_dm_cannot_approve()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Pidiendo" });
        await ReadyAsync(s.Player, character.Id);
        var request = await SubmitAsync(s.Player, character.Id);

        var response = await s.Player.Client.PostAsJsonAsync($"/api/v1/change-requests/{request.Id}/approve", new { comment = "yo mismo" });
        var reject = await s.Player.Client.PostAsJsonAsync($"/api/v1/change-requests/{request.Id}/reject", new { comment = "no" });

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, reject.StatusCode);
    }
}
