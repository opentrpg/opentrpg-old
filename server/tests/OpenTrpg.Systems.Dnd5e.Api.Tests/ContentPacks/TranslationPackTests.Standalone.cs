using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using Json.Schema;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class TranslationPackTests
{
    [Fact]
    public async Task The_standalone_validator_and_the_schema_check_translation_packs()
    {
        var validator = await StandalonePackValidator.CreateAsync();
        Assert.Empty(await validator.AddAsync(Stream(TranslationPack.Srd())));
        var unknown = TranslationPack.Srd();
        unknown["translations"]!["spells"]!["nidus-nope"] = new JsonObject { ["name"] = "X" };
        Assert.Contains(await validator.AddAsync(Stream(unknown)), e => e.StartsWith("translations.spells.nidus-nope:", StringComparison.Ordinal));

        var schema = JsonSchema.FromText(StandalonePackSchema.Generate());
        Assert.True(Evaluate(schema, TranslationPack.Nested()));
        var mixed = TranslationPack.Nested();
        mixed["spells"] = new JsonArray();
        Assert.False(Evaluate(schema, mixed));
        var content = LocalizedNestedPack.Build();
        content["translates"] = new JsonArray("srd");
        Assert.False(Evaluate(schema, content));
    }

    private static MemoryStream Stream(JsonNode pack) => new(Encoding.UTF8.GetBytes(pack.ToJsonString()));

    private static bool Evaluate(JsonSchema schema, JsonNode pack) =>
        schema.Evaluate(JsonDocument.Parse(pack.ToJsonString()).RootElement).IsValid;
}
