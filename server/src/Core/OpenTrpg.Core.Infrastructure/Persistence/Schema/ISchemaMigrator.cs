namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public interface ISchemaMigrator
{
    int Order { get; }

    string HistoryTable { get; }

    string BaselineMigrationId { get; }

    Task MigrateAsync(CancellationToken cancellationToken = default);
}
