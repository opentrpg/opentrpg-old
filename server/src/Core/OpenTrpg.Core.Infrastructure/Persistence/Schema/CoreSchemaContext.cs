using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public sealed class CoreSchemaContext(DbContextOptions<CoreSchemaContext> options) : AppDbContext(options, [])
{
    public const string HistoryTable = "__EFMigrationsHistory";

    public const string BaselineMigrationId = "20261203000001_InitialCoreSchema";
}
