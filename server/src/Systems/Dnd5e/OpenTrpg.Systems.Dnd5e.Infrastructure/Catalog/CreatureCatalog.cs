using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class CreatureCatalog(AppDbContext db, CatalogScopeContext scope, IContentTextSource texts) : ICreatureCatalog
{
    internal static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    private List<Entry>? _all;

    private Dictionary<string, CreatureDto>? _base;

    public Task<IReadOnlyList<CreatureDto>> ListAsync(CancellationToken cancellationToken = default) =>
        ListMatchingAsync(null, cancellationToken);

    public async Task<IReadOnlyList<CreatureDto>> ListMatchingAsync(string? search, CancellationToken cancellationToken = default)
    {
        var all = await AllAsync(cancellationToken);
        return all
            .Where(e => scope.Allows(e.Creature.Source) && BaseOf(e) is null)
            .Where(e => search is null || e.SearchText.Contains(search, StringComparison.Ordinal))
            .Select(e => e.Creature)
            .ToList();
    }

    public async Task<CreatureDto?> FindAsync(string index, CancellationToken cancellationToken = default)
    {
        var entry = (await AllAsync(cancellationToken)).FirstOrDefault(e => string.Equals(e.Creature.Index, index, StringComparison.OrdinalIgnoreCase));
        if (entry is null)
        {
            return null;
        }

        return BaseOf(entry) is { } found
            ? found with { Index = entry.Creature.Index, SameAs = found.Index, CompanionOnly = entry.Creature.CompanionOnly }
            : entry.Creature;
    }

    public static CreatureDto? ToDto(CreatureDefinition row, ContentTexts texts)
    {
        try
        {
            var t = texts.For(row.Source, row.LocalizedJson);
            return JsonSerializer.Deserialize<CreatureDto>(row.DataJson, JsonOptions) is { } creature
                ? creature with
                {
                    Index = row.Index,
                    Name = t.Text("name", row.Name),
                    Type = row.Type,
                    Subtype = t.NullableText("subtype", row.Subtype),
                    Description = Paragraphs(t, creature.Description),
                    Senses = t.Map("senses", creature.Senses),
                    Languages = t.Text("languages", creature.Languages),
                    Traits = [.. creature.Traits.Select(a => CreatureTexts.Trait(a, texts, row.Source))],
                    Actions = CreatureTexts.Actions(creature.Actions, texts, row.Source),
                    Reactions = CreatureTexts.Actions(creature.Reactions, texts, row.Source),
                    LegendaryActions = CreatureTexts.Actions(creature.LegendaryActions, texts, row.Source),
                    Language = t.Language,
                    Original = t.Original,
                    CompanionOnly = row.CompanionOnly,
                    SameAs = null,
                    Source = row.Source,
                    Provenance = CatalogProvenance.Parse(row.ProvenanceJson),
                }
                : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }

    private static string DataJson(CreatureDto creature)
    {
        var node = JsonSerializer.SerializeToNode(creature, JsonOptions)!.AsObject();
        node.Remove("language");
        node.Remove("original");
        return node.ToJsonString(JsonOptions);
    }

    private static string? Paragraphs(TextResolution t, string? description) =>
        t.Paragraphs("description", description?.Split("\n\n") ?? []) is { Count: > 0 } paragraphs ? string.Join("\n\n", paragraphs) : null;

    public static CreatureDefinition ToRow(CreatureDto creature, string source, string? provenanceJson, string localizedJson, string? sameAs = null) => new()
    {
        Index = creature.Index,
        Name = creature.Name,
        LocalizedJson = localizedJson,
        Type = creature.Type,
        Subtype = creature.Subtype,
        Size = creature.Size,
        ChallengeRating = creature.ChallengeRating,
        DataJson = DataJson(creature with { Source = source, SameAs = null }),
        Source = source,
        ProvenanceJson = provenanceJson,
        CompanionOnly = creature.CompanionOnly,
        SameAs = sameAs,
    };

    private CreatureDto? BaseOf(Entry entry) =>
        entry.SameAs is { } target && entry.Creature.Source != Dnd5eCatalogSources.Srd && _base!.TryGetValue(target, out var found) ? found : null;

    private async Task<List<Entry>> AllAsync(CancellationToken cancellationToken)
    {
        if (_all is null)
        {
            var rows = await db.Set<CreatureDefinition>().AsNoTracking().ToListAsync(cancellationToken);
            var resolved = await texts.GetAsync(cancellationToken);
            _all = rows
                .Select(r => ToDto(r, resolved) is { } creature ? new Entry(creature, r.SameAs, r.SearchText) : null)
                .OfType<Entry>()
                .OrderBy(e => e.Creature.Name, StringComparer.OrdinalIgnoreCase)
                .ToList();
            _base = _all.Where(e => e.Creature.Source == Dnd5eCatalogSources.Srd)
                .ToDictionary(e => e.Creature.Index, e => e.Creature, StringComparer.Ordinal);
        }

        return _all;
    }

    private sealed record Entry(CreatureDto Creature, string? SameAs, string SearchText);
}
