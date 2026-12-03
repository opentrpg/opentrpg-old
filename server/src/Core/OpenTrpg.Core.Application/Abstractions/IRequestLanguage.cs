namespace OpenTrpg.Core.Application.Abstractions;

public interface IRequestLanguage
{
    string? Current { get; }
}

public sealed class NoRequestLanguage : IRequestLanguage
{
    public string? Current => null;
}
