using System.Net.Http.Json;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Characters;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Core.Api.Tests.Regression;

internal sealed partial class RegressionRun(RegressionApiFactory factory)
{
    private static readonly JsonSerializerOptions Indented = new()
    {
        WriteIndented = true,
        Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
    };

    private readonly JsonArray _steps = [];
    private readonly Dictionary<string, string> _ids = new(StringComparer.OrdinalIgnoreCase);
    private readonly Dictionary<Guid, string> _names = [];

    private SignedInUser _owner = null!;
    private SignedInUser _dm = null!;
    private SignedInUser _player = null!;

    public string Render() => _steps.ToJsonString(Indented) + "\n";

    public async Task ExecuteAsync()
    {
        _owner = await factory.CreateSignedInUserAsync("Owner User", "owner-regression@example.com");
        _dm = await factory.CreateSignedInUserAsync("Dm User", "dm-regression@example.com");
        _player = await factory.CreateSignedInUserAsync("Player User", "player-regression@example.com");
        Remember(_owner.Id, "owner");
        Remember(_dm.Id, "dm");
        Remember(_player.Id, "player");

        var campaign = await Step("campaign.create", _owner, HttpMethod.Post, "/api/v1/campaigns", new { name = "Regresión", description = "Campaña de regresión" });
        var c = Id(campaign, "id");
        Remember(Guid.Parse(c), "campaign");
        await AddMemberAsync(c, _dm, "DM");
        await AddMemberAsync(c, _player, "Player");

        await Step("systems.list", _player, HttpMethod.Get, "/api/v1/systems");
        await Step("campaign.get", _player, HttpMethod.Get, $"/api/v1/campaigns/{c}");
        await Step("campaign.list", _player, HttpMethod.Get, "/api/v1/campaigns");

        await CatalogAsync();
        var id = await CharacterLifecycleAsync(c);
        await TrackingAsync(id);
        await PartyAndLevelUpAsync(c, id);
        await InventoryAsync(c, id);
        await RestRequestsAsync(c, id);
        await HomebrewAndShopsAsync(c, id);
        await StashAndMessagesAsync(c, id);
        await OwnershipAsync(c, id);
    }

    private async Task AddMemberAsync(string c, SignedInUser user, string role)
    {
        var invitation = await Step($"campaign.invite.{role}", _owner, HttpMethod.Post, $"/api/v1/campaigns/{c}/members", new { userId = user.Id, role });
        await Step($"campaign.accept.{role}", user, HttpMethod.Post, $"/api/v1/invitations/{Id(invitation, "id")}/accept");
    }

    private static JsonArray AutoAnswers(JsonArray? choices)
    {
        var answers = new JsonArray();
        foreach (var choice in choices ?? [])
        {
            var required = choice?["required"]?.GetValue<int>() ?? 0;
            var kind = choice?["kind"]?.GetValue<string>();
            if (choice is null || required <= 0 || choice["freeText"]?.GetValue<bool>() == true || kind == "Feat")
            {
                continue;
            }

            var picks = (choice["options"]?.AsArray() ?? [])
                .Where(o => o?["eligible"]?.GetValue<bool>() != false && o?["requires"] is null)
                .Take(required)
                .Select(o => (JsonNode?)JsonValue.Create(o!["index"]!.GetValue<string>()))
                .ToArray();
            answers.Add(new JsonObject { ["key"] = choice["key"]!.GetValue<string>(), ["selected"] = new JsonArray(picks) });
        }

        return answers;
    }

    private static string Id(JsonNode? node, string property) =>
        node is JsonObject obj && obj[property] is JsonValue value && value.TryGetValue<string>(out var id)
            ? id
            : Guid.Empty.ToString();

    private void Remember(Guid id, string name) => _names[id] = name;

    private async Task<JsonNode?> Step(string name, SignedInUser actor, HttpMethod method, string url, object? body = null)
    {
        using var request = new HttpRequestMessage(method, url);
        request.Headers.AcceptLanguage.ParseAdd("es");
        if (body is not null)
        {
            request.Content = body is JsonNode node
                ? new StringContent(node.ToJsonString(), Encoding.UTF8, "application/json")
                : JsonContent.Create(body);
        }

        using var response = await actor.Client.SendAsync(request);
        var text = await response.Content.ReadAsStringAsync();
        JsonNode? parsed = null;
        if (!string.IsNullOrWhiteSpace(text))
        {
            try
            {
                parsed = JsonNode.Parse(text);
            }
            catch (JsonException)
            {
                parsed = JsonValue.Create(text);
            }
        }

        _steps.Add(new JsonObject
        {
            ["step"] = name,
            ["request"] = $"{method.Method} {Normalize(url)}",
            ["status"] = (int)response.StatusCode,
            ["body"] = NormalizeNode(parsed?.DeepClone()),
        });
        return parsed;
    }

    private JsonNode? NormalizeNode(JsonNode? node)
    {
        switch (node)
        {
            case JsonObject obj:
                obj.Remove("traceId");
                foreach (var key in obj.Select(p => p.Key).ToList())
                {
                    obj[key] = NormalizeNode(obj[key]?.DeepClone());
                }

                return obj;
            case JsonArray array:
                for (var i = 0; i < array.Count; i++)
                {
                    array[i] = NormalizeNode(array[i]?.DeepClone());
                }

                return array;
            case JsonValue value when value.GetValueKind() == JsonValueKind.String:
                return JsonValue.Create(Normalize(value.GetValue<string>()));
            default:
                return node;
        }
    }

    private string Normalize(string text)
    {
        text = GuidPattern().Replace(text, m => $"<{NameOf(Guid.Parse(m.Value))}>");
        text = HexPattern().Replace(text, "<hex>");
        return TimestampPattern().Replace(text, "<time>");
    }

    private string NameOf(Guid id)
    {
        if (id == Guid.Empty)
        {
            return "empty";
        }

        if (!_names.TryGetValue(id, out var name))
        {
            name = $"id{_names.Count}";
            _names[id] = name;
        }

        return name;
    }

    [GeneratedRegex("[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}")]
    private static partial Regex GuidPattern();

    [GeneratedRegex("(?<![0-9a-zA-Z])[0-9a-f]{32}(?![0-9a-zA-Z])")]
    private static partial Regex HexPattern();

    [GeneratedRegex(@"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?(Z|[+-]\d{2}:\d{2})?")]
    private static partial Regex TimestampPattern();
}
