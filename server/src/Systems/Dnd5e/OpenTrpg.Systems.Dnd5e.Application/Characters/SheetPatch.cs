using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Rules;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record BaseAbilitiesPatch(int Str, int Dex, int Con, int Int, int Wis, int Cha);

public sealed record ClassPatch(string ClassIndex, string? SubclassIndex, int Level);

public sealed record ProficiencyPatch(string Type, string Key, bool Expertise = false, string? Source = null);

public sealed record SpellPatch(string SpellIndex, string ClassIndex, bool IsPrepared, bool AlwaysPrepared = false);

public sealed record OverridePatch(string Field, int Value, string? Note = null);

public sealed record SheetPatch : CharacterProfilePatch
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<string?> RaceIndex { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<string?> SubraceIndex { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<string?> BackgroundIndex { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<string?> Alignment { get; init; }

    public bool? ApplyRacialBonuses { get; init; }

    public string? HpMode { get; init; }

    public string? AbilityScoreMethod { get; init; }

    public BaseAbilitiesPatch? BaseAbilities { get; init; }

    public IReadOnlyList<ClassPatch>? Classes { get; init; }

    public IReadOnlyList<ProficiencyPatch>? Proficiencies { get; init; }

    public IReadOnlyList<SpellPatch>? Spells { get; init; }

    public IReadOnlyList<OverridePatch>? Overrides { get; init; }

    public string? BackgroundDetail { get; init; }

    public string? PersonalityTraits { get; init; }

    public string? Ideals { get; init; }

    public string? Bonds { get; init; }

    public string? Flaws { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<int?> HeightInches { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<int?> WeightPounds { get; init; }

    public static IReadOnlyList<string> HeightAndWeightFields { get; } = ["heightInches", "weightPounds"];

    [JsonIgnore]
    public bool HasHeightOrWeight => HeightInches.IsSet || WeightPounds.IsSet;

    [JsonIgnore]
    public bool IsEmpty => this == new SheetPatch();

    public SheetEdit ToSheetEdit() => new()
    {
        Name = Name,
        RaceIndex = Clearable(RaceIndex),
        SubraceIndex = Clearable(SubraceIndex),
        BackgroundIndex = Clearable(BackgroundIndex),
        Alignment = Clearable(Alignment),
        ApplyRacialBonuses = ApplyRacialBonuses,
        HpMode = HpMode is null ? null : EnumNames.Parse<HpMode>(HpMode),
        BaseAbilities = BaseAbilities is { } a ? new AbilityScores(a.Str, a.Dex, a.Con, a.Int, a.Wis, a.Cha) : null,
        Classes = Classes?.Select(c => new ClassEntry(c.ClassIndex, c.SubclassIndex, c.Level)).ToList(),
        Proficiencies = Proficiencies?
            .Select(p => new ProficiencyEntry(
                EnumNames.Parse<ProficiencyType>(p.Type),
                p.Key,
                p.Expertise,
                p.Source is null ? ProficiencySource.Manual : EnumNames.Parse<ProficiencySource>(p.Source)))
            .ToList(),
        Spells = Spells?.Select(s => new SpellEntry(s.SpellIndex, s.ClassIndex, s.IsPrepared, s.AlwaysPrepared)).ToList(),
        Overrides = Overrides?.Select(o => new OverrideEntry(o.Field, o.Value, o.Note)).ToList(),
        Notes = Notes,
        Backstory = Backstory,
        PersonalityTraits = PersonalityTraits,
        Ideals = Ideals,
        Bonds = Bonds,
        Flaws = Flaws,
        BackgroundDetail = BackgroundDetail,
        CopperPieces = Money,
        HeightInches = ClearableNumber(HeightInches),
        WeightPounds = ClearableNumber(WeightPounds),
    };

    private static string? Clearable(Optional<string?> value) => value.IsSet ? value.Value ?? string.Empty : null;

    internal static int? ClearableNumber(Optional<int?> value) => value.IsSet ? value.Value ?? 0 : null;
}

public static class SheetPatchJson
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public static string Serialize(SheetPatch patch) => JsonSerializer.Serialize(patch, Options);

    public static JsonElement ToElement(SheetPatch patch) => JsonSerializer.SerializeToElement(patch, Options);

    public static SheetPatch? TryDeserialize(string json)
    {
        try
        {
            return JsonSerializer.Deserialize<SheetPatch>(json, Options);
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
