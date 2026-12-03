using System.Globalization;
using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ContentPackStartingEquipmentTests
{
    [Fact]
    public async Task Pack_text_is_stored_without_a_language_and_rendered_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = new
        {
            formatVersion = 1,
            id = "equipo-idioma",
            name = "Equipo idioma",
            version = "1",
            feats = new object[] { new { index = "equipo-idioma-fuerte", name = "Fuerte", prerequisitesText = "Prerrequisito: Fuerza 13" } },
            backgrounds = new object[]
            {
                new
                {
                    index = "equipo-idioma-viajero",
                    name = "Viajero",
                    startingEquipmentText = "Un arma",
                    startingEquipment = new
                    {
                        choices = new object[]
                        {
                            new
                            {
                                options = new object[]
                                {
                                    new { label = "Mace", items = new[] { new { item = "mace" } } },
                                    new { label = "Two daggers", items = new[] { new { item = "dagger", quantity = 2 } } },
                                },
                            },
                        },
                    },
                },
            },
        };

        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());

        using (var scope = factory.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
            var background = await db.Set<BackgroundDefinition>().SingleAsync(b => b.Index == "equipo-idioma-viajero");
            Assert.Equal("", Assert.Single(background.StartingEquipment!.Choices).Description);
            Assert.Equal("Fuerza 13", (await db.Set<OptionDefinition>().SingleAsync(o => o.Index == "equipo-idioma-fuerte")).PrerequisitesText);
        }

        var client = (await factory.CreateSignedInUserAsync()).Client;
        Assert.Equal("Mace or Two daggers", await ChoiceDescriptionAsync(client, null));
        Assert.Equal("Mace o Two daggers", await ChoiceDescriptionAsync(client, "es"));
    }

    [Fact]
    public void Generated_level_choice_notes_are_rendered_in_the_current_language()
    {
        var asi = new LevelChoiceRule { Id = "x:4:asi", ClassIndex = "x", Level = 4, Key = "asi", Name = "ASI", Kind = LevelChoiceKind.AsiOrFeat, Choose = 1 };
        var written = new LevelChoiceRule { Id = "x:3:subclass", ClassIndex = "x", Level = 3, Key = "subclass", Name = "Path", Kind = LevelChoiceKind.Subclass, Note = "Pack text." };
        var previous = CultureInfo.CurrentUICulture;
        try
        {
            CultureInfo.CurrentUICulture = CultureInfo.GetCultureInfo("en");
            Assert.StartsWith("+2 to one ability", GeneratedChoiceNotes.Resolve(asi), StringComparison.Ordinal);
            CultureInfo.CurrentUICulture = CultureInfo.GetCultureInfo("es");
            Assert.StartsWith("+2 a una característica", GeneratedChoiceNotes.Resolve(asi), StringComparison.Ordinal);
            Assert.Equal("Pack text.", GeneratedChoiceNotes.Resolve(written));
        }
        finally
        {
            CultureInfo.CurrentUICulture = previous;
        }
    }

    private static async Task<string> ChoiceDescriptionAsync(HttpClient client, string? language)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, "/api/v1/systems/dnd5e/catalog/backgrounds");
        if (language is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", language);
        }

        var response = await client.SendAsync(request);
        var backgrounds = await response.Content.ReadFromJsonAsync<List<BackgroundDto>>();
        return Assert.Single(Assert.Single(backgrounds!, b => b.Index == "equipo-idioma-viajero").StartingEquipment!.Choices).Description;
    }
}
