using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Infrastructure;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Persistence.Schema;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence;

namespace OpenTrpg.Core.Api.Tests.Schema;

[Trait("Category", "Postgres")]
public sealed class SchemaBootstrapTests
{
    [PostgresFact]
    public async Task A_new_database_gets_both_baselines()
    {
        var connection = await PostgresDatabase.CreateAsync();

        await MigrateAsync(connection);

        Assert.Equal([CoreSchemaContext.BaselineMigrationId], await PostgresDatabase.HistoryAsync(connection, CoreSchemaContext.HistoryTable));
        Assert.Equal([Dnd5eSchemaContext.BaselineMigrationId], await PostgresDatabase.HistoryAsync(connection, Dnd5eSchemaContext.HistoryTable));
    }

    [PostgresFact]
    public async Task A_database_created_before_1_0_0_is_refused_untouched()
    {
        var connection = await PostgresDatabase.CreateAsync();
        await PostgresDatabase.ExecuteAsync(connection,
            $"CREATE TABLE \"{CoreSchemaContext.HistoryTable}\" (\"MigrationId\" varchar(150) PRIMARY KEY, \"ProductVersion\" varchar(32) NOT NULL); " +
            $"INSERT INTO \"{CoreSchemaContext.HistoryTable}\" VALUES ('20261202123752_AddInspirationAndDesperationPoints', '10.0.12');");

        var error = await Assert.ThrowsAsync<InvalidOperationException>(() => MigrateAsync(connection));

        Assert.Contains("new database", error.Message, StringComparison.Ordinal);
        Assert.Equal(["20261202123752_AddInspirationAndDesperationPoints"], await PostgresDatabase.HistoryAsync(connection, CoreSchemaContext.HistoryTable));
        Assert.Empty(await PostgresDatabase.QueryAsync(connection, $"SELECT to_regclass('\"{Dnd5eSchemaContext.HistoryTable}\"')::text WHERE to_regclass('\"{Dnd5eSchemaContext.HistoryTable}\"') IS NOT NULL"));
    }

    private static async Task MigrateAsync(string connection)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?> { [$"ConnectionStrings:{DependencyInjection.DefaultConnectionName}"] = connection })
            .Build();
        var services = new ServiceCollection()
            .AddSingleton<IConfiguration>(configuration)
            .AddSingleton<IModelConfigurator, Dnd5eModelConfigurator>()
            .AddDbContext<AppDbContext>(options => options.UseNpgsql(connection))
            .AddSchemaContext<CoreSchemaContext>(0, CoreSchemaContext.HistoryTable)
            .AddSchemaContext<Dnd5eSchemaContext>(10, Dnd5eSchemaContext.HistoryTable)
            .AddScoped<SchemaInitializer>();
        await using var provider = services.BuildServiceProvider();
        await using var scope = provider.CreateAsyncScope();
        await scope.ServiceProvider.GetRequiredService<SchemaInitializer>().MigrateAsync();
    }
}
