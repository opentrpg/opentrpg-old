using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Infrastructure.Archive;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using static OpenTrpg.Core.Infrastructure.Archive.ArchiveColumnKind;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Archive;

internal sealed class Dnd5eCampaignArchiveContributor(AppDbContext db) : ICampaignArchiveContributor
{
    public const string Rules = "rules";
    public const string Sheets = "sheets";
    public const string Entities = "entities";

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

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
        new ArchiveTable<LevelGrant>
        {
            Name = "levelGrants",
            Query = (context, id) => context.Set<LevelGrant>().Where(g => g.CampaignId == id),
            Columns =
            [
                new(nameof(LevelGrant.CampaignId), Campaign),
                new(nameof(LevelGrant.CharacterId), Reference, CoreArchiveTables.Characters, Required: true),
                new(nameof(LevelGrant.GrantedByUserId), UserRequired),
            ],
        },
        new ArchiveTable<CharacterEntity>
        {
            Name = Entities,
            Query = (context, id) => context.Set<CharacterEntity>().Where(e => e.CampaignId == id),
            Columns =
            [
                new(nameof(CharacterEntity.CampaignId), Campaign),
                new(nameof(CharacterEntity.CharacterId), Reference, CoreArchiveTables.Characters, Required: true),
            ],
            OnImport = (entity, _, scope) =>
            {
                scope.Codec.Set(entity, nameof(CharacterEntity.InstalledJson), RemapInstalled(entity.Installed, scope.Context));
                return true;
            },
        },
        new ArchiveTable<CharacterEntityOccupant>
        {
            Name = "entityOccupants",
            Query = (context, id) => context.Set<CharacterEntityOccupant>().Where(o => context.Set<CharacterEntity>().Any(e => e.Id == o.EntityId && e.CampaignId == id)),
            Columns =
            [
                new(nameof(CharacterEntityOccupant.EntityId), Reference, Entities, Required: true),
                new(nameof(CharacterEntityOccupant.CharacterId), Reference, CoreArchiveTables.Characters, Required: true),
            ],
        },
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

        var rules = built.OfType<Dnd5eCampaignRules>().ToList();
        if (rules.Count > 1)
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveRulesRepeated);
        }

        if (built.OfType<Dnd5eCharacter>().GroupBy(c => c.Id).Any(g => g.Count() > 1))
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveCharacterSheetRepeated);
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

    private static string RemapInstalled(IReadOnlyList<InstalledItem> installed, CampaignArchiveImportContext context) =>
        EntityRuleJson.ToJson(installed
            .Select(i => context.Find(CoreArchiveTables.CharacterItems, i.ItemId) is { } id ? i with { ItemId = id } : null)
            .OfType<InstalledItem>()
            .ToList());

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
