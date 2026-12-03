using System.Net.Http.Json;
using OpenTrpg.Core.Application.Library;
using OpenTrpg.Core.Infrastructure.Files;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed class SrdApiFactory : ApiFactory
{
    public SrdApiFactory()
    {
        Directory.CreateDirectory(Path.Combine(FilesRoot, "system"));
        File.WriteAllBytes(Path.Combine(FilesRoot, "system", OpenTrpg.Systems.Dnd5e.Application.Dnd5eSystem.SrdFileName), Pdf());
    }
}
