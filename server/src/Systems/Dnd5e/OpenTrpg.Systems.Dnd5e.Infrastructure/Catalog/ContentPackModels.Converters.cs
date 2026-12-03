using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class SingleOrListConverter<T> : JsonConverter<List<T?>>
    where T : class
{
    public override List<T?>? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options) =>
        reader.TokenType switch
        {
            JsonTokenType.Null => null,
            JsonTokenType.StartArray => JsonSerializer.Deserialize<List<T?>>(ref reader, options),
            _ => [JsonSerializer.Deserialize<T>(ref reader, options)],
        };

    public override void Write(Utf8JsonWriter writer, List<T?> value, JsonSerializerOptions options) =>
        JsonSerializer.Serialize(writer, value, options);
}

internal sealed class PackOptionRefConverter : JsonConverter<PackOptionRefJson>
{
    public override PackOptionRefJson? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        switch (reader.TokenType)
        {
            case JsonTokenType.Null:
                return null;
            case JsonTokenType.String:
                return new PackOptionRefJson { Index = reader.GetString() };
            default:
                var shape = JsonSerializer.Deserialize<Shape>(ref reader, options);
                return shape is null ? null : new PackOptionRefJson { Index = shape.Index, Name = shape.Name };
        }
    }

    public override void Write(Utf8JsonWriter writer, PackOptionRefJson value, JsonSerializerOptions options) =>
        JsonSerializer.Serialize(writer, new Shape { Index = value.Index, Name = value.Name }, options);

    private sealed class Shape
    {
        public string? Index { get; set; }

        public string? Name { get; set; }
    }
}

internal sealed class PackTraitConverter : JsonConverter<PackTraitJson>
{
    public override PackTraitJson? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        switch (reader.TokenType)
        {
            case JsonTokenType.Null:
                return null;
            case JsonTokenType.String:
                return new PackTraitJson { Index = reader.GetString(), IsReference = true };
            default:
                var shape = JsonSerializer.Deserialize<Shape>(ref reader, options);
                return shape is null ? null : new PackTraitJson
                {
                    Index = shape.Index,
                    Name = shape.Name,
                    Localized = shape.Localized,
                    Description = shape.Description,
                    Resource = shape.Resource,
                    Triggers = shape.Triggers,
                    Counters = shape.Counters,
                    CounterSources = shape.CounterSources,
                    CounterActions = shape.CounterActions,
                    Provenance = shape.Provenance,
                };
        }
    }

    public override void Write(Utf8JsonWriter writer, PackTraitJson value, JsonSerializerOptions options) =>
        JsonSerializer.Serialize(
            writer,
            new Shape
            {
                Index = value.Index,
                Name = value.Name,
                Localized = value.Localized,
                Description = value.Description,
                Resource = value.Resource,
                Triggers = value.Triggers,
                Counters = value.Counters,
                CounterSources = value.CounterSources,
                CounterActions = value.CounterActions,
                Provenance = value.Provenance,
            },
            options);

    private sealed class Shape
    {
        public string? Index { get; set; }

        public string? Name { get; set; }

        public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

        public List<string?>? Description { get; set; }

        public PackResourceJson? Resource { get; set; }

        public List<PackTriggerJson?>? Triggers { get; set; }

        public List<PackCounterJson?>? Counters { get; set; }

        public List<PackCounterSourceRefJson?>? CounterSources { get; set; }

        public List<PackCounterActionJson?>? CounterActions { get; set; }

        public PackProvenanceJson? Provenance { get; set; }
    }
}

internal sealed class PackTableEntryConverter : JsonConverter<PackTableEntryJson>
{
    public override PackTableEntryJson? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        switch (reader.TokenType)
        {
            case JsonTokenType.Null:
                return null;
            case JsonTokenType.String:
                return new PackTableEntryJson { Text = reader.GetString() };
            default:
                var shape = JsonSerializer.Deserialize<Shape>(ref reader, options);
                return shape is null ? null : new PackTableEntryJson { Text = shape.Text, Localized = shape.Localized, Tags = shape.Tags, IsObject = true };
        }
    }

    public override void Write(Utf8JsonWriter writer, PackTableEntryJson value, JsonSerializerOptions options) =>
        JsonSerializer.Serialize(writer, new Shape { Text = value.Text, Localized = value.Localized, Tags = value.Tags }, options);

    private sealed class Shape
    {
        public string? Text { get; set; }

        public Dictionary<string, PackEntryTextsJson?>? Localized { get; set; }

        public Dictionary<string, string?>? Tags { get; set; }
    }
}
