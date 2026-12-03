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
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public interface ICharacterSheetService
{
    Task<CharacterSheet> CalculateAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default);

    Task<IReadOnlyDictionary<Guid, CharacterSheet>> CalculateManyAsync(IReadOnlyList<Dnd5eCharacter> characters, CancellationToken cancellationToken = default);

    Task<CharacterSheet> RecalculateAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default);

    Task EnsureCatalogReferencesAsync(Dnd5eCharacter character, SheetEdit edit, CancellationToken cancellationToken = default);

    Task<CharacterDetailDto> BuildDetailAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<PartyMemberDto>> BuildPartyAsync(IReadOnlyList<Dnd5eCharacter> characters, CancellationToken cancellationToken = default);

    Task<Dnd5eCharacterDetailDto> BuildSystemDetailAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default);
}

public sealed partial class CharacterSheetService(
    ICatalogRepository catalog,
    IUserRepository users,
    IRestRequestRepository restRequests,
    IItemTemplateRepository itemTemplates,
    Catalog.ICreatureCatalog beasts,
    Campaigns.CampaignPointLimitsReader limits,
    ICharacterCompanionRepository companions,
    CompanionPlanner companionPlanner,
    Items.ItemEnhancementPlanner enhancementPlanner,
    Entities.EntityViews entityViews,
    Entities.EntityOccupancies occupancies,
    Entities.EntityInsideBuilder inside,
    CharacterViews views,
    CatalogScopeContext scope,
    IContentTextSource texts,
    Dnd5eSystem system,
    IDateTimeProvider clock) : ICharacterSheetService
{
    private static string DisabledPack => Strings.CharSheetDisabledPack;

    public async Task<CharacterSheet> CalculateAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default)
    {
        var sheetCatalog = await LoadCatalogAsync([character], includeSpells: false, cancellationToken);
        return await CalculateAsync(character, sheetCatalog, cancellationToken);
    }

    public async Task<IReadOnlyDictionary<Guid, CharacterSheet>> CalculateManyAsync(IReadOnlyList<Dnd5eCharacter> characters, CancellationToken cancellationToken = default)
    {
        var sheetCatalog = await LoadCatalogAsync(characters, includeSpells: false, cancellationToken);
        return await CalculateManyAsync(characters, sheetCatalog, cancellationToken);
    }

    public async Task<IReadOnlyList<PartyMemberDto>> BuildPartyAsync(IReadOnlyList<Dnd5eCharacter> characters, CancellationToken cancellationToken = default)
    {
        var sheetCatalog = await LoadCatalogAsync(characters, includeSpells: false, cancellationToken);
        var sheetsById = await MergedAsync(characters, sheetCatalog, await CalculateManyAsync(characters, sheetCatalog, cancellationToken), cancellationToken);
        var owners = await users.GetDisplayNamesAsync(characters.Select(c => c.OwnerUserId).OfType<Guid>().Distinct().ToList(), cancellationToken);
        var pendingRests = (await restRequests.ListPendingAsync(characters.Select(c => c.Id).ToList(), cancellationToken))
            .ToDictionary(r => r.CharacterId);
        var campaignLimits = characters.Count == 0 ? Campaigns.CampaignPointLimits.Base : await limits.ForCampaignAsync(characters[0].CampaignId, cancellationToken);

        return characters
            .OrderBy(c => c.Name, StringComparer.InvariantCultureIgnoreCase)
            .ThenBy(c => c.Id)
            .Select(c =>
            {
                var sheet = sheetsById[c.Id];
                return new PartyMemberDto(
                    c.Id,
                    c.Name,
                    c.OwnerUserId,
                    c.OwnerUserId is { } owner ? owners.GetValueOrDefault(owner) : null,
                    FileUrls.For(c.Character.PortraitFileId),
                    c.OrderedClasses
                        .Select(k => new CharacterClassSummaryDto(
                            k.ClassIndex,
                            sheetCatalog.ClassName(k.ClassIndex),
                            sheetCatalog.SubclassName(k.SubclassIndex),
                            k.Level))
                        .ToList(),
                    c.TotalLevel,
                    c.HitPointsCurrent,
                    sheet.HitPointsMax,
                    c.TemporaryHitPoints,
                    sheet.ArmorClass,
                    sheet.Initiative,
                    sheet.PassivePerception,
                    sheet.Speed,
                    c.Conditions.Select(k => new CharacterConditionDto(k.Index, k.Note)).ToList(),
                    c.ExhaustionLevel,
                    c.DeathSaveSuccesses,
                    c.DeathSaveFailures,
                    c.ConcentratingOnSpellIndex,
                    c.Inspiration,
                    Enumerable.Range(1, 9)
                        .Select(level => new SpellSlotDto(level, sheet.SpellSlotMax(level), c.SpellSlotsUsed(level)))
                        .Where(slot => slot.Max > 0 || slot.Used > 0)
                        .ToList(),
                    sheet.PactMagic is { } pact
                        ? new SpellSlotDto(pact.SlotLevel, pact.Slots, c.SpellSlotsUsed(SpellSlotState.PactLevel))
                        : null,
                    pendingRests.TryGetValue(c.Id, out var rest) ? PendingRestDto.From(rest) : null,
                    c.PendingLevelUpTo,
                    c.SpellPreparationPending,
                    c.SpellPreparationReason?.ToString(),
                    c.InspirationPoints,
                    campaignLimits.InspirationMax,
                    c.Character.Version,
                    c.IsDead);
            })
            .ToList();
    }

    public async Task<CharacterSheet> RecalculateAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default)
    {
        var sheetCatalog = await LoadCatalogAsync([character], includeSpells: false, cancellationToken);

        var subrace = sheetCatalog.Subrace(character.SubraceIndex);
        character.SyncRaceGrants(
            sheetCatalog.RaceGrants(character.RaceIndex),
            subrace is not null && subrace.RaceIndex == character.RaceIndex ? subrace.Grants : null,
            clock.UtcNow);
        character.SyncGroupGrants(
            sheetCatalog.Race(character.RaceIndex)?.Choices,
            subrace is not null && subrace.RaceIndex == character.RaceIndex ? subrace.Choices : null,
            sheetCatalog.Background(character.BackgroundIndex)?.Choices,
            clock.UtcNow);

        var sheet = await CalculateAsync(character, sheetCatalog, cancellationToken);
        character.SyncAutoResources(AutoResourceTemplates(character, sheet));
        character.RefreshHitPoints(sheet.HitPointsMax);
        return sheet;
    }

    private async Task<SheetCatalog> LoadCatalogAsync(IReadOnlyCollection<Dnd5eCharacter> characters, bool includeSpells, CancellationToken cancellationToken)
    {
        var sheetCatalog = await SheetCatalog.LoadAsync(catalog, characters, includeSpells, cancellationToken);
        sheetCatalog.Texts = await texts.GetAsync(cancellationToken);
        return sheetCatalog;
    }
}
