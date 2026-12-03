using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Application.Archive;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Archive;

public sealed class ArchiveSourceFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed class ArchiveTargetFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed class ArchiveTargetWithPackFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed class ArchiveTargetWithoutContributorFactory : ApiFactory
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.ConfigureTestServices(services => services.RemoveAll<ICampaignArchiveContributor>());
    }
}
