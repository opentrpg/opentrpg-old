using System.Data;
using System.Data.Common;
using Microsoft.EntityFrameworkCore.Infrastructure;

namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public static class LegacyHistoryBootstrap
{
    public const string LegacyHistoryTable = "__EFMigrationsHistory";

    public const string PublicReleaseLastMigrationId = "20261202123752_AddInspirationAndDesperationPoints";

    public static async Task RunAsync(DbConnection connection, IReadOnlyList<ISchemaMigrator> migrators, CancellationToken cancellationToken)
    {
        var opened = connection.State != ConnectionState.Open;
        if (opened)
        {
            await connection.OpenAsync(cancellationToken);
        }

        try
        {
            var applied = await AppliedAsync(connection, cancellationToken);
            if (applied.Count == 0 || migrators.Any(m => applied.Contains(m.BaselineMigrationId)))
            {
                return;
            }

            if (!applied.Contains(PublicReleaseLastMigrationId))
            {
                throw new InvalidOperationException(
                    $"The database schema predates {PublicReleaseLastMigrationId}, the last migration of the last release before 1.0.0. Update to that release first, then start this version.");
            }

            await using var transaction = await connection.BeginTransactionAsync(cancellationToken);
            foreach (var step in migrators.SelectMany(m => m.PreReleaseCatchUp))
            {
                await ExecuteAsync(connection, transaction, step, cancellationToken);
            }

            await ExecuteAsync(connection, transaction, $"DELETE FROM \"{LegacyHistoryTable}\"", cancellationToken);
            foreach (var migrator in migrators)
            {
                await ExecuteAsync(connection, transaction,
                    $"CREATE TABLE IF NOT EXISTS \"{migrator.HistoryTable}\" (\"MigrationId\" character varying(150) NOT NULL, " +
                    $"\"ProductVersion\" character varying(32) NOT NULL, CONSTRAINT \"PK_{migrator.HistoryTable}\" PRIMARY KEY (\"MigrationId\"))",
                    cancellationToken);
                await ExecuteAsync(connection, transaction,
                    $"INSERT INTO \"{migrator.HistoryTable}\" (\"MigrationId\", \"ProductVersion\") VALUES ('{migrator.BaselineMigrationId}', '{ProductInfo.GetVersion()}')",
                    cancellationToken);
            }

            await transaction.CommitAsync(cancellationToken);
        }
        finally
        {
            if (opened)
            {
                await connection.CloseAsync();
            }
        }
    }

    private static async Task<HashSet<string>> AppliedAsync(DbConnection connection, CancellationToken cancellationToken)
    {
        var ids = new HashSet<string>(StringComparer.Ordinal);
        await using var exists = connection.CreateCommand();
        exists.CommandText = $"SELECT to_regclass('\"{LegacyHistoryTable}\"') IS NOT NULL";
        if (await exists.ExecuteScalarAsync(cancellationToken) is not true)
        {
            return ids;
        }

        await using var command = connection.CreateCommand();
        command.CommandText = $"SELECT \"MigrationId\" FROM \"{LegacyHistoryTable}\"";
        await using var reader = await command.ExecuteReaderAsync(cancellationToken);
        while (await reader.ReadAsync(cancellationToken))
        {
            ids.Add(reader.GetString(0));
        }

        return ids;
    }

    private static async Task ExecuteAsync(DbConnection connection, DbTransaction transaction, string sql, CancellationToken cancellationToken)
    {
        await using var command = connection.CreateCommand();
        command.Transaction = transaction;
        command.CommandText = sql;
        await command.ExecuteNonQueryAsync(cancellationToken);
    }
}
