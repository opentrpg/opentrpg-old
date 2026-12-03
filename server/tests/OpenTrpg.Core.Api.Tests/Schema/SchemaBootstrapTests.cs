using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using OpenTrpg.Core.Infrastructure;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Persistence.Schema;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence;

namespace OpenTrpg.Core.Api.Tests.Schema;

[Trait("Category", "Postgres")]
public sealed class SchemaBootstrapTests
{
    private const string LegacyLastMigrationId = "20261203000000_AddUserPreferredLanguage";

    [PostgresFact]
    public async Task A_new_database_gets_both_baselines()
    {
        var connection = await CreateDatabaseAsync();

        await MigrateAsync(connection);

        Assert.Equal([CoreSchemaContext.BaselineMigrationId], await HistoryAsync(connection, CoreSchemaContext.HistoryTable));
        Assert.Equal([Dnd5eSchemaContext.BaselineMigrationId], await HistoryAsync(connection, Dnd5eSchemaContext.HistoryTable));
    }

    [PostgresFact]
    public async Task A_database_at_the_last_legacy_migration_is_moved_to_the_baselines()
    {
        var connection = await CreateDatabaseAsync();
        await MigrateAsync(connection);
        await ExecuteAsync(connection,
            $"DROP TABLE \"{Dnd5eSchemaContext.HistoryTable}\"; DELETE FROM \"{CoreSchemaContext.HistoryTable}\"; " +
            $"INSERT INTO \"{CoreSchemaContext.HistoryTable}\" VALUES ('20261005000000_Old', '10.0.0'), ('{LegacyLastMigrationId}', '10.0.0');");

        await MigrateAsync(connection);
        await MigrateAsync(connection);

        Assert.Equal([CoreSchemaContext.BaselineMigrationId], await HistoryAsync(connection, CoreSchemaContext.HistoryTable));
        Assert.Equal([Dnd5eSchemaContext.BaselineMigrationId], await HistoryAsync(connection, Dnd5eSchemaContext.HistoryTable));
    }

    [PostgresFact]
    public async Task A_database_behind_the_last_legacy_migration_is_refused_untouched()
    {
        var connection = await CreateDatabaseAsync();
        await ExecuteAsync(connection,
            $"CREATE TABLE \"{CoreSchemaContext.HistoryTable}\" (\"MigrationId\" varchar(150) PRIMARY KEY, \"ProductVersion\" varchar(32) NOT NULL); " +
            $"INSERT INTO \"{CoreSchemaContext.HistoryTable}\" VALUES ('20261005000000_Old', '10.0.0');");

        var error = await Assert.ThrowsAsync<InvalidOperationException>(() => MigrateAsync(connection));

        Assert.Contains(LegacyLastMigrationId, error.Message);
        Assert.Equal(["20261005000000_Old"], await HistoryAsync(connection, CoreSchemaContext.HistoryTable));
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
            .AddSchemaContext<CoreSchemaContext>(0, CoreSchemaContext.HistoryTable, CoreSchemaContext.BaselineMigrationId)
            .AddSchemaContext<Dnd5eSchemaContext>(10, Dnd5eSchemaContext.HistoryTable, Dnd5eSchemaContext.BaselineMigrationId)
            .AddScoped<SchemaInitializer>();
        await using var provider = services.BuildServiceProvider();
        await using var scope = provider.CreateAsyncScope();
        await scope.ServiceProvider.GetRequiredService<SchemaInitializer>().MigrateAsync();
    }

    private static async Task<string> CreateDatabaseAsync()
    {
        var server = new NpgsqlConnectionStringBuilder(Environment.GetEnvironmentVariable(PostgresFactAttribute.ConnectionVariable));
        var name = $"schema_{Guid.NewGuid():N}";
        await ExecuteAsync(server.ConnectionString, $"CREATE DATABASE \"{name}\"");
        server.Database = name;
        return server.ConnectionString;
    }

    private static async Task ExecuteAsync(string connection, string sql)
    {
        await using var db = new NpgsqlConnection(connection);
        await db.OpenAsync();
        await using var command = new NpgsqlCommand(sql, db);
        await command.ExecuteNonQueryAsync();
    }

    private static async Task<List<string>> HistoryAsync(string connection, string table)
    {
        await using var db = new NpgsqlConnection(connection);
        await db.OpenAsync();
        await using var command = new NpgsqlCommand($"SELECT \"MigrationId\" FROM \"{table}\" ORDER BY 1", db);
        await using var reader = await command.ExecuteReaderAsync();
        var ids = new List<string>();
        while (await reader.ReadAsync())
        {
            ids.Add(reader.GetString(0));
        }

        return ids;
    }
}
