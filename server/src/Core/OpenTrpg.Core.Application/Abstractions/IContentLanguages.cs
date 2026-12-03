namespace OpenTrpg.Core.Application.Abstractions;

public interface IContentLanguages
{
    IReadOnlyList<string> Current { get; }
}

public sealed class NoContentLanguages : IContentLanguages
{
    public IReadOnlyList<string> Current => [];
}
