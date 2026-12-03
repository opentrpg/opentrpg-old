using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Application.Realtime;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed partial class MeasuredClient
{
    private readonly Dictionary<string, int> _loading = [];

    public async Task<IReadOnlyList<string>> DivergentAsync()
    {
        List<KeyValuePair<string, (int Version, string Body)>> state;
        lock (_state)
        {
            state = [.. _state];
        }

        var divergent = new List<string>();
        foreach (var (path, (_, body)) in state)
        {
            if (!SameJson(await Http.GetStringAsync(path), body))
            {
                divergent.Add($"{Name} {path}");
            }
        }

        return divergent;
    }

    private static bool SameJson(string fresh, string held) =>
        fresh == held || JsonNode.DeepEquals(JsonNode.Parse(fresh), JsonNode.Parse(held));

    private void Loading(string path, int change)
    {
        lock (_loading)
        {
            _loading[path] = _loading.GetValueOrDefault(path) + change;
        }
    }

    private IReadOnlyList<Invalidation> Patched(Guid characterId, JsonObject delta)
    {
        var full = delta.ContainsKey("updatedAt");
        var fallback = new List<Invalidation>();
        if (Screen.Contains(Resource.Party) && !TryPatch(RefetchPolicy.Path(Resource.Party, CampaignId, null), body =>
                Member(body["characters"], characterId) is { } member && full && Fits(member, delta) && Apply(() => Dnd5eDeltaPatch.PartyMember(member, delta))))
        {
            fallback.Add(new(Resource.Party));
        }

        if (Screen.Contains(Resource.CharacterList) && (_listWindow is not null || !TryPatch(ListPath, body =>
                Member(body, characterId) is { } line && (full || line["hitPointsCurrent"] is null) && Fits(line, delta) && Apply(() => Dnd5eDeltaPatch.Line(line, delta)))))
        {
            fallback.Add(new(Resource.CharacterLine, characterId));
        }

        if (CharacterId == characterId && !TryPatch(RefetchPolicy.Path(Resource.CharacterDetail, CampaignId, characterId), body =>
                full && Fits(body.AsObject(), delta) && Apply(() => Dnd5eDeltaPatch.Detail(body.AsObject(), delta))))
        {
            fallback.Add(new(Resource.CharacterDetail, characterId));
            fallback.Add(new(Resource.Inventory, characterId));
        }

        return fallback;
    }

    public void Outdate(Guid characterId)
    {
        lock (_state)
        {
            foreach (var (path, held) in _state.ToList())
            {
                var body = JsonNode.Parse(held.Body)!;
                foreach (var entry in Entries(body).Where(e => e["id"]?.GetValue<string>() == characterId.ToString() && e["version"] is not null))
                {
                    entry["version"] = entry["version"]!.GetValue<int>() - 1;
                }

                _state[path] = (held.Version, body.ToJsonString());
            }
        }
    }

    private static IEnumerable<JsonObject> Entries(JsonNode? node) => node switch
    {
        JsonObject o => [o, .. o.Select(p => p.Value).SelectMany(Entries)],
        JsonArray a => a.SelectMany(Entries),
        _ => [],
    };

    private bool TryPatch(string path, Func<JsonNode, bool> patch)
    {
        lock (_scheduled)
        {
            if (_scheduled.ContainsKey(path))
            {
                return false;
            }
        }

        lock (_loading)
        {
            if (_loading.GetValueOrDefault(path) > 0)
            {
                return false;
            }
        }

        lock (_state)
        {
            if (!_state.TryGetValue(path, out var held))
            {
                return false;
            }

            var body = JsonNode.Parse(held.Body)!;
            if (!patch(body))
            {
                return false;
            }

            _state[path] = (held.Version, body.ToJsonString());
            return true;
        }
    }

    private static JsonObject? Member(JsonNode? list, Guid characterId) =>
        list is JsonArray array ? array.OfType<JsonObject>().FirstOrDefault(m => m["id"]?.GetValue<Guid>() == characterId) : null;

    private static bool Fits(JsonObject held, JsonObject delta) =>
        held["version"] is JsonValue version && delta["base"] is JsonValue start && version.GetValue<int>() == start.GetValue<int>();

    private static bool Apply(Action patch)
    {
        patch();
        return true;
    }
}
