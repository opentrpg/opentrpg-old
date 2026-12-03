using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem(
    AppDbContext db,
    IDateTimeProvider clock,
    ICatalogTranslationStore translationStore,
    ICatalogSearchIndex searchIndex,
    ILogger<Dnd5eCatalogSystem> logger) : IDnd5eCatalogSystem
{
    public const int MaxErrors = 100;

    internal static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        UnmappedMemberHandling = JsonUnmappedMemberHandling.Disallow,
        ReadCommentHandling = JsonCommentHandling.Skip,
        AllowTrailingCommas = true,
        MaxDepth = 32,
    };

    public IReadOnlyList<string> DefinitionTypes { get; } =
    [
        "classes", "classLevels", "subclasses", "subclassLevels", "features", "races", "subraces", "traits", "spells", "backgrounds",
        "items", "optionSets", "options", "levelChoiceRules", "trinkets", "rollTables", "creatures", "conditions", "rules", "reference",
    ];

    public bool IsReservedSource(string id) => Dnd5eCatalogSources.IsReserved(id);

    public async Task LoadBasePackAsync(CancellationToken cancellationToken = default) =>
        await ImportBasePackAsync(cancellationToken);

    public async Task<bool> ImportBasePackAsync(CancellationToken cancellationToken = default)
    {
        PackJson pack;
        await using (var stream = SrdBasePack.Open())
        {
            pack = await DeserializeAsync(stream, cancellationToken);
        }

        var version = pack.Version?.Trim() ?? string.Empty;
        if (await db.ContentPacks.AnyAsync(x => x.Id == Dnd5eCatalogSources.Srd && x.IsBase && x.Version == version, cancellationToken))
        {
            return false;
        }

        var stopwatch = System.Diagnostics.Stopwatch.StartNew();
        PackImportResult result;
        await using (var transaction = await db.Database.BeginTransactionAsync(cancellationToken))
        {
            result = await ImportAsync(pack, Dnd5eCatalogSources.Srd, cancellationToken);
            await db.ContentPacks.Where(x => x.Id == Dnd5eCatalogSources.Srd).ExecuteDeleteAsync(cancellationToken);
            db.ContentPacks.Add(new ContentPack
            {
                Id = Dnd5eCatalogSources.Srd,
                SystemId = Dnd5eCatalogSources.SystemId,
                Name = result.Name,
                Version = result.Version,
                FormatVersion = result.FormatVersion,
                Edition = result.Edition,
                ReleasedOn = result.ReleasedOn,
                IsBase = true,
                ImportedAt = clock.UtcNow,
                CountsJson = JsonSerializer.Serialize(result.Counts),
                ElementsJson = result.ElementsJson,
                Language = result.Language,
                LocalizedJson = result.LocalizedJson,
            });
            await db.SaveChangesAsync(cancellationToken);
            db.ChangeTracker.Clear();
            await searchIndex.RebuildAsync([Dnd5eCatalogSources.Srd], cancellationToken);
            await transaction.CommitAsync(cancellationToken);
        }

        db.ChangeTracker.Clear();
        logger.LogInformation(
            "SRD base pack {Version} imported in {ElapsedMs} ms: {Counts}",
            result.Version,
            stopwatch.ElapsedMilliseconds,
            string.Join(", ", result.Counts.Select(c => $"{c.Key}={c.Value}")));
        return true;
    }

    public async Task<PackImportResult> ImportPackAsync(Stream json, CancellationToken cancellationToken = default) =>
        await ImportAsync(await DeserializeAsync(json, cancellationToken), null, cancellationToken);

    public async Task<PackChangePlan> PlanPackAsync(Stream json, CancellationToken cancellationToken = default)
    {
        var (validator, rows) = await ValidateAsync(await DeserializeAsync(json, cancellationToken), null, cancellationToken);
        return validator.Kind == ContentPackKind.Translation
            ? TranslationPlan(validator)
            : await WithUntranslatedAsync((await ChangesAsync(validator, cancellationToken)).Plan, validator, rows, cancellationToken);
    }

    private async Task<(ContentPackValidator Validator, ContentPackRows Rows)> ValidateAsync(PackJson pack, string? baseId, CancellationToken cancellationToken)
    {
        var reach = new HashSet<string>(StringComparer.Ordinal) { Dnd5eCatalogSources.Srd };
        reach.UnionWith((pack.Requires ?? []).OfType<string>().Select(r => r.Trim()));
        reach.UnionWith(TranslationTargets.Sources(pack));
        var ownId = pack.Id?.Trim() ?? string.Empty;
        reach.Add(ownId);
        var context = await LoadContextAsync(reach, ownId, cancellationToken) with
        {
            BaseId = baseId,
            ItemContents = baseId is null ? SrdBasePack.ItemContents : null,
            Translations = pack.Kind?.Trim() == nameof(ContentPackKind.Translation) ? await LoadTranslationTargetsAsync(pack, cancellationToken) : null,
        };
        var validator = new ContentPackValidator(context);
        var rows = validator.Validate(pack);
        if (validator.Id.Length > 0)
        {
            await CheckCollisionsAsync(validator, cancellationToken);
        }

        if (validator.Errors.Count > 0)
        {
            throw Invalid(validator.Errors);
        }

        return (validator, rows);
    }

    private async Task<PackImportResult> ImportAsync(PackJson pack, string? baseId, CancellationToken cancellationToken)
    {
        var (validator, rows) = await ValidateAsync(pack, baseId, cancellationToken);
        if (validator.Kind == ContentPackKind.Translation)
        {
            return await ImportTranslationAsync(validator, cancellationToken);
        }

        var id = validator.Id;
        var now = clock.UtcNow;
        var counts = rows.Counts();
        var changes = baseId is null ? await ChangesAsync(validator, cancellationToken) : null;

        var autoDetectChanges = db.ChangeTracker.AutoDetectChangesEnabled;
        db.ChangeTracker.AutoDetectChangesEnabled = false;
        try
        {
            if (changes is not null)
            {
                await ApplyChangesAsync(id, changes, now, cancellationToken);
            }

            await WriteAsync(id, rows, baseId is not null, now, cancellationToken);
            await translationStore.ReplaceAsync(id, [], cancellationToken);
        }
        finally
        {
            db.ChangeTracker.Clear();
            db.ChangeTracker.AutoDetectChangesEnabled = autoDetectChanges;
        }

        return new PackImportResult(id, validator.Name, validator.Version, counts)
        {
            FormatVersion = ContentPackValidator.CurrentFormatVersion,
            Requires = validator.Requires,
            Edition = validator.Edition,
            ReleasedOn = validator.ReleasedOn,
            ElementsJson = ContentPackElements.Serialize(validator.Elements),
            Language = validator.Language,
            LocalizedJson = validator.LocalizedJson,
        };
    }
}
