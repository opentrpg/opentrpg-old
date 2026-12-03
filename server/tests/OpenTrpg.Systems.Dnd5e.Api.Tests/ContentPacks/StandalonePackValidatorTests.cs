using System.Net;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using Json.Schema;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class StandalonePackValidatorTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    public const string BasePack = """
        { "formatVersion": 1, "id": "faro-base", "name": "Faro base", "version": "1",
          "optionSets": [ { "setId": "faro-base-trucos", "name": "Trucos del faro",
            "options": [ { "index": "faro-base-truco", "name": "Destello", "description": ["Un destello breve."] } ] } ] }
        """;

    public const string ExtraPack = """
        { "formatVersion": 1, "id": "faro-extra", "name": "Faro extra", "version": "1", "requires": ["faro-base"],
          "optionSets": [ { "setId": "faro-base-trucos",
            "options": [ { "index": "faro-extra-truco", "name": "Sombra", "description": ["Una sombra breve."] } ] } ] }
        """;

    public const string InvalidPack = """
        { "formatVersion": 1, "id": "faro-roto", "name": "Faro roto", "version": "1", "releasedOn": "ayer",
          "classes": [ { "extends": "artificer" } ],
          "spells": [ { "index": "faro-roto-luz", "name": "", "level": 12, "school": "pyromancy", "castingTime": "1 action",
            "range": "Self", "duration": "1 minute", "classes": ["fighter"] } ],
          "conditions": [ { "index": "faro-roto-ciego", "name": "Ciego", "provenance": { "page": "" , "book": "Libro\nroto" } } ],
          "feats": [ { "index": "faro-roto-paso", "name": "Paso", "description": ["Un paso breve."], "modifiers": [
            { "kind": "SpeedBonus", "value": 5, "condition": { "state": "faro-roto-sin-estado" } },
            { "kind": "SpeedBonus", "value": 5, "condition": { "any": [ { "state": "raging" }, { "hasCondition": "faro-roto-ciego" } ] } } ] } ] }
        """;

    [Fact]
    public void The_committed_schema_matches_the_pack_models()
    {
        var committed = File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "Fixtures", "content-pack.schema.json"));

        Assert.True(
            committed == StandalonePackSchema.Generate(),
            "docs/content-pack.schema.json is stale: run 'dotnet run --project tools/PackValidator -- --schema ../docs/content-pack.schema.json' from server/.");
    }

    [Fact]
    public async Task The_srd_base_pack_and_the_test_packs_follow_the_schema()
    {
        var schema = JsonSchema.FromText(StandalonePackSchema.Generate());
        await using var srd = SrdBasePack.Open();
        var packs = new List<JsonNode>
        {
            (await JsonNode.ParseAsync(srd))!,
            ProvenancePackTests.Pack(),
            JsonNode.Parse(BasePack)!,
            JsonNode.Parse(ExtraPack)!,
        };
        packs.AddRange(new[] { "content-pack-example.json", "content-pack-option-sets-example.json", "content-pack-full-example.json" }
            .Select(name => JsonNode.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "Fixtures", name)))!));

        foreach (var pack in packs)
        {
            Assert.True(Evaluate(schema, pack), $"{pack["id"]} does not follow the schema.");
        }

        var older = JsonNode.Parse(BasePack)!;
        older["formatVersion"] = 3;
        Assert.False(Evaluate(schema, older));
        var unknown = JsonNode.Parse(BasePack)!;
        unknown["provenance"] = new JsonObject { ["book"] = "Raíz" };
        Assert.False(Evaluate(schema, unknown));
    }

    [Fact]
    public async Task Required_packs_are_validated_first_and_reached_by_the_pack()
    {
        var alone = await (await StandalonePackValidator.CreateAsync()).AddAsync(Stream(ExtraPack));
        Assert.Contains(alone, e => e.StartsWith("requires[0]: ", StringComparison.Ordinal));

        var validator = await StandalonePackValidator.CreateAsync();
        Assert.Empty(await validator.AddAsync(Stream(BasePack)));
        Assert.Empty(await validator.AddAsync(Stream(ExtraPack)));
    }

    [Fact]
    public async Task The_standalone_validator_reports_the_same_errors_as_the_import()
    {
        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync("/api/v1/admin/content-packs", new StringContent(InvalidPack, Encoding.UTF8, "application/json"));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        var imported = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();

        var standalone = await (await StandalonePackValidator.CreateAsync()).AddAsync(Stream(InvalidPack));

        Assert.Equal(imported, standalone);
        Assert.Contains("releasedOn: Invalid date; use YYYY-MM-DD.", standalone);
        Assert.Contains("conditions[0].provenance.book: Must be a single line.", standalone);
        Assert.Contains(standalone, e => e.StartsWith("feats[0].modifiers[0].condition: The state 'faro-roto-sin-estado'", StringComparison.Ordinal));
        Assert.DoesNotContain(standalone, e => e.StartsWith("feats[0].modifiers[1]", StringComparison.Ordinal));
    }

    private static MemoryStream Stream(string json) => new(Encoding.UTF8.GetBytes(json));

    private static bool Evaluate(JsonSchema schema, JsonNode pack) =>
        schema.Evaluate(JsonDocument.Parse(pack.ToJsonString()).RootElement).IsValid;
}
