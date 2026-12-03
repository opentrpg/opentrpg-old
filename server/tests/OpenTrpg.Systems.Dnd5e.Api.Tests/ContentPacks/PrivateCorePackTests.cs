using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";
    private const string PackFileName = "private-core.json";

    private static readonly Dictionary<string, int> SrdSubclassLevels = new(StringComparer.Ordinal)
    {
        ["barbarian"] = 3, ["bard"] = 3, ["cleric"] = 1, ["druid"] = 2, ["fighter"] = 3, ["monk"] = 3,
        ["paladin"] = 3, ["ranger"] = 3, ["rogue"] = 3, ["sorcerer"] = 1, ["warlock"] = 1, ["wizard"] = 2,
    };

    private JsonObject _pack = [];

    private string PackId => Str(_pack, "id") ?? string.Empty;

    [Fact]
    public async Task The_private_core_pack_imports_with_every_content_kind_and_its_choices_reach_the_wizard()
    {
        if (FindPack() is not { } path)
        {
            return;
        }

        _pack = ReadPack(path);
        var admin = await factory.CreateAdminClientAsync();
        var result = await ImportAsync(admin, path);
        await SubclassesAsync(admin);
        await OriginsAsync(admin);
        await BackgroundAsync(admin);
        await SpellAsync(admin);
        await ExpandedListAsync(admin);
        await TrinketsAsync(admin, result);

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);
        await OptionSetChoiceAsync(s);
        await OptionCostAsync(s);
        await FeatsAsync(s);
        await GrantedSpellsAsync(s);
        await SubclassCastingAsync(s);
        await EarlySubclassChoiceAsync(s);
        await CompanionAsync(s);
    }
}
