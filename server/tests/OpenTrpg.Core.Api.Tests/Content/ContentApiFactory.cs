using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Lore;
using OpenTrpg.Core.Application.Maps;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed class ContentApiFactory : ApiFactory
{
    public const int LimitMegabytes = 1;

    protected override int MaxUploadMegabytes => LimitMegabytes;
}
