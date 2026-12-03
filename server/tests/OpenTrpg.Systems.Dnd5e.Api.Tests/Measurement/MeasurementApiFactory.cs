using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class MeasurementApiFactory : ApiFactory
{
    public bool Deltas { get; init; } = true;

    protected override bool SeedCatalog => true;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.ConfigureTestServices(services =>
        {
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
