using OpenTrpg.Core.Application.Abstractions;

namespace OpenTrpg.Core.Infrastructure.Email;

internal sealed class PublicLinkBuilder(IPublicUrlProvider publicUrl)
{
    public async Task<string> BuildAsync(string pathAndQuery, CancellationToken cancellationToken = default) =>
        await publicUrl.GetOriginAsync(cancellationToken) + pathAndQuery;
}
