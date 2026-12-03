namespace OpenTrpg.Core.Application.Abstractions;

public interface ISessionLinkTokens
{
    string Create(Guid sessionId, Guid userId);

    bool TryValidate(Guid sessionId, string? token, out Guid userId);
}
