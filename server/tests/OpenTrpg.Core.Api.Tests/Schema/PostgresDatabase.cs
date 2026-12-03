using Npgsql;

namespace OpenTrpg.Core.Api.Tests.Schema;

internal static class PostgresDatabase
{
    public static async Task<string> CreateAsync()
    {
        var server = new NpgsqlConnectionStringBuilder(Environment.GetEnvironmentVariable(PostgresFactAttribute.ConnectionVariable));
        var name = $"schema_{Guid.NewGuid():N}";
        await ExecuteAsync(server.ConnectionString, $"CREATE DATABASE \"{name}\"");
        server.Database = name;
        return server.ConnectionString;
    }

    public static async Task ExecuteAsync(string connection, string sql)
    {
        await using var db = new NpgsqlConnection(connection);
        await db.OpenAsync();
        await using var command = new NpgsqlCommand(sql, db);
        await command.ExecuteNonQueryAsync();
    }

    public static async Task<List<string>> QueryAsync(string connection, string sql)
    {
        await using var db = new NpgsqlConnection(connection);
        await db.OpenAsync();
        await using var command = new NpgsqlCommand(sql, db);
        await using var reader = await command.ExecuteReaderAsync();
        var rows = new List<string>();
        while (await reader.ReadAsync())
        {
            rows.Add(reader.GetString(0));
        }

        return rows;
    }

    public static Task<List<string>> HistoryAsync(string connection, string table) =>
        QueryAsync(connection, $"SELECT \"MigrationId\" FROM \"{table}\" ORDER BY 1");

    public static async Task<List<string>> DescribeAsync(string connection)
    {
        var lines = new List<string>();
        foreach (var (title, sql) in Sections)
        {
            lines.Add(title);
            lines.AddRange((await QueryAsync(connection, sql))
                .Where(l => !l.Contains("__EFMigrationsHistory", StringComparison.Ordinal))
                .Order(StringComparer.Ordinal));
        }

        return lines;
    }

    public static string SchemaFile(string name)
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var path = Path.Combine(dir.FullName, "schema", name);
            if (File.Exists(path))
            {
                return path;
            }
        }

        throw new FileNotFoundException(name);
    }

    private static readonly (string Title, string Sql)[] Sections =
    [
        ("# columns", "select table_name||'.'||column_name||' '||data_type||coalesce('('||character_maximum_length||')','')||' '||is_nullable||coalesce(' default '||column_default,'') from information_schema.columns where table_schema='public'"),
        ("# indexes", "select indexdef from pg_indexes where schemaname='public'"),
        ("# constraints", "select conrelid::regclass||' '||conname||' '||pg_get_constraintdef(oid) from pg_constraint where connamespace='public'::regnamespace"),
    ];
}
