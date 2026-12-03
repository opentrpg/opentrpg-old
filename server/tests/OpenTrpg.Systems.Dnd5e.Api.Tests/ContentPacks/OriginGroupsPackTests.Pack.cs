using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed partial class OriginGroupsPackTests
{
    private const string PackId = "grupos-ejemplo";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static bool _imported;

    private static string I(string name) => $"{PackId}-{name}";

    private static JsonNode Pack() => JsonNode.Parse($$"""
        {
          "formatVersion": 1, "id": "{{PackId}}", "name": "Grupos de ejemplo", "version": "1",
          "races": [{
            "index": "{{I("mestizo")}}", "name": "Mestizo de ejemplo", "speed": 30, "size": "Medium", "languages": ["Common"],
            "choices": {
              "skills": [{ "key": "vista", "fixed": ["perception"] }],
              "languages": [{ "key": "cuna", "fixed": ["Elvish"] }, { "key": "extra", "label": "Lengua de viaje", "choose": 1 }]
            }
          }],
          "backgrounds": [
            {
              "index": "{{I("contrabandista")}}", "name": "Contrabandista de ejemplo",
              "choices": {
                "skills": [{ "key": "base", "fixed": ["deception", "stealth"] }],
                "tools": [
                  { "key": "kit", "label": "Herramientas del oficio", "fixed": ["thieves-tools"] },
                  { "key": "juego", "label": "Un juego", "choose": 1, "fromCategory": { "category": "Tool", "subcategory": "Gaming Sets" } }
                ]
              }
            },
            {
              "index": "{{I("vigia")}}", "name": "Vigía de ejemplo",
              "choices": { "skills": [{ "key": "guardia", "fixed": ["perception", "survival"] }] }
            },
            {
              "index": "{{I("contable")}}", "name": "Contable de ejemplo",
              "choices": {
                "skills": [
                  { "key": "contabilidad", "fixed": ["investigation"] },
                  { "key": "trato", "label": "Trato", "choose": 2, "from": ["persuasion", "deception", "perception"] }
                ]
              }
            }
          ]
        }
        """)!;

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!_imported)
            {
                var imported = await admin.PostAsync("/api/v1/admin/content-packs", new StringContent(Pack().ToJsonString(), Encoding.UTF8, "application/json"));
                Assert.True(imported.StatusCode == HttpStatusCode.Created, await imported.Content.ReadAsStringAsync());
                _imported = true;
            }
        }
        finally
        {
            ImportLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);
        return s;
    }
}
