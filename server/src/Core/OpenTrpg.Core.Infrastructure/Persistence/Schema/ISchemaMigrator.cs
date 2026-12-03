namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public interface ISchemaMigrator
{
    int Order { get; }

    string HistoryTable { get; }

    string BaselineMigrationId { get; }

    IReadOnlyList<string> PreReleaseCatchUp { get; }

    Task MigrateAsync(CancellationToken cancellationToken = default);
}
