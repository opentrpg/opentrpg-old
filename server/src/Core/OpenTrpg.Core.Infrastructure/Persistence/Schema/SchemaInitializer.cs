namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public sealed class SchemaInitializer(IEnumerable<ISchemaMigrator> migrators)
{
    public async Task MigrateAsync(CancellationToken cancellationToken = default)
    {
        var ordered = migrators.OrderBy(m => m.Order).ToList();
        foreach (var migrator in ordered)
        {
            var unknown = await migrator.UnknownAppliedMigrationsAsync(cancellationToken);
            if (unknown.Count > 0)
            {
                throw new InvalidOperationException(
                    $"The database has migrations this version does not know ({migrator.HistoryTable}: {string.Join(", ", unknown.Take(3))}). "
                    + "Databases created before 1.0.0 are not supported: start with a new database and move campaigns with export and import.");
            }
        }

        foreach (var migrator in ordered)
        {
            await migrator.MigrateAsync(cancellationToken);
        }
    }
}
