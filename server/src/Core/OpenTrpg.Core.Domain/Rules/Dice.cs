namespace OpenTrpg.Core.Domain.Rules;

public interface IDiceRoller
{
    int Roll(int sides);
}

public sealed class RandomDiceRoller : IDiceRoller
{
    public static RandomDiceRoller Instance { get; } = new();

    public int Roll(int sides)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(sides, 1);
        return Random.Shared.Next(1, sides + 1);
    }
}
