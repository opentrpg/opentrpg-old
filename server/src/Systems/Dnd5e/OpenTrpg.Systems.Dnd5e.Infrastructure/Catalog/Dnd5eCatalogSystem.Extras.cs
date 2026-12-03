using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private const string ExtrasResource = "OpenTrpg.Systems.Dnd5e.opentrpg-extras.pack.json";

    public async Task<bool> ImportExtrasPackAsync(CancellationToken cancellationToken = default)
    {
        PackJson pack;
        await using (var stream = typeof(Dnd5eCatalogSystem).Assembly.GetManifestResourceStream(ExtrasResource)
            ?? throw new InvalidOperationException($"The bundled pack '{ExtrasResource}' is not embedded."))
        {
            pack = await DeserializeAsync(stream, cancellationToken);
        }

        var version = pack.Version?.Trim() ?? string.Empty;
        if (await db.ContentPacks.AnyAsync(x => x.Id == Dnd5eCatalogSources.Extras && x.Version == version, cancellationToken))
        {
            return false;
        }

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var result = await ImportAsync(pack, null, cancellationToken, Dnd5eCatalogSources.Extras);
        var now = clock.UtcNow;
        var counts = JsonSerializer.Serialize(result.Counts);
        var updated = await db.ContentPacks.Where(x => x.Id == Dnd5eCatalogSources.Extras).ExecuteUpdateAsync(
            set => set.SetProperty(x => x.Name, result.Name)
                .SetProperty(x => x.Version, result.Version)
                .SetProperty(x => x.FormatVersion, result.FormatVersion)
                .SetProperty(x => x.ImportedAt, now)
                .SetProperty(x => x.CountsJson, counts),
            cancellationToken);
        if (updated == 0)
        {
            db.ContentPacks.Add(new ContentPack
            {
                Id = Dnd5eCatalogSources.Extras,
                SystemId = Dnd5eCatalogSources.SystemId,
                Name = result.Name,
                Version = result.Version,
                FormatVersion = result.FormatVersion,
                ImportedAt = now,
                CountsJson = counts,
            });
            await db.SaveChangesAsync(cancellationToken);
        }

        await transaction.CommitAsync(cancellationToken);
        db.ChangeTracker.Clear();
        logger.LogInformation("Bundled pack {PackId} {Version} imported", Dnd5eCatalogSources.Extras, result.Version);
        return true;
    }
}
