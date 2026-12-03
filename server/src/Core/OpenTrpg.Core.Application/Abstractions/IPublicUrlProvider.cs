namespace OpenTrpg.Core.Application.Abstractions;

public interface IPublicUrlProvider
{
    Task<string> GetOriginAsync(CancellationToken cancellationToken = default);
}
