namespace OpenTrpg.Core.Application.Systems;

public interface ICurrencySystem
{
    IReadOnlyList<Denomination> Denominations { get; }

    string Noun { get; }

    string Format(long amount);
}

public sealed record Denomination(string Code, string Name, long Value);
