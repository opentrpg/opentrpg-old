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
    public async Task A_database_of_the_last_public_release_is_brought_to_the_current_schema()
    {
        var connection = await PublicReleaseDatabaseAsync();

        await MigrateAsync(connection);
        await MigrateAsync(connection);

        await AssertCurrentAsync(connection);
    }

    [PostgresFact]
    public async Task A_database_with_a_later_unreleased_migration_is_brought_to_the_current_schema()
    {
        var connection = await PublicReleaseDatabaseAsync();
        await PostgresDatabase.ExecuteAsync(connection,
            "ALTER TABLE \"Users\" ADD COLUMN \"PreferredLanguage\" character varying(8); " +
            $"INSERT INTO \"{CoreSchemaContext.HistoryTable}\" VALUES ('20261203000000_AddUserPreferredLanguage', '10.0.12');");

        await MigrateAsync(connection);

        await AssertCurrentAsync(connection);
    }

    [PostgresFact]
    public async Task A_database_behind_the_last_public_release_is_refused_untouched()
    {
        var connection = await PostgresDatabase.CreateAsync();
        await PostgresDatabase.ExecuteAsync(connection,
            $"CREATE TABLE \"{CoreSchemaContext.HistoryTable}\" (\"MigrationId\" varchar(150) PRIMARY KEY, \"ProductVersion\" varchar(32) NOT NULL); " +
            $"INSERT INTO \"{CoreSchemaContext.HistoryTable}\" VALUES ('20261005000000_Old', '10.0.0');");

        var error = await Assert.ThrowsAsync<InvalidOperationException>(() => MigrateAsync(connection));

        Assert.Contains(LegacyHistoryBootstrap.PublicReleaseLastMigrationId, error.Message);
        Assert.Equal(["20261005000000_Old"], await PostgresDatabase.HistoryAsync(connection, CoreSchemaContext.HistoryTable));
    }

    private static async Task<string> PublicReleaseDatabaseAsync()
    {
        var connection = await PostgresDatabase.CreateAsync();
        await PostgresDatabase.ExecuteAsync(connection, await File.ReadAllTextAsync(PostgresDatabase.SchemaFile("public-release-schema.sql")));
        return connection;
    }

    private static async Task AssertCurrentAsync(string connection)
    {
        Assert.Equal([CoreSchemaContext.BaselineMigrationId], await PostgresDatabase.HistoryAsync(connection, CoreSchemaContext.HistoryTable));
        Assert.Equal([Dnd5eSchemaContext.BaselineMigrationId], await PostgresDatabase.HistoryAsync(connection, Dnd5eSchemaContext.HistoryTable));
        var expected = (await File.ReadAllLinesAsync(PostgresDatabase.SchemaFile("expected-schema.txt"))).ToList();
        Assert.Equal(expected, await PostgresDatabase.DescribeAsync(connection));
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
            .AddSchemaContext<CoreSchemaContext>(0, CoreSchemaContext.HistoryTable, CoreSchemaContext.BaselineMigrationId, CorePreReleaseCatchUp.Steps)
            .AddSchemaContext<Dnd5eSchemaContext>(10, Dnd5eSchemaContext.HistoryTable, Dnd5eSchemaContext.BaselineMigrationId, Dnd5ePreReleaseCatchUp.Steps)
            .AddScoped<SchemaInitializer>();
        await using var provider = services.BuildServiceProvider();
        await using var scope = provider.CreateAsyncScope();
        await scope.ServiceProvider.GetRequiredService<SchemaInitializer>().MigrateAsync();
    }
}
