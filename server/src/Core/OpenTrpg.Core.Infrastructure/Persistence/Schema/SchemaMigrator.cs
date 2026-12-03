using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

internal sealed class SchemaMigrator<TContext>(TContext context, int order, string historyTable) : ISchemaMigrator
    where TContext : DbContext
{
    public int Order => order;

    public string HistoryTable => historyTable;

    public async Task<IReadOnlyList<string>> UnknownAppliedMigrationsAsync(CancellationToken cancellationToken = default)
    {
        var known = context.Database.GetMigrations().ToHashSet(StringComparer.Ordinal);
        return (await context.Database.GetAppliedMigrationsAsync(cancellationToken)).Where(id => !known.Contains(id)).ToList();
    }

    public Task MigrateAsync(CancellationToken cancellationToken = default) => context.Database.MigrateAsync(cancellationToken);
}
