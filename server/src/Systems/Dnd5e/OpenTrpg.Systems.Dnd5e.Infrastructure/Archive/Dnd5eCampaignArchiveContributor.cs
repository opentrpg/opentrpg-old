using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Infrastructure.Archive;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using static OpenTrpg.Core.Infrastructure.Archive.ArchiveColumnKind;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Archive;

/// <summary>
/// The D&amp;D 5e part of the campaign archive (<c>system/dnd5e.json</c>): the campaign rules and the 5e sheet of every
/// character (classes, choices, proficiencies, spells, slots, resources, overrides and companions), with the same
/// table machinery as the core. Catalog content (classes, spells, packs…) travels by index only, never its text.
/// </summary>
internal sealed class Dnd5eCampaignArchiveContributor(AppDbContext db) : ICampaignArchiveContributor
{
    public const string Rules = "rules";
    public const string Sheets = "sheets";

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    /// <summary>The archived tables of the module, in build order.</summary>
    public static IReadOnlyList<ArchiveTable> Tables { get; } =
    [
        new ArchiveTable<Dnd5eCampaignRules>
        {
            Name = Rules,
            Key = null,
            Query = (context, id) => context.Set<Dnd5eCampaignRules>().Where(r => r.CampaignId == id),
            Columns = [new(nameof(Dnd5eCampaignRules.CampaignId), Campaign)],
        },
        new ArchiveTable<Dnd5eCharacter>
        {
            Name = Sheets,
            KeyFrom = CoreArchiveTables.Characters,
            Query = (context, id) => context.Set<Dnd5eCharacter>().Where(c => context.Characters.Any(core => core.Id == c.Id && core.CampaignId == id)),
            Columns = [new(nameof(Dnd5eCharacter.LevelGrantedByUserId), UserOptional)],
            OnImport = (character, _, scope) =>
            {
                scope.Codec.Set(character, nameof(Dnd5eCharacter.ItemEnhancementsJson), RemapEnhancements(character.ItemEnhancementsJson, scope.Context));
                return true;
            },
        },
        Child<CharacterClassLevel>("classLevels", nameof(CharacterClassLevel.CharacterId)),
        Child<CharacterChoice>("choices", nameof(CharacterChoice.CharacterId)),
        Child<CharacterProficiency>("proficiencies", nameof(CharacterProficiency.CharacterId)),
        Child<CharacterSpell>("spells", nameof(CharacterSpell.CharacterId)),
        Child<SpellSlotState>("spellSlots", nameof(SpellSlotState.CharacterId)),
        Child<CharacterResource>("resources", nameof(CharacterResource.CharacterId)),
        Child<CharacterOverride>("overrides", nameof(CharacterOverride.CharacterId)),
        Child<CharacterCompanion>("companions", nameof(CharacterCompanion.CharacterId)),
    ];

    public string SystemId => Dnd5eSystem.SystemId;

    public async Task<JsonObject> ExportAsync(CampaignArchiveExportContext context, CancellationToken cancellationToken = default) =>
        new()
        {
            ["format"] = 1,
            ["tables"] = await ArchiveTableSet.ExportAsync(Tables, new ArchiveExportScope(db, new ArchiveRowCodec(db.Model), context), cancellationToken),
        };

    public async Task<IReadOnlyList<object>> ImportAsync(JsonObject data, CampaignArchiveImportContext context, CancellationToken cancellationToken = default)
    {
        var tables = ArchiveJson.OptionalObject(data, "tables") ?? [];
        var built = (await ArchiveTableSet.BuildAsync(Tables, tables, db, context, cancellationToken)).ToList();

        // One set of rules per campaign; a character's sheet once.
        var rules = built.OfType<Dnd5eCampaignRules>().ToList();
        if (rules.Count > 1)
        {
            throw CampaignArchiveErrors.Invalid("El archivo tiene dos veces las reglas de la campaña.");
        }

        if (built.OfType<Dnd5eCharacter>().GroupBy(c => c.Id).Any(g => g.Count() > 1))
        {
            throw CampaignArchiveErrors.Invalid("El archivo repite la hoja de un personaje.");
        }

        return built;
    }

    private static ArchiveTable<T> Child<T>(string name, string characterProperty)
        where T : class => new()
    {
        Name = name,
        Query = (context, id) => context.Set<T>().Where(row =>
            context.Characters.Any(core => core.Id == EF.Property<Guid>(row, characterProperty) && core.CampaignId == id)),
        Columns = [new(characterProperty, Reference, CoreArchiveTables.Characters, Required: true)],
    };

    /// <summary>The item enhancements point at inventory entries: their ids are rewritten, and those not imported dropped.</summary>
    private static string RemapEnhancements(string json, CampaignArchiveImportContext context)
    {
        Dictionary<Guid, List<string>>? enhancements;
        try
        {
            enhancements = JsonSerializer.Deserialize<Dictionary<Guid, List<string>>>(json, Json);
        }
        catch (JsonException)
        {
            return "{}";
        }

        var remapped = new Dictionary<Guid, List<string>>();
        foreach (var (itemId, options) in enhancements ?? [])
        {
            if (context.Find(CoreArchiveTables.CharacterItems, itemId) is { } newId && options is not null)
            {
                remapped[newId] = options.Where(o => o is not null).ToList();
            }
        }

        return JsonSerializer.Serialize(remapped, Json);
    }
}
