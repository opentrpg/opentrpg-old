using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private sealed class BackgroundFeatureJson
    {
        public string? Name { get; set; }

        public List<string>? Desc { get; set; }
    }

    private sealed class BackgroundJson
    {
        public string Index { get; set; } = string.Empty;

        public string? Name { get; set; }

        public List<ReferenceJson>? StartingProficiencies { get; set; }

        public List<StartingEquipmentJson>? StartingEquipment { get; set; }

        public List<EquipmentOptionJson>? StartingEquipmentOptions { get; set; }

        public CostJson? StartingGold { get; set; }

        public BackgroundFeatureJson? Feature { get; set; }

        public OptionSetJson? LanguageOptions { get; set; }

        public OptionSetJson? StartingProficiencyOptions { get; set; }

        public PersonalityOptionSetJson? PersonalityTraits { get; set; }

        public PersonalityOptionSetJson? Ideals { get; set; }

        public PersonalityOptionSetJson? Bonds { get; set; }

        public PersonalityOptionSetJson? Flaws { get; set; }
    }

    private sealed class PersonalityOptionSetJson
    {
        public int? Choose { get; set; }

        public PersonalityOptionSourceJson? From { get; set; }
    }

    private sealed class PersonalityOptionSourceJson
    {
        public List<PersonalityOptionJson>? Options { get; set; }
    }

    private sealed class PersonalityOptionJson
    {
        public string? String { get; set; }

        public string? Desc { get; set; }

        public List<ReferenceJson>? Alignments { get; set; }
    }

    private sealed class StringListConverter : JsonConverter<List<string>>
    {
        public override List<string>? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
        {
            switch (reader.TokenType)
            {
                case JsonTokenType.Null:
                    return null;
                case JsonTokenType.String:
                    return [reader.GetString()!];
                case JsonTokenType.StartArray:
                    var list = new List<string>();
                    while (reader.Read() && reader.TokenType != JsonTokenType.EndArray)
                    {
                        if (reader.TokenType == JsonTokenType.String)
                        {
                            list.Add(reader.GetString()!);
                        }
                        else
                        {
                            reader.Skip();
                        }
                    }

                    return list;
                default:
                    reader.Skip();
                    return null;
            }
        }

        public override void Write(Utf8JsonWriter writer, List<string> value, JsonSerializerOptions options) =>
            JsonSerializer.Serialize(writer, value.ToArray(), options);
    }
}
