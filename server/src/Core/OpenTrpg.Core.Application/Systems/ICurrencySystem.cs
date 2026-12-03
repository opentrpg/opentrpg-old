namespace OpenTrpg.Core.Application.Systems;

public interface ICurrencySystem
{
    IReadOnlyList<Denomination> Denominations { get; }
}

public sealed record Denomination(string Code, string Name, long Value);
