using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class MeasurementApiFactory : ApiFactory
{
    public bool Deltas { get; init; } = true;

    public string? PostgresConnection { get; init; }

    protected override bool SeedCatalog => true;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        if (PostgresConnection is { } connection)
        {
            builder.UseSetting("ConnectionStrings:Default", connection);
            builder.UseSetting("Database:AutoMigrate", "true");
        }

        builder.ConfigureTestServices(services =>
        {
            if (PostgresConnection is { } connection)
            {
                services.RemoveAll<DbContextOptions<AppDbContext>>();
                services.RemoveAll<IDbContextOptionsConfiguration<AppDbContext>>();
                services.AddDbContext<AppDbContext>(options => options.UseNpgsql(connection));
            }

            services.AddSingleton<IStartupFilter, SerialRequestsFilter>();
            if (!Deltas)
            {
                services.RemoveAll<ICharacterDeltaSource>();
            }
        });
    }

    private sealed class SerialRequestsFilter : IStartupFilter
    {
        private readonly SemaphoreSlim _gate = new(1, 1);

        public Action<IApplicationBuilder> Configure(Action<IApplicationBuilder> next) => app =>
        {
            app.Use(async (context, following) =>
            {
                if (context.Request.Path.StartsWithSegments("/hubs"))
                {
                    await following(context);
                    return;
                }

                await _gate.WaitAsync();
                try
                {
                    await following(context);
                }
                finally
                {
                    _gate.Release();
                }
            });
            next(app);
        };
    }
}
