using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
namespace OpenTrpg.Systems.Dnd5e.Domain.Rules;

public static class AbilityRules
{
    public const int MinScore = 1;
    public const int MaxScore = 30;
    public const int MinLevel = 1;
    public const int MaxLevel = 20;

    public static int Modifier(int score)
    {
        if (score is < MinScore or > MaxScore)
        {
            throw new ArgumentOutOfRangeException(nameof(score), score, $"Ability scores must be between {MinScore} and {MaxScore}.");
        }

        return (int)Math.Floor((score - 10) / 2.0);
    }

    public static int ProficiencyBonus(int characterLevel)
    {
        if (characterLevel is < MinLevel or > MaxLevel)
        {
            throw new ArgumentOutOfRangeException(nameof(characterLevel), characterLevel, $"Character level must be between {MinLevel} and {MaxLevel}.");
        }

        return 2 + (characterLevel - 1) / 4;
    }
}
