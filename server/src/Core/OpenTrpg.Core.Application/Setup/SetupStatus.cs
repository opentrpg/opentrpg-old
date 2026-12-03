using OpenTrpg.Core.Application.Abstractions.Persistence;

namespace OpenTrpg.Core.Application.Setup;

public sealed record SetupStatusDto(bool NeedsSetup);

public sealed class GetSetupStatusHandler(IUserRepository users)
{
    public async Task<SetupStatusDto> HandleAsync(CancellationToken cancellationToken = default) =>
        new(NeedsSetup: !await users.AnyAsync(cancellationToken));
}
