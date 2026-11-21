using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Domain.Users;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Application.Archive;

/// <summary>A content pack named by the archive and whether this server has it.</summary>
/// <param name="Status"><c>ok</c>, <c>missing</c> (not in this server) or <c>version</c> (another version is installed).</param>
public sealed record ArchivePackStatusDto(string Id, string Name, string Version, string Status, string? InstalledVersion);

/// <summary>Preview of a campaign archive (<c>dryRun=true</c>): nothing is written.</summary>
/// <param name="Counts">Rows per kind of data that the import creates.</param>
/// <param name="SizeBytes">Size of the archive.</param>
/// <param name="UncompressedBytes">Size of its entries once uncompressed.</param>
/// <param name="MissingPacks">True when some pack of <paramref name="ContentPacks"/> is missing: the import needs <c>allowMissingPacks=true</c>.</param>
public sealed record CampaignArchivePreviewDto(
    string Name,
    string SystemId,
    string SystemName,
    string? ServerVersion,
    DateTimeOffset? ExportedAt,
    IReadOnlyDictionary<string, int> Counts,
    IReadOnlyList<ArchivePackStatusDto> ContentPacks,
    bool MissingPacks,
    int UnassignedCharacters,
    long SizeBytes,
    long UncompressedBytes,
    IReadOnlyList<string> Warnings);

/// <summary>The campaign created by an import: always a new one, owned by the importer.</summary>
public sealed record CampaignArchiveImportResultDto(
    Guid CampaignId,
    string Name,
    string SystemId,
    int UnassignedCharacters,
    IReadOnlyDictionary<string, int> Counts,
    IReadOnlyList<string> Warnings);

/// <summary>Answer of the import: the preview in a dry run, otherwise the preview and the new campaign.</summary>
public sealed record CampaignArchiveImportOutcome(CampaignArchivePreviewDto Preview, CampaignArchiveImportResultDto? Result);

/// <summary>
/// Imports a <c>.otrpg</c> archive as a <b>new</b> campaign of the importer (never merged with an existing one): every id
/// is new and every reference is rewritten. The whole archive is read and checked first (entries, sizes, hashes, file
/// types by their bytes, JSON, references); a dry run stops there. The real import then stores the files and saves
/// everything in one transaction; if anything fails, the stored files are deleted and nothing is left behind.
/// The characters come without player (<see cref="Character.PreviousOwnerName"/> as a hint) and the secret messages
/// wait for their character to be assigned.
/// </summary>
public sealed class ImportCampaignHandler(
    IUserRepository users,
    IGameSystemRegistry systems,
    IContentPackRepository packs,
    ICampaignArchiveStore store,
    IEnumerable<ICampaignArchiveContributor> contributors,
    IFileStorage storage,
    ICampaignArchiveLimits limits,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    FileCleanup cleanup,
    ILogger<ImportCampaignHandler> logger)
{
    /// <param name="archive">The uploaded archive: a seekable stream of at most <see cref="ICampaignArchiveLimits.MaxArchiveBytes"/>.</param>
    public async Task<CampaignArchiveImportOutcome> HandleAsync(
        Guid currentUserId, bool isAdmin, Stream archive, bool dryRun, bool allowMissingPacks, CancellationToken cancellationToken = default)
    {
        var user = await users.GetByIdAsync(currentUserId, cancellationToken) ?? throw AppException.Unauthorized("La sesión no es válida.");
        if (!user.IsActive)
        {
            throw AppException.Forbidden("Tu cuenta está desactivada.");
        }

        if (archive.Length > limits.MaxArchiveBytes)
        {
            throw AppException.PayloadTooLarge($"El archivo supera el tamaño máximo ({limits.MaxArchiveBytes / (1024 * 1024)} MB).");
        }

        using var reader = CampaignArchiveReader.Open(archive, limits);
        try
        {
            var plan = await PlanAsync(reader, user, isAdmin, cancellationToken);
            var preview = plan.Preview(archive.Length, reader.DeclaredUncompressedBytes);
            if (dryRun)
            {
                return new CampaignArchiveImportOutcome(preview, null);
            }

            if (preview.MissingPacks && !allowMissingPacks)
            {
                throw AppException.Validation(
                    "allowMissingPacks",
                    "Faltan en este servidor paquetes de contenido que usa la campaña. Impórtalos antes o confirma la importación sin ellos.",
                    "missing-packs");
            }

            var result = await SaveAsync(plan, user, cancellationToken);
            return new CampaignArchiveImportOutcome(preview, result);
        }
        catch (DomainException exception)
        {
            throw CampaignArchiveErrors.Invalid(exception.Message);
        }
    }

    private async Task<ImportPlan> PlanAsync(CampaignArchiveReader reader, User user, bool isAdmin, CancellationToken cancellationToken)
    {
        var manifest = reader.ReadJson(CampaignArchiveFormat.ManifestEntry, required: true)!;
        if (ArchiveJson.OptionalString(manifest, "format", 64) != CampaignArchiveFormat.Format)
        {
            throw CampaignArchiveErrors.Invalid("El archivo no es un archivo de campaña de OpenTRPG.");
        }

        if (ArchiveJson.OptionalInt(manifest, "version") != CampaignArchiveFormat.Version)
        {
            throw CampaignArchiveErrors.Invalid("Versión del archivo de campaña no admitida.");
        }

        var systemId = ArchiveJson.String(manifest, "systemId", Campaign.SystemIdMaxLength);
        var system = systems.Find(systemId) ?? throw CampaignArchiveErrors.UnknownSystem(systemId);

        var now = clock.UtcNow;
        var data = reader.ReadJson(CampaignArchiveFormat.CampaignEntry, required: true)!;
        var systemData = reader.ReadJson(CampaignArchiveFormat.SystemEntry(system.Id), required: false);
        var details = ArchiveJson.Object(data, "campaign");

        var campaign = Campaign.Create(
            ArchiveJson.String(details, "name", Campaign.NameMaxLength),
            ArchiveJson.OptionalString(details, "description", Campaign.DescriptionMaxLength),
            user.Id,
            now,
            ArchiveJson.OptionalString(details, "timeZoneId", 64) is { } zone && CampaignSchedule.IsValidTimeZone(zone) ? zone : null,
            system.Id);
        var offsets = details["reminderOffsetsMinutes"] is JsonArray list
            ? list.Select(o => o is JsonValue v && v.TryGetValue<int>(out var minutes) ? minutes : throw CampaignArchiveErrors.Invalid("Los avisos de la campaña no son válidos.")).ToList()
            : null;
        campaign.UpdateSettings(
            user.Id,
            null,
            offsets is not null && CampaignSchedule.AreValidOffsets(offsets) ? offsets : null,
            now,
            ArchiveJson.OptionalBool(details, "playersCanTakeFromStash"));
        if (ArchiveJson.OptionalLong(details, "stashMoney") is { } stash && stash > 0)
        {
            campaign.AdjustStashGold(stash, now);
        }

        var members = ArchiveJson.Objects(data, "members")
            .Select(m => new ArchiveMember(
                ArchiveJson.String(m, "exportId", 16),
                ArchiveJson.OptionalString(m, "displayName", User.DisplayNameMaxLength) ?? string.Empty,
                ArchiveJson.OptionalString(m, "role", 16)))
            .ToList();
        var context = new CampaignArchiveImportContext(campaign.Id, user.Id, now, members);

        var plan = new ImportPlan(campaign, context, system.Id, system.Info.Name)
        {
            ServerVersion = ArchiveJson.OptionalString(manifest, "serverVersion", 64),
            ExportedAt = ArchiveJson.OptionalDate(manifest, "exportedAt"),
        };

        await PlanPacksAsync(plan, manifest, cancellationToken);
        PlanFiles(plan, reader, data);
        await PlanDocumentsAsync(plan, reader, data, isAdmin, cancellationToken);

        plan.Entities.AddRange(await store.BuildAsync(ArchiveJson.OptionalObject(data, "tables") ?? [], context, cancellationToken));
        PlanFogs(plan, reader, data);

        if (systemData is not null)
        {
            var contributor = contributors.FirstOrDefault(c => string.Equals(c.SystemId, system.Id, StringComparison.Ordinal));
            if (contributor is null)
            {
                context.Warn("Este servidor no sabe leer los datos propios del sistema de juego del archivo; se importan solo los del núcleo.");
            }
            else
            {
                plan.Entities.AddRange(await contributor.ImportAsync(systemData, context, cancellationToken));
            }
        }

        // Reminders are not exported: they are generated again for the sessions still to come.
        foreach (var session in plan.Entities.OfType<GameSession>())
        {
            session.SyncReminders(campaign.ReminderOffsetsMinutes, now);
        }

        return plan;
    }

    private async Task PlanPacksAsync(ImportPlan plan, JsonObject manifest, CancellationToken cancellationToken)
    {
        var installed = (await packs.ListBySystemAsync(plan.SystemId, cancellationToken)).ToDictionary(p => p.Id, StringComparer.Ordinal);
        foreach (var pack in ArchiveJson.Objects(manifest, "contentPacks"))
        {
            var id = ArchiveJson.String(pack, "id", ContentPack.IdMaxLength);
            var version = ArchiveJson.OptionalString(pack, "version", ContentPack.VersionMaxLength) ?? string.Empty;
            var name = ArchiveJson.OptionalString(pack, "name", ContentPack.NameMaxLength) ?? id;
            if (plan.Packs.Any(p => p.Id == id))
            {
                continue;
            }

            if (!installed.TryGetValue(id, out var local))
            {
                plan.Packs.Add(new ArchivePackStatusDto(id, name, version, "missing", null));
                continue;
            }

            plan.Packs.Add(new ArchivePackStatusDto(id, name, version, local.Version == version ? "ok" : "version", local.Version));
            if (!local.IsBase)
            {
                plan.EnabledPacks.Add(id);
            }
        }

        if (plan.Packs.Any(p => p.Status == "missing"))
        {
            plan.Context.Warn(
                "Faltan paquetes de contenido: lo que los personajes eligieron de ellos aparecerá como contenido de un paquete desactivado para sustituirlo, y los objetos de su catálogo quedan como objetos hechos a mano con su nombre.");
        }

        if (plan.Packs.Any(p => p.Status == "version"))
        {
            plan.Context.Warn("Algunos paquetes de contenido tienen otra versión en este servidor; revisa los personajes tras importar.");
        }
    }

    private void PlanFiles(ImportPlan plan, CampaignArchiveReader reader, JsonObject data)
    {
        foreach (var row in ArchiveJson.Objects(data, "files"))
        {
            var oldId = ArchiveJson.Guid(row, "id");
            if (!EnumNames.TryParse<FileKind>(ArchiveJson.OptionalString(row, "kind", 32), out var kind) || !kind.BelongsToCampaign())
            {
                throw CampaignArchiveErrors.Invalid("Un fichero de la campaña tiene un tipo no válido.");
            }

            var sha = ArchiveJson.String(row, "sha256", StoredFile.Sha256Length);
            var checkedFile = CheckFile(reader, sha, kind);
            var fileName = CleanFileName(ArchiveJson.OptionalString(row, "fileName", 4096), FileContent.ExtensionFor(checkedFile.ContentType));
            plan.Files.Add(new PendingFile(plan.Context.MapNew("files", oldId), plan.Campaign.Id, kind, fileName, checkedFile));
        }

        plan.Context.Count("files", plan.Files.Count);
    }

    private async Task PlanDocumentsAsync(ImportPlan plan, CampaignArchiveReader reader, JsonObject data, bool isAdmin, CancellationToken cancellationToken)
    {
        var rows = ArchiveJson.Objects(data, "libraryDocuments").ToList();
        if (rows.Count == 0)
        {
            return;
        }

        var library = await store.ListLibraryDocumentsAsync(cancellationToken);
        var skipped = 0;
        foreach (var row in rows)
        {
            var oldId = ArchiveJson.Guid(row, "id");
            var title = ArchiveJson.OptionalString(row, "title", LibraryDocument.TitleMaxLength) ?? "Documento";
            var isSystem = ArchiveJson.OptionalBool(row, "isSystem") ?? false;
            var file = ArchiveJson.OptionalObject(row, "file");
            var sha = file is null ? null : ArchiveJson.OptionalString(file, "sha256", StoredFile.Sha256Length);

            // The same document already in this library (same bytes, or the system document with the same title) is reused.
            var existing = library.FirstOrDefault(d => sha is not null && d.Sha256 == sha)
                ?? (isSystem ? library.FirstOrDefault(d => d.IsSystem && string.Equals(d.Title, title, StringComparison.Ordinal)) : null);
            if (existing is not null)
            {
                plan.Context.MapExisting("libraryDocuments", oldId, existing.DocumentId);
                continue;
            }

            // A new document goes to the library of the whole instance: only an administrator may add it.
            if (isSystem || sha is null || !isAdmin || !reader.Has(CampaignArchiveFormat.FileEntry(sha)))
            {
                skipped++;
                continue;
            }

            var checkedFile = CheckFile(reader, sha, FileKind.LibraryDocument);
            var fileId = Guid.NewGuid();
            var fileName = CleanFileName(ArchiveJson.OptionalString(file!, "fileName", 4096), FileContent.ExtensionFor(checkedFile.ContentType));
            plan.Files.Add(new PendingFile(fileId, null, FileKind.LibraryDocument, fileName, checkedFile));
            var category = EnumNames.TryParse<LibraryCategory>(ArchiveJson.OptionalString(row, "category", 32), out var parsed) ? parsed : LibraryCategory.Other;
            var document = LibraryDocument.Create(
                title,
                ArchiveJson.OptionalString(row, "description", LibraryDocument.DescriptionMaxLength),
                category,
                fileId,
                isSystem: false,
                plan.Context.ImporterUserId,
                plan.Context.Now);
            plan.Documents.Add(document);
            plan.Context.MapExisting("libraryDocuments", oldId, document.Id);
        }

        if (skipped > 0)
        {
            plan.Context.Warn(
                $"{skipped} documento(s) recomendado(s) no están en la biblioteca de este servidor y solo un administrador puede añadirlos: no se importan.");
        }
    }

    private void PlanFogs(ImportPlan plan, CampaignArchiveReader reader, JsonObject data)
    {
        var maps = plan.Entities.OfType<Map>().ToDictionary(m => m.Id);
        var withFog = new HashSet<Guid>();
        foreach (var row in ArchiveJson.Objects(data, "fogs"))
        {
            var mapId = plan.Context.Require("maps", ArchiveJson.Guid(row, "mapId"));
            if (!withFog.Add(mapId))
            {
                throw CampaignArchiveErrors.Invalid("Un mapa tiene dos nieblas.");
            }

            var sha = ArchiveJson.String(row, "sha256", StoredFile.Sha256Length);
            var path = reader.Extract(sha);
            if (new FileInfo(path).Length > MapFog.MaxBytes)
            {
                throw CampaignArchiveErrors.Invalid("Una máscara de niebla supera el tamaño máximo.");
            }

            var png = File.ReadAllBytes(path);
            using var stream = new MemoryStream(png, writable: false);
            var size = FileContent.Detect(stream) == DetectedFileType.Png ? ImageHeaderReader.Read(stream, DetectedFileType.Png) : null;
            if (size is null || size.Value.Width != ArchiveJson.OptionalInt(row, "widthPx") || size.Value.Height != ArchiveJson.OptionalInt(row, "heightPx"))
            {
                throw CampaignArchiveErrors.Invalid("Una máscara de niebla no es una imagen PNG válida.");
            }

            plan.Fogs.Add(MapFog.Create(mapId, png, size.Value.Width, size.Value.Height));
        }

        // The maps say whether they have fog: it must match the masks that came with them.
        foreach (var (id, map) in maps)
        {
            if (map.HasFog && !withFog.Contains(id))
            {
                map.RemoveFog(plan.Context.Now);
            }
            else if (!map.HasFog && withFog.Contains(id))
            {
                map.MarkFogChanged(plan.Context.Now);
            }
        }

        plan.Context.Count("fogs", plan.Fogs.Count);
    }

    /// <summary>
    /// Extracts a file (hash checked) and checks its type by its bytes, never by its name: images must be PNG, JPEG or
    /// WebP with a readable size, documents PDF, as for an upload of that kind.
    /// </summary>
    private CheckedFile CheckFile(CampaignArchiveReader reader, string sha256, FileKind kind)
    {
        var path = reader.Extract(sha256);
        using var stream = File.OpenRead(path);
        if (stream.Length == 0 || stream.Length > storage.MaxUploadBytes)
        {
            throw CampaignArchiveErrors.Invalid("Un fichero de la campaña está vacío o supera el tamaño máximo de subida.");
        }

        var detected = FileContent.Detect(stream);
        var contentType = FileContent.ContentTypeFor(kind, detected)
            ?? throw CampaignArchiveErrors.Invalid($"Un fichero de la campaña no es del tipo que dice ser. {FileContent.NotAllowedMessage(kind)}");
        ImageSize? size = null;
        if (contentType.StartsWith("image/", StringComparison.Ordinal))
        {
            size = ImageHeaderReader.Read(stream, detected!.Value)
                ?? throw CampaignArchiveErrors.Invalid("Una imagen de la campaña no es válida o está dañada.");
        }

        return new CheckedFile(path, contentType, size);
    }

    private async Task<CampaignArchiveImportResultDto> SaveAsync(ImportPlan plan, User user, CancellationToken cancellationToken)
    {
        var context = plan.Context;
        var saved = new List<string>();
        try
        {
            var stored = new List<StoredFile>();
            foreach (var file in plan.Files)
            {
                await using var content = File.OpenRead(file.Checked.Path);
                var location = await storage.SaveAsync(file.Id, FileContent.ExtensionFor(file.Checked.ContentType), content, context.Now, cancellationToken);
                saved.Add(location.StoragePath);
                stored.Add(StoredFile.Create(
                    file.Id,
                    file.CampaignId,
                    user.Id,
                    file.FileName,
                    file.Checked.ContentType,
                    location.SizeBytes,
                    location.Sha256,
                    file.Kind,
                    location.StoragePath,
                    file.Checked.Size?.Width,
                    file.Checked.Size?.Height,
                    context.Now));
            }

            store.Stage([plan.Campaign]);
            store.Stage(stored);
            store.Stage(plan.Documents);
            store.Stage(plan.Entities);
            store.Stage(plan.Fogs);
            store.Stage(plan.EnabledPacks.Select(id => new CampaignContentPack
            {
                CampaignId = plan.Campaign.Id,
                PackId = id,
                EnabledAt = context.Now,
                EnabledByUserId = user.Id,
            }));
            await unitOfWork.SaveChangesAsync(cancellationToken);
        }
        catch
        {
            // Nothing was saved in the database: the files stored for it go too.
            await cleanup.DeleteFromDiskAsync(saved);
            throw;
        }

        logger.LogInformation(
            "User {UserId} imported campaign {CampaignId} ({Files} files, {Entities} rows).", user.Id, plan.Campaign.Id, plan.Files.Count, plan.Entities.Count);
        return new CampaignArchiveImportResultDto(plan.Campaign.Id, plan.Campaign.Name, plan.SystemId, plan.UnassignedCharacters, context.Counts, context.Warnings);
    }

    /// <summary>The base name without folders or control characters, at most 255 characters; never empty.</summary>
    private static string CleanFileName(string? fileName, string extension)
    {
        var name = (fileName ?? string.Empty).Replace('\\', '/');
        name = name[(name.LastIndexOf('/') + 1)..];
        name = new string(name.Where(c => !char.IsControl(c)).ToArray()).Trim();
        if (name.Length > StoredFile.FileNameMaxLength)
        {
            name = name[^StoredFile.FileNameMaxLength..];
        }

        return name.Length == 0 ? "fichero" + extension : name;
    }

    private sealed record CheckedFile(string Path, string ContentType, ImageSize? Size);

    private sealed record PendingFile(Guid Id, Guid? CampaignId, FileKind Kind, string FileName, CheckedFile Checked);

    private sealed class ImportPlan(Campaign campaign, CampaignArchiveImportContext context, string systemId, string systemName)
    {
        public Campaign Campaign { get; } = campaign;

        public CampaignArchiveImportContext Context { get; } = context;

        public string SystemId { get; } = systemId;

        public string? ServerVersion { get; init; }

        public DateTimeOffset? ExportedAt { get; init; }

        public List<ArchivePackStatusDto> Packs { get; } = [];

        public List<string> EnabledPacks { get; } = [];

        public List<PendingFile> Files { get; } = [];

        public List<LibraryDocument> Documents { get; } = [];

        public List<object> Entities { get; } = [];

        public List<MapFog> Fogs { get; } = [];

        public int UnassignedCharacters => Entities.OfType<Character>().Count(c => c.IsAwaitingAssignment);

        public CampaignArchivePreviewDto Preview(long sizeBytes, long uncompressedBytes) => new(
            Campaign.Name,
            SystemId,
            systemName,
            ServerVersion,
            ExportedAt,
            Context.Counts,
            Packs,
            Packs.Any(p => p.Status == "missing"),
            UnassignedCharacters,
            sizeBytes,
            uncompressedBytes,
            Context.Warnings);
    }
}
