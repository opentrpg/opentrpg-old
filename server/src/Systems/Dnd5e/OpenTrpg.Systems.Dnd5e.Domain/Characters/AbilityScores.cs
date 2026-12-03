using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record AbilityScores(int Str, int Dex, int Con, int Int, int Wis, int Cha)
{
    public static AbilityScores Default { get; } = new(10, 10, 10, 10, 10, 10);

    public int this[string ability] => ability switch
    {
        Abilities.Str => Str,
        Abilities.Dex => Dex,
        Abilities.Con => Con,
        Abilities.Int => Int,
        Abilities.Wis => Wis,
        Abilities.Cha => Cha,
        _ => throw new ArgumentOutOfRangeException(nameof(ability), ability, "Unknown ability index."),
    };

    internal void Validate()
    {
        foreach (var ability in Abilities.All)
        {
            if (this[ability] is < AbilityRules.MinScore or > AbilityRules.MaxScore)
            {
                throw DomainException.RuleViolation(
                    string.Format(Strings.SheetAbilityScoresRange, AbilityRules.MinScore, AbilityRules.MaxScore));
            }
        }
    }
}
