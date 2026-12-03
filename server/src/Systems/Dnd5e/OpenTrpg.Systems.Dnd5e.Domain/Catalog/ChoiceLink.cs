using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ChoiceLink(string Choice, string Rule)
{
    public const string AbilityIncrease = "abilityIncrease";

    public const string Same = "same";

    public const string Within = "within";

    public static readonly IReadOnlyList<string> Rules = [Same, Within];

    [JsonIgnore]
    public bool IsSame => Rule == Same;

    [JsonIgnore]
    public bool IsWithin => Rule == Within;

    [JsonIgnore]
    public bool FromAbilityIncrease => Choice == AbilityIncrease;
}
