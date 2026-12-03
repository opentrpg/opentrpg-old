using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class TranslationPackTests
{
    public static TheoryData<string, string, string> Invalid => new()
    {
        { "spells", "[]", "spells: A translation pack has no content" },
        { "translates", "[\"nowhere\"]", "translates[0]:" },
        { "language", "\"en\"", "translates[0]: Pack 'nidus' is already written in this language" },
        { "kind", "\"Glossary\"", "kind: Use Content or Translation" },
        { "translations.monsters", "{ \"x\": { \"name\": \"X\" } }", "translations.monsters: Not a translatable type" },
        { "translations.classes.nidus-nope", "{ \"name\": \"X\" }", "translations.classes.nidus-nope: 'nidus-nope' is not in the translated packs" },
        { "translations.classes.nidus-keeper.resources", "{ \"nidus-nope\": { \"name\": \"X\" } }", "translations.classes.nidus-keeper.resources.nidus-nope: Not in the original element" },
        { "translations.classes.nidus-keeper.hitDie", "10", "translations.classes.nidus-keeper.hitDie: Not a text of this element" },
        { "translations.classes.nidus-keeper.name", "\"" + new string('a', 201) + "\"", "translations.classes.nidus-keeper.name: Cannot exceed 200" },
        { "translations.classes.nidus-keeper.description", "\"One\"", "translations.classes.nidus-keeper.description: Must be a list of texts" },
        { "translations.creatures.nidus-moth.senses", "{ \"tremorsense\": \"3 m\" }", "translations.creatures.nidus-moth.senses.tremorsense: Not a key of the original" },
    };

    [Theory]
    [MemberData(nameof(Invalid))]
    public async Task A_translation_pack_is_checked_against_its_targets(string path, string value, string error)
    {
        var admin = await ImportedAsync();
        var pack = TranslationPack.Nested();
        var parts = path.Split('.');
        var owner = pack;
        foreach (var part in parts[..^1])
        {
            owner = owner[part] as JsonObject ?? (JsonObject)(owner[part] = new JsonObject());
        }

        owner[parts[^1]] = JsonNode.Parse(value);
        Assert.Contains(await ImportErrorsAsync(admin, pack), e => e.StartsWith(error, StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_content_pack_cannot_carry_translation_fields()
    {
        var admin = await ImportedAsync();
        var pack = LocalizedNestedPack.Build();
        pack["id"] = "nidus-mixed";
        pack["translates"] = new JsonArray("srd");

        Assert.Contains(await ImportErrorsAsync(admin, pack), e => e.StartsWith("translates: Only translation packs", StringComparison.Ordinal));
    }
}
