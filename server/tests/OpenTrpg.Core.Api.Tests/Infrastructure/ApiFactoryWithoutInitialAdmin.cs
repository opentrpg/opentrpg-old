using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;

namespace OpenTrpg.Core.Api.Tests;

public sealed class ApiFactoryWithoutInitialAdmin : ApiFactory
{
    protected override bool CreateInitialAdmin => false;
}
