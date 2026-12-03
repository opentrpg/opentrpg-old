using System.Net;
using System.Text;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class PackValidatorMessagesTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string Head = """ "formatVersion": 1, "id": "sample-lamps", "name": "Sample Lamps", "version": "1", """;

    [Fact]
    public async Task An_unknown_property_inside_a_table_entry_is_reported_at_its_full_path()
    {
        var errors = await ValidateAsync($$"""
            { {{Head}} "backgrounds": [ { "index": "sample-lamps-lamp-keeper", "name": "Lamp Keeper",
              "personality": { "ideals": [ "Thrift.", { "text": "Light.", "alignment": "Good" } ] } } ] }
            """);

        Assert.Equal(["backgrounds[0].personality.ideals[1].alignment: Unknown property (check the name)."], errors);
    }

    [Fact]
    public async Task An_unknown_property_nested_inside_a_trait_keeps_the_trait_path()
    {
        var errors = await ValidateAsync($$"""
            { {{Head}} "races": [ { "index": "sample-lamps-wickfolk", "name": "Wickfolk", "speed": 30, "size": "Small",
              "traits": [ { "index": "sample-lamps-glow", "name": "Glow", "description": ["Text."],
                "localized": { "es": { "name": "Brillo", "glow": "x" } } } ] } ] }
            """);

        Assert.Equal(["races[0].traits[0].localized.es.glow: Unknown property (check the name)."], errors);
    }

    [Fact]
    public async Task A_subclass_beasts_row_merged_into_the_class_row_gives_only_the_values_it_changes()
    {
        var pack = BeastsSubclass("wild-shape-forms");
        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync("/api/v1/admin/content-packs", new StringContent(pack, Encoding.UTF8, "application/json"));

        Assert.Empty(await ValidateAsync(pack));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task A_subclass_beasts_row_of_its_own_still_requires_every_beast_value()
    {
        var errors = await ValidateAsync(BeastsSubclass("sample-lamps-lamp-forms"));

        Assert.Equal(
            ["classes[0].subclasses[0].panel[0].values.fly: Required field.", "classes[0].subclasses[0].panel[0].values.swim: Required field."],
            errors.Order(StringComparer.Ordinal));
    }

    [Theory]
    [InlineData("\"spellPreparation\": \"prepared\"", "classes[0].multiclassSpellcasting: Required field.")]
    [InlineData("\"multiclassSpellcasting\": \"full\"", "classes[0].spellPreparation: Required field.")]
    public async Task A_caster_class_missing_a_spellcasting_field_gets_only_that_error(string field, string error)
    {
        var levels = string.Join(", ", Enumerable.Range(2, 19).Select(l => $$"""{ "level": {{l}} }"""));
        var errors = await ValidateAsync($$"""
            { {{Head}} "classes": [ { "index": "sample-lamps-lamplighter", "name": "Lamplighter", "hitDie": 8,
              "multiclassing": {}, "spellcastingAbility": "wis", {{field}},
              "levels": [ { "level": 1, "cantripsKnown": 2 }, {{levels}} ] } ] }
            """);

        Assert.Equal([error], errors);
    }

    [Fact]
    public async Task A_panel_value_with_an_unknown_formula_name_gets_only_the_formula_error()
    {
        var errors = await ValidateAsync($$"""
            { {{Head}} "classes": [ { "extends": "wizard", "subclasses": [ {
              "index": "sample-lamps-lamp-school", "name": "Lamp School",
              "panel": [ { "id": "sample-lamps-glow-dc", "kind": "note", "text": "Glow DC",
                "values": { "dc": "8+proficiencyBonus+mod:wis" }, "labels": { "dc": "DC" } } ] } ] } ] }
            """);

        Assert.Equal("classes[0].subclasses[0].panel[0].values.dc:", Assert.Single(errors).Split(' ')[0]);
    }

    [Fact]
    public async Task A_beasts_value_with_an_unknown_formula_name_gets_only_the_formula_error()
    {
        var errors = await ValidateAsync(BeastsSubclass("sample-lamps-lamp-forms").Replace(
            "\"max-cr\": { \"byLevel\": { \"2\": \"1\", \"6\": \"2\" } }",
            "\"max-cr\": \"proficiencyBonus\", \"swim\": \"1\", \"fly\": \"1\"",
            StringComparison.Ordinal).Replace(
            "\"max-cr\": \"Highest challenge rating\"",
            "\"max-cr\": \"Highest challenge rating\", \"swim\": \"Swim\", \"fly\": \"Fly\"",
            StringComparison.Ordinal));

        Assert.Equal("classes[0].subclasses[0].panel[0].values.max-cr:", Assert.Single(errors).Split(' ')[0]);
    }

    private static string BeastsSubclass(string rowId) => $$"""
        { {{Head}} "classes": [ { "extends": "druid", "subclasses": [ {
          "index": "sample-lamps-circle-of-lamps", "name": "Circle of Lamps",
          "panel": [ { "id": "{{rowId}}", "kind": "list", "source": "beasts",
            "values": { "max-cr": { "byLevel": { "2": "1", "6": "2" } } },
            "labels": { "max-cr": "Highest challenge rating" } } ] } ] } ] }
        """;

    private static async Task<IReadOnlyList<string>> ValidateAsync(string json) =>
        await (await StandalonePackValidator.CreateAsync()).AddAsync(new MemoryStream(Encoding.UTF8.GetBytes(json)));
}
