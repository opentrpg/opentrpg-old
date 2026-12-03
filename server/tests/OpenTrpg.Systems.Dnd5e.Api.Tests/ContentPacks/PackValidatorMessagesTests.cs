using System.Text;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class PackValidatorMessagesTests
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

    private static async Task<IReadOnlyList<string>> ValidateAsync(string json) =>
        await (await StandalonePackValidator.CreateAsync()).AddAsync(new MemoryStream(Encoding.UTF8.GetBytes(json)));
}
