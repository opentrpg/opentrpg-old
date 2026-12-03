using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record ClassEntry(string ClassIndex, string? SubclassIndex, int Level);

public sealed record ProficiencyEntry(ProficiencyType Type, string Key, bool Expertise = false, ProficiencySource Source = ProficiencySource.Manual);

public sealed record SpellEntry(string SpellIndex, string ClassIndex, bool IsPrepared, bool AlwaysPrepared = false);

public sealed record OverrideEntry(string Field, int Value, string? Note = null);

public sealed record SheetEdit
{
    public string? Name { get; init; }

    public string? RaceIndex { get; init; }

    public string? SubraceIndex { get; init; }

    public string? BackgroundIndex { get; init; }

    public string? Alignment { get; init; }

    public bool? ApplyRacialBonuses { get; init; }

    public HpMode? HpMode { get; init; }

    public AbilityScores? BaseAbilities { get; init; }

    public IReadOnlyList<ClassEntry>? Classes { get; init; }

    public IReadOnlyList<ProficiencyEntry>? Proficiencies { get; init; }

    public IReadOnlyList<SpellEntry>? Spells { get; init; }

    public bool KeepSpellPreparation { get; init; }

    public IReadOnlyList<OverrideEntry>? Overrides { get; init; }

    public string? Notes { get; init; }

    public string? Backstory { get; init; }

    public string? PersonalityTraits { get; init; }

    public string? Ideals { get; init; }

    public string? Bonds { get; init; }

    public string? Flaws { get; init; }

    public string? BackgroundDetail { get; init; }

    public int? CopperPieces { get; init; }

    public int? HeightInches { get; init; }

    public int? WeightPounds { get; init; }

    public CharacterProfileEdit Profile => new()
    {
        Name = Name,
        Notes = Notes,
        Backstory = Backstory,
        PersonalityTraits = PersonalityTraits,
        Ideals = Ideals,
        Bonds = Bonds,
        Flaws = Flaws,
        Money = CopperPieces,
        HeightInches = HeightInches,
        WeightPounds = WeightPounds,
    };
}
