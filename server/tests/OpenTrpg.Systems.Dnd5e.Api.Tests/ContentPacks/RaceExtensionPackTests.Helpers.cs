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

public partial class RaceExtensionPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string PackId = "folk-ejemplo";

    private static readonly object Pack = new
    {
        formatVersion = 1,
        id = PackId,
        name = "Pueblos de ejemplo",
        version = "1.0.0",
        races = new object[]
        {
            new
            {
                extends = "dwarf",
                traits = new[] { new { index = "folk-ejemplo-stone-memory", name = "Stone Memory", description = new[] { "Texto de ejemplo." } } },
                grants = new { skills = new[] { "history" } },
                subraces = new[]
                {
                    new
                    {
                        index = "folk-ejemplo-deep-folk",
                        name = "Deep Folk",
                        description = "Texto de ejemplo.",
                        speed = 30,
                        abilityBonuses = new[] { new { ability = "cha", bonus = 1 } },
                        grants = new
                        {
                            weapons = new[] { "warpicks" },
                            cantrips = new[] { "dancing-lights" },
                            spells = new object[]
                            {
                                new { index = "faerie-fire", minLevel = 3, uses = new { max = 1, recharge = "LongRest" } },
                                new { index = "darkness", minLevel = 5, uses = new { max = 1, recharge = "LongRest" } },
                            },
                            spellcastingAbility = "cha",
                        },
                    },
                },
            },
            new
            {
                index = "folk-ejemplo-mountain-folk",
                name = "Mountain Folk",
                speed = 25,
                size = "Medium",
                grants = new { armor = new[] { "light-armor" }, savingThrows = new[] { "con" } },
            },
        },
    };

    private static StringContent Json(object value) => new(JsonSerializer.Serialize(value), Encoding.UTF8, "application/json");

    private static async Task<List<string>> ReadErrorsAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        return problem.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private sealed record ContentPackImportResultDtoView(string Id, Dictionary<string, int> Counts);
}
