using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public static class SchemaRegistration
{
    public static IServiceCollection AddSchemaContext<TContext>(this IServiceCollection services, int order, string historyTable, string baselineMigrationId, IReadOnlyList<string> preReleaseCatchUp)
        where TContext : DbContext
    {
        services.AddDbContext<TContext>((provider, options) =>
        {
            var connectionString = provider.GetRequiredService<IConfiguration>().GetConnectionString(DependencyInjection.DefaultConnectionName);
            options.UseNpgsql(connectionString, npgsql => npgsql
                .MigrationsAssembly(typeof(TContext).Assembly.FullName)
                .MigrationsHistoryTable(historyTable));
        });
        services.AddScoped<ISchemaMigrator>(provider =>
            new SchemaMigrator<TContext>(provider.GetRequiredService<TContext>(), order, historyTable, baselineMigrationId, preReleaseCatchUp));
        return services;
    }
}
