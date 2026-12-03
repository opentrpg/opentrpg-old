using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Archive;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Persistence.Schema;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Realtime;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

public static class Dnd5eInfrastructureServices
{
    public static IServiceCollection AddDnd5eInfrastructure(this IServiceCollection services)
    {
        services.AddSingleton<IModelConfigurator, Dnd5eModelConfigurator>();
        services.AddSchemaContext<Dnd5eSchemaContext>(10, Dnd5eSchemaContext.HistoryTable);
        services.AddScoped<ICatalogRepository, CatalogRepository>();
        services.AddScoped<ICatalogSoundRepository, CatalogSoundRepository>();
        services.AddScoped<IDnd5eCharacterRepository, Dnd5eCharacterRepository>();
        services.AddScoped<ICharacterCompanionRepository, CharacterCompanionRepository>();
        services.AddScoped<ICharacterEntityRepository, CharacterEntityRepository>();
        services.AddScoped<ILevelGrantRepository, LevelGrantRepository>();
        services.AddScoped<ICampaignRulesRepository, CampaignRulesRepository>();
        services.AddScoped<IEncounterRepository, EncounterRepository>();
        services.AddScoped<IDnd5eCatalogSystem, Dnd5eCatalogSystem>();
        services.AddScoped<ICreatureCatalog, CreatureCatalog>();
        services.AddSingleton<OpenTrpg.Core.Application.Abstractions.ICatalogTranslationEntities, Dnd5eTranslationEntities>();
        services.AddScoped<ICampaignArchiveContributor, Dnd5eCampaignArchiveContributor>();
        services.AddScoped<ITrackingChanges, TrackingChangeCapture>();

        return services;
    }
}
