using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string PackFileName = "private-core.json";

    private static readonly string PackId = ReadPackId();

    private static readonly string[] Classes =
        ["barbarian", "bard", "cleric", "druid", "fighter", "monk", "paladin", "ranger", "rogue", "sorcerer", "warlock", "wizard"];

    [Fact]
    public async Task The_private_core_pack_imports_with_every_content_kind_and_its_choices_reach_the_wizard()
    {
        if (FindPack() is not { } path)
        {
            return;
        }

        var admin = await factory.CreateAdminClientAsync();
        var result = await ImportAsync(admin, path);
        await CatalogAsync(admin, result);

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);
        await FighterAsync(s);
        await ClericAsync(s);
        var version = Version.Parse(result.Version);

        if (version >= new Version(2, 3))
        {
            await KnightAsync(s);
        }

        if (version >= new Version(2, 4))
        {
            await ArchfeyAsync(admin);
        }

        if (version >= new Version(2, 5))
        {
            await MonkAndSageAsync(s);
        }

        if (version >= new Version(2, 6))
        {
            await RangerAsync(s);
        }

        if (version >= new Version(2, 7))
        {
            await TrinketsAsync(admin, result);
        }
    }
}
