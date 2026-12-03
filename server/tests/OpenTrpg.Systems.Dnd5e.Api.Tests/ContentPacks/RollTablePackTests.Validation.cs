using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class RollTablePackTests
{
    [Fact]
    public async Task Roll_tables_with_gaps_overlaps_or_bad_references_are_rejected()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = new
        {
            formatVersion = 1,
            id = "oleada-mala",
            name = "Oleada mala",
            version = "1",
            rollTables = new object[]
            {
                new { key = "hueco", name = "Hueco", dice = "d10", entries = new object[] { new { from = 1, to = 4, text = "a" }, new { from = 6, to = 10, text = "b" } } },
                new { key = "solape", name = "Solape", dice = "d10", entries = new object[] { new { from = 1, to = 6, text = "a" }, new { from = 5, to = 10, text = "b" } } },
                new { key = "corta", name = "Corta", dice = "d6", entries = new object[] { new { from = 1, to = 5, text = "a" } } },
                new { key = "dado", name = "Dado", dice = "d7", entries = new object[] { new { from = 1, to = 7, text = "a" } } },
                new { key = "fuera", name = "Fuera", dice = "d4", entries = new object[] { new { from = 1, to = 5, text = "a" } } },
                new { key = "sub", name = "Sub", dice = "d4", subclassIndex = "no-existe", entries = new object[] { new { from = 1, to = 4, text = "a" } } },
                new { key = "clase", name = "Clase", dice = "d4", classIndex = "wizard", subclassIndex = "draconic", entries = new object[] { new { from = 1, to = 4, text = "a" } } },
                new { key = "hueco", name = "Repetida", dice = "d4", entries = new object[] { new { from = 1, to = 4, text = "a" } } },
            },
        };

        var errors = await ErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.StartsWith("rollTables[0].entries:", StringComparison.Ordinal) && e.Contains("5", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("rollTables[1].entries[1]:", StringComparison.Ordinal) && e.Contains("overlaps", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("rollTables[2].entries:", StringComparison.Ordinal) && e.Contains("6", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("rollTables[3].dice:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("rollTables[4].entries[0].to:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("rollTables[5].subclassIndex:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("rollTables[6].subclassIndex:", StringComparison.Ordinal) && e.Contains("sorcerer", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("rollTables[7].key:", StringComparison.Ordinal));
    }

    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string RollTablesUrl = "/api/v1/systems/dnd5e/catalog/roll-tables";

    private static async Task<List<string>> ErrorsAsync(HttpClient admin, object pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static StringContent Json(object value) => new(JsonSerializer.Serialize(value), Encoding.UTF8, "application/json");
}
