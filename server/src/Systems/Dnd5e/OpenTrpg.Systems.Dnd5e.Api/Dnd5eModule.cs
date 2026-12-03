using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Api.Endpoints;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api;

public static class Dnd5eModule
{
    public static IServiceCollection AddDnd5eSystem(this IServiceCollection services)
    {
        services.AddGameSystem<Dnd5eSystem>();
        services.AddDnd5eApplication();
        services.AddDnd5eInfrastructure();
        return services;
    }

    public const string RoutePrefix = "/api/v1/systems/" + Dnd5eSystem.SystemId;

    public static string Tag(string area) => $"{Dnd5eSystem.SystemId} · {area}";

    public static IEndpointRouteBuilder MapDnd5eEndpoints(this IEndpointRouteBuilder app)
    {
        var system = app.MapGroup(RoutePrefix);
        system.MapCatalogEndpoints();
        system.MapDnd5eCharacterEndpoints();
        system.MapPartyEndpoints();
        system.MapEncounterEndpoints();
        system.MapLevelUpEndpoints();
        return app;
    }
}
