using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public sealed class SchemaInitializer(AppDbContext db, IEnumerable<ISchemaMigrator> migrators)
{
    public async Task MigrateAsync(CancellationToken cancellationToken = default)
    {
        var ordered = migrators.OrderBy(m => m.Order).ToList();
        await LegacyHistoryBootstrap.RunAsync(db.Database.GetDbConnection(), ordered, cancellationToken);
        foreach (var migrator in ordered)
        {
            await migrator.MigrateAsync(cancellationToken);
        }
    }
}
