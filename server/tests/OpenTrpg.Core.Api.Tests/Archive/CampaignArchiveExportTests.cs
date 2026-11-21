using System.Net;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests.Content;

namespace OpenTrpg.Core.Api.Tests.Archive;

/// <summary>Phase 39B: who can export a campaign and what the archive never carries.</summary>
public class CampaignArchiveExportTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Theory]
    [InlineData(CampaignScenario.OwnerRole, HttpStatusCode.OK)]
    [InlineData(CampaignScenario.DmRole, HttpStatusCode.Forbidden)]
    [InlineData(CampaignScenario.PlayerRole, HttpStatusCode.Forbidden)]
    [InlineData(CampaignScenario.OutsiderRole, HttpStatusCode.NotFound)]
    public async Task Only_the_owner_exports_among_the_users_of_the_campaign(string role, HttpStatusCode expected)
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var response = await s.As(role).Client.GetAsync(ArchiveTestHelpers.ExportUrl(s.CampaignId));

        Assert.Equal(expected, response.StatusCode);
    }

    [Fact]
    public async Task An_administrator_exports_any_campaign_and_anonymous_users_none()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var admin = await factory.CreateAdminClientAsync();

        Assert.NotEmpty(await admin.ExportArchiveAsync(s.CampaignId));
        Assert.Equal(HttpStatusCode.NotFound, (await admin.GetAsync(ArchiveTestHelpers.ExportUrl(Guid.NewGuid()))).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync(ArchiveTestHelpers.ExportUrl(s.CampaignId))).StatusCode);
    }

    [Fact]
    public async Task The_archive_names_the_members_without_email_and_leaves_out_invitations_and_pending_data()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        await s.Owner.InviteAsync(s.CampaignId, s.Outsider, CampaignScenario.PlayerRole);
        var map = await s.Dm.CreateMapAsync(s.CampaignId);

        var archive = await s.Owner.Client.ExportArchiveAsync(s.CampaignId);

        var entries = ArchiveTestHelpers.ReadEntries(archive);
        Assert.Contains("manifest.json", entries.Keys);
        Assert.Contains("campaign.json", entries.Keys);
        Assert.All(entries.Keys, name => Assert.Matches("^(manifest\\.json|campaign\\.json|system/[a-z0-9-]+\\.json|files/[0-9a-f]{64})$", name));
        var text = string.Concat(entries.Where(e => e.Key.EndsWith(".json", StringComparison.Ordinal)).Select(e => System.Text.Encoding.UTF8.GetString(e.Value)));
        foreach (var user in new[] { s.Owner, s.Dm, s.Player, s.Outsider })
        {
            Assert.DoesNotContain(user.Email, text, StringComparison.OrdinalIgnoreCase);
            Assert.DoesNotContain(user.Id.ToString(), text, StringComparison.OrdinalIgnoreCase);
        }

        Assert.DoesNotContain("@", text, StringComparison.Ordinal);
        var campaign = ArchiveTestHelpers.ReadJsonEntry(archive, "campaign.json");
        var members = campaign["members"]!.AsArray().Select(m => (m!["displayName"]!.GetValue<string>(), m["role"]!.GetValue<string>())).ToList();
        Assert.Contains(("Owner User", "Owner"), members);
        Assert.Contains(("Dm User", "DM"), members);
        Assert.Contains(("Player User", "Player"), members);
        Assert.DoesNotContain(members, m => m.Item1 == "Outsider User");
        Assert.Null(campaign["tables"]!["invitations"]);
        Assert.Single(campaign["tables"]!["maps"]!.AsArray());
        Assert.Equal(map.FileId, Guid.Parse(campaign["files"]![0]!["id"]!.GetValue<string>()));

        var manifest = ArchiveTestHelpers.ReadJsonEntry(archive, "manifest.json");
        Assert.Equal(("opentrpg-campaign", 1, "dnd5e"), (manifest["format"]!.GetValue<string>(), manifest["version"]!.GetValue<int>(), manifest["systemId"]!.GetValue<string>()));
        Assert.Empty(manifest["contentPacks"]!.AsArray());
    }
}
