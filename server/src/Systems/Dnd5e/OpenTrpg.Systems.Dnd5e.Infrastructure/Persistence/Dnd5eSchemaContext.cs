using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence;

public sealed class Dnd5eSchemaContext(DbContextOptions<Dnd5eSchemaContext> options)
    : AppDbContext(options, [new Dnd5eModelConfigurator()])
{
    public const string HistoryTable = "__EFMigrationsHistory_Dnd5e";

    public const string BaselineMigrationId = "20261203000001_InitialDnd5eSchema";

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        var coreTables = modelBuilder.Model.GetEntityTypes()
            .Where(e => e.ClrType.Assembly.GetName().Name?.StartsWith("OpenTrpg.Core", StringComparison.Ordinal) == true)
            .Select(e => e.GetTableName())
            .Where(t => t is not null)
            .ToHashSet(StringComparer.Ordinal);
        foreach (var entityType in modelBuilder.Model.GetEntityTypes().Where(e => coreTables.Contains(e.GetTableName())))
        {
            entityType.SetIsTableExcludedFromMigrations(true);
        }
    }
}
