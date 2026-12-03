using System.Buffers.Binary;
using System.Net;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PackSoundsTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";
    private const string Credit = "Chime by a fictitious sound designer, CC0.";
    private const int ToneMs = 200;
    private const int PreSkip = 312;

    internal static byte[] Tone()
    {
        using var stream = typeof(PackSoundsTests).Assembly.GetManifestResourceStream("OpenTrpg.Systems.Dnd5e.Api.Tests.tone.opus")!;
        using var memory = new MemoryStream();
        stream.CopyTo(memory);
        return memory.ToArray();
    }

    internal static byte[] Ogg(int durationMs, int padding = 0, string head = "OpusHead")
    {
        var header = new byte[19];
        Encoding.ASCII.GetBytes(head).CopyTo(header, 0);
        header[8] = 1;
        header[9] = 1;
        BinaryPrimitives.WriteUInt16LittleEndian(header.AsSpan(10), PreSkip);
        BinaryPrimitives.WriteUInt32LittleEndian(header.AsSpan(12), 48_000);
        using var output = new MemoryStream();
        var sequence = 0;
        Page(output, 2, 0, sequence++, header);
        for (var left = padding; left > 0; left -= 64_770)
        {
            Page(output, 0, -1, sequence++, new byte[Math.Min(left, 64_770)]);
        }

        Page(output, 4, PreSkip + durationMs * 48L, sequence, [0xF8]);
        return output.ToArray();
    }

    private static void Page(Stream output, byte type, long granule, int sequence, byte[] body)
    {
        var lacing = new List<byte>();
        for (var left = body.Length; ; left -= 255)
        {
            lacing.Add((byte)Math.Min(left, 255));
            if (left < 255)
            {
                break;
            }
        }

        var header = new byte[27];
        Encoding.ASCII.GetBytes("OggS").CopyTo(header, 0);
        header[5] = type;
        BinaryPrimitives.WriteInt64LittleEndian(header.AsSpan(6), granule);
        BinaryPrimitives.WriteInt32LittleEndian(header.AsSpan(14), 1);
        BinaryPrimitives.WriteInt32LittleEndian(header.AsSpan(18), sequence);
        header[26] = (byte)lacing.Count;
        output.Write(header);
        output.Write(lacing.ToArray());
        output.Write(body);
    }

    internal static JsonObject Sound(string index, byte[] data, int durationMs, string? attribution = Credit) => new()
    {
        ["index"] = index,
        ["name"] = $"Sound {index}",
        ["data"] = Convert.ToBase64String(data),
        ["format"] = "opus",
        ["durationMs"] = durationMs,
        ["attribution"] = attribution,
    };

    internal static JsonObject Pack(string id, params JsonObject[] sounds) => new()
    {
        ["formatVersion"] = 1,
        ["system"] = "dnd5e",
        ["id"] = id,
        ["name"] = $"Pack {id}",
        ["version"] = "1.0.0",
        ["sounds"] = new JsonArray(sounds),
    };

    internal static JsonObject WithElements(JsonObject pack, string sound)
    {
        var id = pack["id"]!.GetValue<string>();
        pack["eventSounds"] = new JsonObject { ["dice"] = sound, ["level-up"] = sound };
        pack["feats"] = JsonNode.Parse($$"""[ { "index": "{{id}}-alert", "name": "Ringing Alert", "description": ["You hear the bell."], "sound": "{{sound}}" } ]""");
        pack["items"] = JsonNode.Parse($$"""[ { "index": "{{id}}-whistle", "name": "Tin Whistle", "category": "AdventuringGear", "sound": "{{sound}}" } ]""");
        pack["spells"] = JsonNode.Parse($$"""
            [ { "index": "{{id}}-ring", "name": "Distant Ring", "level": 0, "school": "illusion", "castingTime": "1 action", "range": "30 feet",
                "duration": "Instantaneous", "classes": ["wizard"], "sound": "{{sound}}" } ]
            """);
        pack["classes"] = JsonNode.Parse($$"""
            [ { "extends": "fighter", "subclasses": [ { "index": "{{id}}-warden", "name": "Bell Warden", "flavor": "Martial Archetype",
                "description": ["Wardens of the bell."],
                "levels": [ { "level": 3, "features": [ { "index": "{{id}}-peal", "name": "Peal", "description": ["The bell peals."], "sound": "{{sound}}" } ] } ] } ] } ]
            """);
        return pack;
    }

    private static StringContent Json(JsonObject pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private async Task<HttpClient> ImportAsync(JsonObject pack)
    {
        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.True(response.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return admin;
    }

    private async Task<List<string>> ErrorsAsync(JsonObject pack)
    {
        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static void AssertError(List<string> errors, string path, string fragment) =>
        Assert.True(errors.Any(e => e.StartsWith($"{path}:", StringComparison.Ordinal) && e.Contains(fragment, StringComparison.Ordinal)),
            $"No error at {path} with '{fragment}' in: {string.Join(" | ", errors)}");
}
