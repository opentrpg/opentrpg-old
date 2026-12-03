namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public interface ISchemaMigrator
{
    int Order { get; }

    string HistoryTable { get; }

    Task<IReadOnlyList<string>> UnknownAppliedMigrationsAsync(CancellationToken cancellationToken = default);

    Task MigrateAsync(CancellationToken cancellationToken = default);
}
