using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed partial class MeasuredClient
{
    private readonly HashSet<Guid> _lines = [];
    private readonly Dictionary<Guid, int> _lineRequests = [];
    private bool _wholeList;
    private Task<double>? _listWindow;

    private string ListPath => RefetchPolicy.Path(Resource.CharacterList, CampaignId, null);

    private Task<double> ScheduleList(Guid? line, string trigger)
    {
        lock (_lines)
        {
            if (line is { } id)
            {
                _lines.Add(id);
            }
            else
            {
                _wholeList = true;
            }

            return _listWindow ??= FlushListAsync(trigger);
        }
    }

    private async Task<double> FlushListAsync(string trigger)
    {
        await Task.Delay(FrameMs);
        Guid? line;
        int request;
        lock (_lines)
        {
            line = !_wholeList && _lines.Count == 1 ? _lines.Single() : null;
            _lines.Clear();
            _wholeList = false;
            _listWindow = null;
        }

        var listVersion = line is { } id ? Settled(id) : null;
        if (line is null || listVersion is null)
        {
            return await LoadAsync(ListPath, trigger);
        }

        lock (_lines)
        {
            request = _lineRequests[line.Value] = _lineRequests.GetValueOrDefault(line.Value) + 1;
        }

        Loading(ListPath, 1);
        var body = await GetAsync(RefetchPolicy.Path(Resource.CharacterLine, CampaignId, line), trigger);
        Loading(ListPath, -1);
        lock (_lines)
        {
            if (_lineRequests[line.Value] != request || Patch(line.Value, body, listVersion.Value))
            {
                return ledger.Clock.Now;
            }
        }

        return await LoadAsync(ListPath, trigger);
    }

    private int? Settled(Guid id)
    {
        int version;
        lock (_scheduled)
        {
            version = _versions.GetValueOrDefault(ListPath);
        }

        lock (_state)
        {
            return _state.TryGetValue(ListPath, out var held) && held.Version == version && Index(JsonNode.Parse(held.Body)!.AsArray(), id) >= 0
                ? version
                : null;
        }
    }

    private bool Patch(Guid id, string body, int listVersion)
    {
        lock (_scheduled)
        {
            if (_versions.GetValueOrDefault(ListPath) != listVersion)
            {
                return true;
            }
        }

        lock (_state)
        {
            var list = JsonNode.Parse(_state[ListPath].Body)!.AsArray();
            var index = Index(list, id);
            var entry = JsonNode.Parse(body)!;
            if (index < 0 || list[index]!["name"]!.GetValue<string>() != entry["name"]!.GetValue<string>())
            {
                return false;
            }

            list[index] = entry;
            _state[ListPath] = (_state[ListPath].Version, list.ToJsonString());
            return true;
        }
    }

    private static int Index(JsonArray list, Guid id) =>
        list.Select((c, i) => (c, i)).FirstOrDefault(p => p.c!["id"]!.GetValue<Guid>() == id, (null, -1)).Item2;
}
