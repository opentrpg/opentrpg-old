using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CharacterSheetService
{
    public Task<CharacterDetailDto> BuildDetailAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default) =>
        views.BuildDetailAsync(new CharacterRef(character.Character, character), cancellationToken);

    public async Task<Dnd5eCharacterDetailDto> BuildSystemDetailAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default)
    {
        await scope.UseCampaignAsync(character.CampaignId, cancellationToken);
        var sheetCatalog = await SheetCatalog.LoadAsync(catalog, [character], includeSpells: true, cancellationToken);
        var sheet = await CalculateAsync(character, sheetCatalog, cancellationToken);
        var occupied = await inside.ForAsync(character, cancellationToken);
        var merged = occupied is null ? sheet : await CalculateAsync(character, sheetCatalog, cancellationToken, occupied);
        var lists = new PanelListData(PanelLists.NeedsBeasts(character, sheetCatalog) ? await beasts.ListAsync(cancellationToken) : [])
        {
            RollTables = PanelLists.Needs(character, sheetCatalog, PanelKinds.RollTables) ? await catalog.ListRollTablesAsync(cancellationToken) : [],
        };
        var pendingRest = (await restRequests.ListPendingAsync([character.Id], cancellationToken)).FirstOrDefault();
        var templates = await InventoryView.LoadTemplatesAsync(itemTemplates, character.Items.Select(i => i.TemplateId), cancellationToken);
        var notices = await ContentNoticesAsync(character, sheetCatalog, templates, cancellationToken);
        var autoTemplates = AutoResourceTemplates(character, sheet)
            .GroupBy(t => t.Key, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.MaxBy(t => t.Max)!, StringComparer.Ordinal);
        var optionCosts = OptionCosts.ForCharacter(character, sheetCatalog.Option, sheetCatalog.ResourceName);
        var resolved = sheetCatalog.Texts = await texts.GetAsync(cancellationToken);
        var resources = character.Resources
            .OrderBy(r => r.IsAuto ? 0 : 1)
            .ThenBy(r => r.Name, StringComparer.Ordinal)
            .Select(r => CharacterResourceDto.From(r, r.IsAuto && r.Key is { } key ? autoTemplates.GetValueOrDefault(key) : null, resolved) with
            {
                Options = r.Key is null ? [] : optionCosts.Where(c => c.Resource == r.Key).ToList(),
            })
            .ToList();
        var classes = character.OrderedClasses
            .Select(c => new CharacterClassDto(
                c.ClassIndex,
                sheetCatalog.Class(c.ClassIndex)?.Name ?? c.ClassIndex,
                c.SubclassIndex,
                sheetCatalog.Subclass(c.SubclassIndex)?.Name,
                c.Level,
                c.Order,
                ClassMissing(notices, sheetCatalog, c)))
            .ToList();
        var spells = character.Spells
            .Select(s => (Spell: s, Definition: sheetCatalog.Spell(s.SpellIndex)))
            .OrderBy(s => s.Definition?.Level ?? int.MaxValue)
            .ThenBy(s => s.Definition?.Name ?? s.Spell.SpellIndex, StringComparer.Ordinal)
            .ThenBy(s => s.Spell.ClassIndex, StringComparer.Ordinal)
            .Select(s => new CharacterSpellDto(
                s.Spell.Id,
                s.Spell.SpellIndex,
                s.Spell.ClassIndex,
                s.Spell.IsPrepared,
                s.Spell.AlwaysPrepared,
                s.Definition?.Name,
                s.Definition?.Level,
                Missing(notices, ContentSnapshot.SpellsType, s.Spell.SpellIndex, s.Definition is null),
                s.Definition?.Category.ToString())
            {
                Concentration = s.Definition?.IsConcentration ?? false,
                Ritual = s.Definition?.IsRitual ?? false,
                Trigger = ElementConditions.Trigger(s.Definition?.Trigger),
                Requirements = Dnd5eRequirements.Spell(s.Definition, s.Spell, sheet),
            })
            .ToList();
        var raceMissing = Missing(notices, ContentSnapshot.RacesType, character.RaceIndex, character.RaceIndex is not null && sheetCatalog.Race(character.RaceIndex) is null)
            || Missing(notices, ContentSnapshot.SubracesType, character.SubraceIndex, character.SubraceIndex is not null && sheetCatalog.Subrace(character.SubraceIndex) is null);
        var backgroundMissing = Missing(notices, ContentSnapshot.BackgroundsType, character.BackgroundIndex, character.BackgroundIndex is not null && sheetCatalog.Background(character.BackgroundIndex) is null);
        var companionGrant = sheetCatalog.Companion(character);
        var companionList = await companions.ListByCharacterAsync(character.Id, cancellationToken);
        var companionOwner = new CompanionOwner(character, sheet, companionGrant);
        var companionDtos = new List<CharacterCompanionDto>();
        foreach (var each in companionList)
        {
            companionDtos.Add(await companionPlanner.BuildDtoAsync(each, companionOwner, cancellationToken));
        }

        var enhancementGrant = sheetCatalog.ItemEnhancement(character);
        var enhancementsOf = sheetCatalog.Enhancements(character);
        var enhancedItems = character.Items
            .Select(i => (Entry: i, Enhanced: Dnd5eInventory.Enhance(i, templates, enhancementsOf)))
            .Where(i => i.Enhanced.Enhancements.Count > 0)
            .OrderBy(i => i.Entry.SortOrder)
            .ThenBy(i => i.Entry.Id)
            .Select(i => Items.CharacterItemEnhancementDto.From(i.Entry.Id, i.Enhanced))
            .ToList();
        var grafts = character.Items
            .Select(i => (Entry: i, Template: InventoryView.TemplateOf(templates, i.TemplateId)))
            .Select(i => (i.Entry, i.Template, Slot: WeaponRules.Parse(i.Template?.SystemJson).GraftSlot))
            .Where(i => i.Slot is not null)
            .OrderBy(i => i.Slot, StringComparer.Ordinal)
            .ThenBy(i => i.Entry.SortOrder)
            .Select(i => new Items.CharacterGraftDto(i.Entry.Id, InventoryView.Resolve(templates, i.Entry).Name, i.Slot!, i.Entry.Equipped))
            .ToList();
        var entityParts = await entityViews.ForCharacterAsync(character, sheet, cancellationToken);
        return new Dnd5eCharacterDetailDto
        {
            RaceIndex = character.RaceIndex,
            RaceName = sheetCatalog.Race(character.RaceIndex)?.Name,
            SubraceIndex = character.SubraceIndex,
            SubraceName = sheetCatalog.Subrace(character.SubraceIndex)?.Name,
            BackgroundIndex = character.BackgroundIndex,
            BackgroundName = sheetCatalog.Background(character.BackgroundIndex)?.Name,
            RaceCatalogMissing = raceMissing,
            BackgroundCatalogMissing = backgroundMissing,
            CatalogMissing = raceMissing || backgroundMissing || classes.Any(c => c.CatalogMissing) || spells.Any(s => s.CatalogMissing),
            Alignment = character.Alignment,
            ApplyRacialBonuses = character.ApplyRacialBonuses,
            HpMode = character.HpMode.ToString(),
            BaseStr = character.BaseStr,
            BaseDex = character.BaseDex,
            BaseCon = character.BaseCon,
            BaseInt = character.BaseInt,
            BaseWis = character.BaseWis,
            BaseCha = character.BaseCha,
            HitPointsCurrent = character.HitPointsCurrent,
            TemporaryHitPoints = character.TemporaryHitPoints,
            DeathSaveSuccesses = character.DeathSaveSuccesses,
            DeathSaveFailures = character.DeathSaveFailures,
            ExhaustionLevel = character.ExhaustionLevel,
            Conditions = character.Conditions.Select(c => new CharacterConditionDto(c.Index, c.Note)).ToList(),
            ConcentratingOnSpellIndex = character.ConcentratingOnSpellIndex,
            Inspiration = character.Inspiration,
            InspirationPoints = character.InspirationPoints,
            InspirationMax = (await limits.ForCampaignAsync(character.CampaignId, cancellationToken)).InspirationMax,
            HeightInches = character.HeightInches,
            WeightPounds = character.WeightPounds,
            PersonalityTraits = character.PersonalityTraits,
            Ideals = character.Ideals,
            Bonds = character.Bonds,
            Flaws = character.Flaws,
            HitDiceUsed = character.HitDiceUsed,
            BackgroundDetail = character.BackgroundDetail,
            Classes = classes,
            Proficiencies = character.Proficiencies
                .OrderBy(p => p.Type)
                .ThenBy(p => p.Key, StringComparer.Ordinal)
                .Select(p => new CharacterProficiencyDto(p.Id, p.Type.ToString(), p.Key, p.Expertise, p.Source.ToString()))
                .ToList(),
            Spells = spells,
            Overrides = character.Overrides
                .OrderBy(o => o.Field, StringComparer.Ordinal)
                .Select(o => new CharacterOverrideDto(o.Field, o.Value, o.Note))
                .ToList(),
            Resources = resources,
            SpellSlots = SpellSlots(character, sheet),
            Sheet = ToDto(merged),
            Inventory = InventoryView.Build(character.Character, templates, Dnd5eInventory.CarryingCapacity(sheet.Abilities[Abilities.Str].Score), system.Items),
            Combat = Entities.EntityCombat.Apply(CombatSummaryBuilder.Build(character, merged, sheetCatalog, templates, resources, lists), occupied, sheet),
            ItemEnhancements = enhancedItems,
            ItemEnhancementFeature = enhancementGrant is null ? null : await enhancementPlanner.FeatureDtoAsync(enhancementGrant, cancellationToken),
            Grafts = grafts,
            PendingRest = pendingRest is null ? null : PendingRestDto.From(pendingRest),
            PendingLevelUpTo = character.PendingLevelUpTo,
            SpellPreparationPending = character.SpellPreparationPending,
            SpellPreparationReason = character.SpellPreparationReason?.ToString(),
            RestRollsPending = character.RestRollsPending,
            InvalidChoices = ChoiceValidity.Find(character, sheet, sheetCatalog.Option, scope.Allows).Concat(notices).Select(InvalidChoicesPlanner.ToDto).ToList(),
            Choices = character.Choices
                .Where(c => c.Key != CharacterChoice.HitPointsKey && !(c.IsOrigin && OriginChoiceKeys.IsGrant(c.Key)))
                .OrderBy(c => c.CreatedAt)
                .ThenBy(c => c.Level)
                .Select(CharacterChoiceDto.From)
                .ToList(),
            Feats = Feats(character, sheet, sheetCatalog, resources, resolved),
            Features = await FeaturesAsync(character, sheetCatalog, resources, cancellationToken),
            OptionCosts = optionCosts,
            Companion = companionDtos.FirstOrDefault(),
            Companions = companionDtos,
            CompanionFeature = companionGrant is null ? null : await companionPlanner.FeatureDtoAsync(companionOwner, cancellationToken),
            CompanionPending = companionGrant is not null && companionDtos.Count == 0,
            Entities = entityParts.Entities,
            EntityGrants = entityParts.Grants,
            Occupancy = entityParts.Occupancy,
        };
    }
}
