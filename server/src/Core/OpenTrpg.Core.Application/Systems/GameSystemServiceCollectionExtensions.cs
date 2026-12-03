using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace OpenTrpg.Core.Application.Systems;

public static class GameSystemServiceCollectionExtensions
{
    public static IServiceCollection AddGameSystem<TSystem>(this IServiceCollection services)
        where TSystem : class, IGameSystem
    {
        services.TryAddScoped<TSystem>();
        services.TryAddEnumerable(ServiceDescriptor.Scoped<IGameSystem, TSystem>(sp => sp.GetRequiredService<TSystem>()));
        services.TryAddScoped<IGameSystemRegistry, GameSystemRegistry>();
        services.TryAddScoped<CampaignSystems>();
        return services;
    }
}
