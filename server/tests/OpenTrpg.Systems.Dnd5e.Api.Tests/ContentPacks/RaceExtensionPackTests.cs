using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class RaceExtensionPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class RaceExtensionPackTests(RaceExtensionPackApiFactory factory) : IClassFixture<RaceExtensionPackApiFactory>
{
    [Fact]
    public async Task A_pack_adds_a_subrace_with_speed_grants_and_racial_spells_to_an_srd_race_and_removes_it_on_uninstall()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync(PacksUrl, Json(Pack));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
        var result = (await import.Content.ReadFromJsonAsync<ContentPackImportResultDtoView>())!;
        Assert.Equal((1, 1, 1), (result.Counts["races"], result.Counts["subraces"], result.Counts["raceExtensions"]));

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();

        var dwarf = (await s.Player.Client.GetFromJsonAsync<RaceDetailDto>("/api/v1/systems/dnd5e/catalog/races/dwarf"))!;
        Assert.Equal("srd", dwarf.Source);
        var deepFolk = Assert.Single(dwarf.Subraces, r => r.Index == "folk-ejemplo-deep-folk");
        Assert.Equal((30, PackId), (deepFolk.Speed, deepFolk.Source));
        Assert.Contains(dwarf.Traits, t => t.Index == "folk-ejemplo-stone-memory");
        Assert.Contains("history", dwarf.Grants!.Skills);
        Assert.Contains("battleaxes", dwarf.Grants.Weapons);
        var races = (await s.Player.Client.GetFromJsonAsync<List<RaceSummaryDto>>("/api/v1/systems/dnd5e/catalog/races"))!;
        Assert.Contains("folk-ejemplo-deep-folk", races.Single(r => r.Index == "dwarf").SubraceIndexes);

        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Enana");
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet";
        var patch = await s.Player.Client.PatchAsJsonAsync(url, new
        {
            raceIndex = "dwarf",
            subraceIndex = "folk-ejemplo-deep-folk",
            classes = new[] { new { classIndex = "fighter", level = 2 } },
            baseAbilities = new { str = 15, dex = 10, con = 14, @int = 8, wis = 10, cha = 15 },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal(30, detail.Sheet.Speed);
        Assert.Equal(
            [("race", "Race", 25), ("subrace", "Deep Folk", 5)],
            detail.Sheet.Breakdowns["speed"].Parts.Select(p => (p.Source, p.Label, p.Value)));
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Weapon", Key: "battleaxes", Source: "Race" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Weapon", Key: "warpicks", Source: "Race" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "history", Source: "Race" });
        Assert.DoesNotContain(detail.Choices, c => c.Key.Contains(".grant.", StringComparison.Ordinal));

        Assert.Equal(["dancing-lights"], detail.Spells.Where(sp => sp.ClassIndex == "race").Select(sp => sp.SpellIndex));
        var racial = Assert.Single(detail.Sheet.Spellcasting, c => c.ClassIndex == "race");
        Assert.Equal(("cha", 13, 5, (int?)null), (racial.Ability, racial.SaveDc, racial.AttackBonus, racial.PreparedMax));
        Assert.DoesNotContain(detail.Resources, r => r.Key == "race.faerie-fire");

        await s.Player.Client.PatchAsJsonAsync(url, new { classes = new[] { new { classIndex = "fighter", level = 3 } } });
        detail = await s.Player.GetCharacterAsync(hero.Id);
        var faerieFire = Assert.Single(detail.Spells, sp => sp.SpellIndex == "faerie-fire");
        Assert.Equal(("race", true), (faerieFire.ClassIndex, faerieFire.AlwaysPrepared));
        Assert.DoesNotContain(detail.Spells, sp => sp.SpellIndex == "darkness");
        var uses = Assert.Single(detail.Resources, r => r.Key == "race.faerie-fire");
        Assert.Equal(("Faerie Fire", 1, "LongRest", true), (uses.Name, uses.Max, uses.Recharge, uses.IsAuto));

        Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"{PacksUrl}/{PackId}")).StatusCode);
        dwarf = (await s.Player.Client.GetFromJsonAsync<RaceDetailDto>("/api/v1/systems/dnd5e/catalog/races/dwarf"))!;
        Assert.DoesNotContain(dwarf.Subraces, r => r.Index == "folk-ejemplo-deep-folk");
        Assert.DoesNotContain(dwarf.Traits, t => t.Index == "folk-ejemplo-stone-memory");

        detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.True(detail.RaceCatalogMissing);
        await s.Player.Client.PatchAsJsonAsync(url, new { notes = "Tras desinstalar" });
        detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal(25, detail.Sheet.Speed);
        Assert.DoesNotContain(detail.Proficiencies, p => p.Key is "warpicks" or "history");
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Weapon", Key: "battleaxes", Source: "Race" });
        Assert.DoesNotContain(detail.Spells, sp => sp.ClassIndex == "race");
        Assert.DoesNotContain(detail.Sheet.Spellcasting, c => c.ClassIndex == "race");
        Assert.DoesNotContain(detail.Resources, r => r.Key == "race.faerie-fire");
    }

    [Fact]
    public async Task A_new_pack_race_applies_its_grants_and_changing_race_removes_them()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync(PacksUrl, Json(Pack));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();

        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Montañesa");
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet";
        await s.Player.Client.PatchAsJsonAsync(url, new { raceIndex = "folk-ejemplo-mountain-folk", classes = new[] { new { classIndex = "wizard", level = 1 } } });

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Armor", Key: "light-armor", Source: "Race" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "SavingThrow", Key: "con", Source: "Race" });

        await s.Player.Client.PatchAsJsonAsync(url, new { raceIndex = "elf", subraceIndex = "high-elf" });
        detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.DoesNotContain(detail.Proficiencies, p => p.Key == "light-armor");
        Assert.DoesNotContain(detail.Proficiencies, p => p is { Type: "SavingThrow", Key: "con" });

        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "perception", Source: "Race" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Weapon", Key: "longswords", Source: "Race" });
    }

    [Fact]
    public async Task Reimporting_the_srd_keeps_the_subraces_packs_add_to_its_races()
    {
        var admin = await factory.CreateAdminClientAsync();
        Assert.Equal(HttpStatusCode.Created, (await admin.PostAsync(PacksUrl, Json(Pack))).StatusCode);
        await factory.WithDbAsync(async db =>
            await db.ContentPacks.Where(x => x.Id == Dnd5eCatalogSources.Srd).ExecuteDeleteAsync());

        using (var scope = factory.Services.CreateScope())
        {
            Assert.True(await scope.ServiceProvider.GetRequiredService<IDnd5eCatalogSystem>().ImportBasePackAsync());
        }

        await factory.WithDbAsync(async db =>
        {
            Assert.True(await db.Set<SubraceDefinition>().AnyAsync(x => x.Index == "folk-ejemplo-deep-folk" && x.RaceIndex == "dwarf"));
            Assert.True(await db.Set<RaceExtensionDefinition>().AnyAsync(x => x.Source == PackId && x.RaceIndex == "dwarf"));
            Assert.Contains("battleaxes", (await db.Set<RaceDefinition>().SingleAsync(x => x.Index == "dwarf")).GrantsJson);
        });
    }
}
