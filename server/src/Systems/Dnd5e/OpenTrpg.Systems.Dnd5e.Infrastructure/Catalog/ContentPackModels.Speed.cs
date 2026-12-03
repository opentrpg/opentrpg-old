using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

[JsonConverter(typeof(PackSpeedConverter))]
internal sealed class PackSpeedJson
{
    public int? Value { get; set; }

    public List<string?>? Tags { get; set; }
}

internal sealed class PackSpeedConverter : JsonConverter<PackSpeedJson>
{
    public override PackSpeedJson? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        switch (reader.TokenType)
        {
            case JsonTokenType.Null:
                return null;
            case JsonTokenType.Number:
                return new PackSpeedJson { Value = reader.GetInt32() };
            case JsonTokenType.StartObject:
                var shape = JsonSerializer.Deserialize<Shape>(ref reader, options);
                return new PackSpeedJson { Value = shape?.Value, Tags = shape?.Tags };
            default:
                throw new JsonException();
        }
    }

    public override void Write(Utf8JsonWriter writer, PackSpeedJson value, JsonSerializerOptions options) =>
        JsonSerializer.Serialize(writer, new Shape { Value = value.Value, Tags = value.Tags }, options);

    private sealed class Shape
    {
        public int? Value { get; set; }

        public List<string?>? Tags { get; set; }
    }
}
