using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Core.Infrastructure.Catalog;

public sealed record CachedTranslation(int Order, string Source, string Language, string TargetSource, JsonElement Patch);

public sealed class CatalogTranslationCache(IServiceScopeFactory scopes) : ICatalogTranslationCache
{
    private volatile IReadOnlyDictionary<(string Type, string Index), IReadOnlyList<CachedTranslation>> _rows =
        new Dictionary<(string Type, string Index), IReadOnlyList<CachedTranslation>>();

    public bool IsEmpty => _rows.Count == 0;

    public IReadOnlyList<CachedTranslation> For(string type, string index) =>
        _rows.TryGetValue((type, index), out var rows) ? rows : [];

    public async Task ReloadAsync(CancellationToken cancellationToken = default)
    {
        using var scope = scopes.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var rows = await db.CatalogTranslations.AsNoTracking()
            .Join(db.ContentPacks.AsNoTracking(), t => t.Source, p => p.Id, (t, p) => new { Row = t, p.ImportedAt })
            .ToListAsync(cancellationToken);
        _rows = rows
            .OrderBy(r => r.ImportedAt)
            .ThenBy(r => r.Row.Source, StringComparer.Ordinal)
            .Select((r, order) => (r.Row, Cached: new CachedTranslation(order, r.Row.Source, r.Row.Language, r.Row.TargetSource, Parse(r.Row.Json))))
            .GroupBy(r => (r.Row.ElementType, r.Row.ElementIndex))
            .ToDictionary(g => g.Key, g => (IReadOnlyList<CachedTranslation>)g.Select(r => r.Cached).ToList());
    }

    private static JsonElement Parse(string json)
    {
        using var document = JsonDocument.Parse(json);
        return document.RootElement.Clone();
    }
}
