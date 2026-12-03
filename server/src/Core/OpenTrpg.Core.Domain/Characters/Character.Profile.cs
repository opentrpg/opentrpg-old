using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed partial class Character : EntityBase
{
    public CharacterProfileEdit PrepareProfile(CharacterProfileEdit edit)
    {
        ArgumentNullException.ThrowIfNull(edit);

        var name = edit.Name is null ? null : NormalizeName(edit.Name);
        var notes = edit.Notes is null ? null : NormalizeText(edit.Notes, Strings.LabelNotes);
        var backstory = edit.Backstory is null ? null : NormalizeText(edit.Backstory, Strings.LabelBackstory);
        var traits = edit.PersonalityTraits is null ? null : NormalizePersonality(edit.PersonalityTraits, Strings.LabelPersonalityTraits, PersonalityMaxLength);
        var ideals = edit.Ideals is null ? null : NormalizePersonality(edit.Ideals, Strings.LabelIdeals, PersonalityMaxLength);
        var bonds = edit.Bonds is null ? null : NormalizePersonality(edit.Bonds, Strings.LabelBonds, PersonalityMaxLength);
        var flaws = edit.Flaws is null ? null : NormalizePersonality(edit.Flaws, Strings.LabelFlaws, PersonalityMaxLength);
        if (edit.Money is { } money)
        {
            ValidateMoney(money);
        }

        if (edit.HeightInches is { } height)
        {
            NormalizeHeight(height);
        }

        if (edit.WeightPounds is { } weight)
        {
            NormalizeWeight(weight);
        }

        return edit with
        {
            Name = name,
            Notes = notes,
            Backstory = backstory,
            PersonalityTraits = traits,
            Ideals = ideals,
            Bonds = bonds,
            Flaws = flaws,
        };
    }

    public void ApplyProfile(CharacterProfileEdit prepared)
    {
        var edit = PrepareProfile(prepared);
        Name = edit.Name ?? Name;
        Notes = edit.Notes ?? Notes;
        Backstory = edit.Backstory ?? Backstory;
        PersonalityTraits = edit.PersonalityTraits ?? PersonalityTraits;
        Ideals = edit.Ideals ?? Ideals;
        Bonds = edit.Bonds ?? Bonds;
        Flaws = edit.Flaws ?? Flaws;
        Money = edit.Money ?? Money;
        HeightInches = edit.HeightInches is null ? HeightInches : NormalizeHeight(edit.HeightInches.Value);
        WeightPounds = edit.WeightPounds is null ? WeightPounds : NormalizeWeight(edit.WeightPounds.Value);
    }

    public void SetHeightAndWeight(int? heightInches, int? weightPounds, DateTimeOffset now)
    {
        var height = heightInches is null ? HeightInches : NormalizeHeight(heightInches.Value);
        var weight = weightPounds is null ? WeightPounds : NormalizeWeight(weightPounds.Value);
        HeightInches = height;
        WeightPounds = weight;
        Touch(now);
    }

    private static int? NormalizeHeight(int value) => value == 0
        ? null
        : value is >= MinHeightInches and <= MaxHeightInches
            ? value
            : throw DomainException.RuleViolation(string.Format(Strings.CharacterHeightRange, MinHeightInches, MaxHeightInches));

    private static int? NormalizeWeight(int value) => value == 0
        ? null
        : value is >= MinWeightPounds and <= MaxWeightPounds
            ? value
            : throw DomainException.RuleViolation(string.Format(Strings.CharacterWeightRange, MinWeightPounds, MaxWeightPounds));

    private static string NormalizePersonality(string value, string label, int maxLength)
    {
        var text = value.Trim();
        if (text.Length > maxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelsTooLong, label, maxLength));
        }

        return text;
    }

    private static string NormalizeText(string value, string label)
    {
        if (value.Length > TextMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelsTooLong, label, TextMaxLength));
        }

        return value;
    }
}
