using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class OriginAndRestRollPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private static readonly object Pack = new
    {
        formatVersion = 1,
        id = "augurios-ejemplo",
        name = "Augurios de Ejemplo",
        version = "1.0.0",
        optionSets = new[]
        {
            new
            {
                setId = "feats",
                options = new[]
                {
                    new
                    {
                        index = "augurios-ejemplo-presagio",
                        name = "Presagio de ejemplo",
                        description = new[] { "Texto de ejemplo: tras un descanso largo tiras dos d20 y guardas los resultados." },
                        resource = new
                        {
                            key = "augurios-ejemplo-dados",
                            name = "Dados de augurio",
                            max = 2,
                            recharge = "LongRest",
                            rollOnRest = new { dice = "d20", count = 2, rest = "long" },
                        },
                    },
                },
            },
        },
        races = new[]
        {
            new
            {
                index = "augurios-ejemplo-viajero",
                name = "Viajero de ejemplo",
                speed = 30,
                size = "Medium",
                languages = new[] { "Common" },
                resistances = new[] { "cold" },
                choices = new
                {
                    abilityBonuses = new { choose = 2, amount = 1 },
                    skills = new[] { new { key = "libre", choose = 1 } },
                    feats = new { choose = 1 },
                },
            },
        },
        backgrounds = new[]
        {
            new
            {
                index = "augurios-ejemplo-vigia",
                name = "Vigía de ejemplo",
                choices = new
                {
                    skills = new object[] { new { key = "base", @fixed = new[] { "perception" } } },
                    tools = new object[] { new { key = "base", label = "Instrumentos de vigía", choose = 1, from = new[] { "navigators-tools", "cartographers-tools" } } },
                },
            },
            new
            {
                index = "augurios-ejemplo-cartografo",
                name = "Cartógrafo de ejemplo",
                choices = new
                {
                    skills = new object[] { new { key = "base", @fixed = new[] { "survival" } } },
                    tools = new object[] { new { key = "base", @fixed = new[] { "navigators-tools", "cartographers-tools" } } },
                },
            },
        },
    };

    private static string Url(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/origin-choices";

    private static Task<HttpResponseMessage> RollAsync(SignedInUser actor, Guid characterId, Guid resourceId, params int[] values) =>
        actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/resources/{resourceId}/rolls", new { values });
}
