using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ContentPackStartingEquipmentTests
{
    [Fact]
    public async Task ProficientOnly_is_only_allowed_with_a_category()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = new
        {
            formatVersion = 1,
            id = "equipo-competente-malo",
            name = "Equipo competente malo",
            version = "1",
            backgrounds = new object[]
            {
                new
                {
                    index = "equipo-competente-malo-juglar",
                    name = "Juglar de ejemplo",
                    startingEquipment = new
                    {
                        choices = new object[]
                        {
                            new { options = new object[] { new { label = "Una daga", items = new[] { new { item = "dagger" } }, proficientOnly = true } } },
                        },
                    },
                },
            },
        };

        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
        Assert.Contains(errors, e => e.StartsWith("backgrounds[0].startingEquipment.choices[0].options[0].proficientOnly:", StringComparison.Ordinal));
    }

    private const string PacksUrl = "/api/v1/admin/content-packs";

    private static StringContent Json(object value) => new(JsonSerializer.Serialize(value), Encoding.UTF8, "application/json");
}
