using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

internal sealed class SchemaMigrator<TContext>(TContext context, int order, string historyTable, string baselineMigrationId, IReadOnlyList<string> preReleaseCatchUp) : ISchemaMigrator
    where TContext : DbContext
{
    public int Order => order;

    public string HistoryTable => historyTable;

    public string BaselineMigrationId => baselineMigrationId;

    public IReadOnlyList<string> PreReleaseCatchUp => preReleaseCatchUp;

    public Task MigrateAsync(CancellationToken cancellationToken = default) => context.Database.MigrateAsync(cancellationToken);
}
