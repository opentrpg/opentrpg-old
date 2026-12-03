using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Application.Archive;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

public sealed class SmallImportLimitsApiFactory : ApiFactory
{
    protected override void ConfigureWebHost(Microsoft.AspNetCore.Hosting.IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.UseSetting("Import:MaxCampaignArchiveMb", "3");
        builder.UseSetting("Import:MaxCampaignArchiveUncompressedMb", "4");
        builder.UseSetting("Import:MaxCampaignArchiveJsonMb", "1");
    }
}
