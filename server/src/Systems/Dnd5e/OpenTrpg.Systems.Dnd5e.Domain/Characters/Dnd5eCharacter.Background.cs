using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public const int PersonalityMaxLength = 1000;

    public const int MinHeightInches = 1;
    public const int MaxHeightInches = 200;
    public const int MinWeightPounds = 1;
    public const int MaxWeightPounds = 2000;

    public string PersonalityTraits { get; private set; } = string.Empty;

    public string Ideals { get; private set; } = string.Empty;

    public string Bonds { get; private set; } = string.Empty;

    public string Flaws { get; private set; } = string.Empty;

    public int? HeightInches { get; private set; }

    public int? WeightPounds { get; private set; }

    public void SetHeightAndWeight(int? heightInches, int? weightPounds, DateTimeOffset now)
    {
        var height = heightInches is null ? HeightInches : NormalizeHeight(heightInches.Value);
        var weight = weightPounds is null ? WeightPounds : NormalizeWeight(weightPounds.Value);
        HeightInches = height;
        WeightPounds = weight;
        Touch(now);
    }

    private sealed record PreparedBackground(string? Traits, string? Ideals, string? Bonds, string? Flaws, int? Height, int? Weight);

    private PreparedBackground PrepareBackground(SheetEdit edit) => new(
        edit.PersonalityTraits is null ? null : NormalizePersonality(edit.PersonalityTraits, Strings.SheetLabelPersonalityTraits, PersonalityMaxLength),
        edit.Ideals is null ? null : NormalizePersonality(edit.Ideals, Strings.SheetLabelIdeals, PersonalityMaxLength),
        edit.Bonds is null ? null : NormalizePersonality(edit.Bonds, Strings.SheetLabelBonds, PersonalityMaxLength),
        edit.Flaws is null ? null : NormalizePersonality(edit.Flaws, Strings.SheetLabelFlaws, PersonalityMaxLength),
        edit.HeightInches is null ? HeightInches : NormalizeHeight(edit.HeightInches.Value),
        edit.WeightPounds is null ? WeightPounds : NormalizeWeight(edit.WeightPounds.Value));

    private void ApplyBackground(PreparedBackground prepared)
    {
        PersonalityTraits = prepared.Traits ?? PersonalityTraits;
        Ideals = prepared.Ideals ?? Ideals;
        Bonds = prepared.Bonds ?? Bonds;
        Flaws = prepared.Flaws ?? Flaws;
        HeightInches = prepared.Height;
        WeightPounds = prepared.Weight;
    }

    private static int? NormalizeHeight(int value) => value == 0
        ? null
        : value is >= MinHeightInches and <= MaxHeightInches
            ? value
            : throw DomainException.RuleViolation(string.Format(Strings.SheetHeightRange, MinHeightInches, MaxHeightInches));

    private static int? NormalizeWeight(int value) => value == 0
        ? null
        : value is >= MinWeightPounds and <= MaxWeightPounds
            ? value
            : throw DomainException.RuleViolation(string.Format(Strings.SheetWeightRange, MinWeightPounds, MaxWeightPounds));
}
