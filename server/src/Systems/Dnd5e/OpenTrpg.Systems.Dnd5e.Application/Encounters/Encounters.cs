using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Encounters;

// The fight in progress of a campaign (phase 45): initiative order, turns and the hit points of every combatant.
// Only the DM sees and changes it. Characters keep their vitals on their sheet; creatures keep theirs here.

// ---- DTOs ----------------------------------------------------------------------------------------

/// <summary>One combatant in turn order. For a character, the vitals come from its sheet (<see cref="Character"/>).</summary>
/// <param name="Kind">"Character" or "Creature".</param>
/// <param name="Attitude">"Ally", "Neutral" or "Enemy".</param>
/// <param name="PortraitUrl">Picture of the combatant, or else the portrait of the character; null without one.</param>
/// <param name="IsDown">At 0 hit points.</param>
/// <param name="Character">The character as the party shows it, or null for creatures (and for characters no longer active).</param>
public sealed record CombatantDto(
    Guid Id,
    string Kind,
    Guid? CharacterId,
    string? CreatureIndex,
    string Name,
    int? Initiative,
    int InitiativeBonus,
    string Attitude,
    Guid? PortraitFileId,
    string? PortraitUrl,
    int ArmorClass,
    int HitPointsMax,
    int HitPointsCurrent,
    int TemporaryHitPoints,
    bool IsDown,
    PartyMemberDto? Character);

/// <summary>The fight of the campaign; with no fight, round 1 and no combatants.</summary>
/// <param name="ActiveCombatantId">Whose turn it is, or null before the first turn.</param>
public sealed record EncounterDto(int Round, Guid? ActiveCombatantId, IReadOnlyList<CombatantDto> Combatants, DateTimeOffset? UpdatedAt)
{
    /// <summary>After <c>POST /encounter/hit-points</c>: what the damage meant for the concentration of each character.</summary>
    public IReadOnlyList<DamageOutcomeDto> Damage { get; init; } = [];
}

// ---- Requests ------------------------------------------------------------------------------------

/// <summary>
/// Body of <c>POST /encounter/combatants</c>: a character of the campaign (<see cref="CharacterId"/>) or a creature of
/// the catalog (<see cref="CreatureIndex"/>), exactly one of them. <see cref="Count"/> adds several of the same
/// creature ("Goblin", "Goblin 2"...). Without <see cref="Attitude"/>, creatures are enemies, NPCs neutral and the
/// characters of the players allies.
/// </summary>
/// <summary>
/// Body of <c>POST /encounter/combatants</c>: one character, <see cref="Count"/> creatures of one kind, or with
/// <see cref="Party"/> every player character of the campaign not in the fight yet.
/// </summary>
public sealed record AddCombatantRequest(Guid? CharacterId, string? CreatureIndex, string? Name = null, int? Initiative = null, string? Attitude = null, int? Count = null, bool? Party = null);

public sealed class AddCombatantRequestValidator : AbstractValidator<AddCombatantRequest>
{
    public const int MaxCount = 20;

    public AddCombatantRequestValidator()
    {
        RuleFor(x => x)
            .Must(x => (x.CharacterId is not null ? 1 : 0) + (x.CreatureIndex is not null ? 1 : 0) + (x.Party == true ? 1 : 0) == 1)
            .WithMessage("Indica un personaje, una criatura o el grupo, uno solo.")
            .OverridePropertyName("characterId");
        RuleFor(x => x.CharacterId).NotEqual(Guid.Empty).WithMessage("Indica un personaje válido.");
        RuleFor(x => x.CreatureIndex!)
            .Must(i => !string.IsNullOrWhiteSpace(i) && i.Length <= EncounterCombatant.CreatureIndexMaxLength)
            .WithMessage("Indica una criatura válida.")
            .When(x => x.CreatureIndex is not null);
        RuleFor(x => x.Name!).Must(EncounterRules.IsValidName).When(x => x.Name is not null).WithMessage(EncounterRules.NameMessage);
        RuleFor(x => x.Initiative).InclusiveBetween(EncounterCombatant.MinInitiative, EncounterCombatant.MaxInitiative).WithMessage(EncounterRules.InitiativeMessage);
        RuleFor(x => x.Attitude).Must(EnumNames.IsValid<CombatantAttitude>).When(x => x.Attitude is not null).WithMessage(EncounterRules.AttitudeMessage);
        RuleFor(x => x.Count).InclusiveBetween(1, MaxCount).WithMessage($"Se pueden añadir entre 1 y {MaxCount} criaturas a la vez.");
        RuleFor(x => x.Count).Null().When(x => x.CharacterId is not null || x.Party == true).WithMessage("Un personaje se añade una sola vez.");
        RuleFor(x => x).Must(x => x.Name is null && x.Initiative is null && x.Attitude is null).When(x => x.Party == true)
            .WithMessage("El grupo entra con sus nombres, sin iniciativa y como aliado.").OverridePropertyName("party");
    }
}

/// <summary>
/// Body of <c>PATCH /encounter/combatants/{id}</c>; absent fields keep their value. <c>initiative: null</c> clears the
/// roll and <c>portraitFileId: null</c> removes the picture.
/// </summary>
public sealed record UpdateCombatantRequest
{
    public string? Name { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<int?> Initiative { get; init; }

    public string? Attitude { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<Guid?> PortraitFileId { get; init; }
}

public sealed class UpdateCombatantRequestValidator : AbstractValidator<UpdateCombatantRequest>
{
    public UpdateCombatantRequestValidator()
    {
        RuleFor(x => x.Name!).Must(EncounterRules.IsValidName).When(x => x.Name is not null).WithMessage(EncounterRules.NameMessage);
        RuleFor(x => x.Initiative)
            .Must(i => !i.IsSet || i.Value is null or (>= EncounterCombatant.MinInitiative and <= EncounterCombatant.MaxInitiative))
            .WithMessage(EncounterRules.InitiativeMessage);
        RuleFor(x => x.Attitude).Must(EnumNames.IsValid<CombatantAttitude>).When(x => x.Attitude is not null).WithMessage(EncounterRules.AttitudeMessage);
        RuleFor(x => x.PortraitFileId).Must(p => !p.IsSet || p.Value != Guid.Empty).WithMessage("Indica una imagen válida.");
    }
}

/// <summary>
/// One hit point change of <c>POST /encounter/hit-points</c>. In this order: <see cref="SetTemporaryHitPoints"/> and
/// <see cref="SetHitPointsCurrent"/> set the values as given (an undo), <see cref="GrantTemporaryHitPoints"/> keeps
/// the higher of the current and the new ones, and <see cref="HitPointsDelta"/> is damage (negative: temporary hit
/// points first, never below 0) or healing (positive: up to the maximum, temporary hit points untouched).
/// </summary>
public sealed record CombatantHitPointsChange(
    Guid CombatantId,
    int? HitPointsDelta = null,
    int? GrantTemporaryHitPoints = null,
    int? SetHitPointsCurrent = null,
    int? SetTemporaryHitPoints = null);

/// <summary>Body of <c>POST /encounter/hit-points</c>: one change per combatant.</summary>
public sealed class CombatantHitPointsChangesValidator : AbstractValidator<List<CombatantHitPointsChange>>
{
    public const int MaxDelta = 999;

    public CombatantHitPointsChangesValidator()
    {
        RuleFor(x => x)
            .Must(c => c.Count is > 0 and <= Dnd5eEncounter.MaxCombatants)
            .WithMessage($"Indica entre 1 y {Dnd5eEncounter.MaxCombatants} cambios.")
            .Must(c => c.Where(e => e is not null).Select(e => e.CombatantId).Distinct().Count() == c.Count(e => e is not null))
            .WithMessage("Un combatiente no puede aparecer en más de un cambio.")
            .OverridePropertyName("changes");
        RuleForEach(x => x)
            .NotNull().WithMessage("El cambio no puede ser nulo.")
            .ChildRules(c =>
            {
                c.RuleFor(e => e.CombatantId).NotEmpty().WithMessage("Indica el combatiente.");
                c.RuleFor(e => e.HitPointsDelta).InclusiveBetween(-MaxDelta, MaxDelta)
                    .WithMessage($"El cambio de puntos de golpe debe estar entre -{MaxDelta} y {MaxDelta}.");
                c.RuleFor(e => e.GrantTemporaryHitPoints).InclusiveBetween(0, Dnd5eCharacter.MaxTemporaryHitPoints)
                    .WithMessage($"Los puntos de golpe temporales deben estar entre 0 y {Dnd5eCharacter.MaxTemporaryHitPoints}.");
                c.RuleFor(e => e.SetTemporaryHitPoints).InclusiveBetween(0, Dnd5eCharacter.MaxTemporaryHitPoints)
                    .WithMessage($"Los puntos de golpe temporales deben estar entre 0 y {Dnd5eCharacter.MaxTemporaryHitPoints}.");
                c.RuleFor(e => e.SetHitPointsCurrent).InclusiveBetween(0, EncounterCombatant.MaxHitPoints)
                    .WithMessage($"Los puntos de golpe deben estar entre 0 y {EncounterCombatant.MaxHitPoints}.");
            })
            .OverridePropertyName("changes");
    }
}

/// <param name="Direction">"next" or "previous".</param>
public sealed record EncounterTurnRequest(string Direction);

public sealed class EncounterTurnRequestValidator : AbstractValidator<EncounterTurnRequest>
{
    public EncounterTurnRequestValidator() =>
        RuleFor(x => x.Direction).Must(d => d is "next" or "previous").WithMessage("La dirección debe ser next o previous.");
}

internal static class EncounterRules
{
    public static readonly string NameMessage = $"El nombre debe tener entre 1 y {EncounterCombatant.NameMaxLength} caracteres.";
    public static readonly string InitiativeMessage = $"La iniciativa debe estar entre {EncounterCombatant.MinInitiative} y {EncounterCombatant.MaxInitiative}.";
    public static readonly string AttitudeMessage = $"La actitud debe ser {EnumNames.Describe<CombatantAttitude>()}.";

    public static bool IsValidName(string name) => name.Trim().Length is >= 1 and <= EncounterCombatant.NameMaxLength;
}

// ---- Handler -------------------------------------------------------------------------------------

/// <summary>Every use case of the fight. DMs only (403 for players, 404 for non-members).</summary>
public sealed class EncounterHandler(
    Dnd5ePartyLoader party,
    IEncounterRepository encounters,
    IBeastCatalog creatures,
    IFileRepository files,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<EncounterDto> GetAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        return await ToDtoAsync(encounter, characters, cancellationToken);
    }

    public async Task<EncounterDto> AddAsync(Guid currentUserId, Guid campaignId, AddCombatantRequest request, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var now = clock.UtcNow;
        var encounter = await GetOrCreateAsync(campaignId, now, cancellationToken);
        var attitude = request.Attitude is null ? (CombatantAttitude?)null : EnumNames.Parse<CombatantAttitude>(request.Attitude);

        if (request.Party == true)
        {
            var missing = characters
                .Where(c => c.OwnerUserId is not null && encounter.Combatants.All(x => x.CharacterId != c.Id))
                .ToList();
            var bonuses = await sheets.CalculateManyAsync(missing, cancellationToken);
            foreach (var character in missing)
            {
                encounter.AddCharacter(character.Id, character.Name, bonuses[character.Id].Initiative, CombatantAttitude.Ally, now);
            }
        }
        else if (request.CharacterId is { } characterId)
        {
            var character = characters.FirstOrDefault(c => c.Id == characterId) ?? throw CharacterErrors.CharacterNotFound();
            var sheet = (await sheets.CalculateManyAsync([character], cancellationToken))[character.Id];
            var defaultAttitude = character.OwnerUserId is null ? CombatantAttitude.Neutral : CombatantAttitude.Ally;
            var added = encounter.AddCharacter(character.Id, request.Name ?? character.Name, sheet.Initiative, attitude ?? defaultAttitude, now);
            added.SetInitiative(request.Initiative);
        }
        else
        {
            var creature = await creatures.FindAsync(request.CreatureIndex!.Trim(), cancellationToken)
                ?? throw AppException.NotFound("Esa criatura no está en el compendio de la campaña.");
            var dexterity = creature.Abilities.GetValueOrDefault("dex", 10);
            var bonus = (int)Math.Floor((dexterity - 10) / 2.0);
            for (var i = 0; i < (request.Count ?? 1); i++)
            {
                var added = encounter.AddCreature(creature.Index, request.Name ?? creature.Name, creature.ArmorClass, creature.HitPoints, bonus, attitude ?? CombatantAttitude.Enemy, now);
                added.SetInitiative(request.Initiative);
            }
        }

        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    public async Task<EncounterDto> UpdateAsync(Guid currentUserId, Guid campaignId, Guid combatantId, UpdateCombatantRequest request, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var combatant = encounter.Get(combatantId);
        var now = clock.UtcNow;

        if (request.Name is { } name)
        {
            combatant.Rename(name);
        }

        if (request.Initiative.IsSet)
        {
            combatant.SetInitiative(request.Initiative.Value);
        }

        if (request.Attitude is { } attitude)
        {
            combatant.SetAttitude(EnumNames.Parse<CombatantAttitude>(attitude));
        }

        if (request.PortraitFileId.IsSet)
        {
            if (request.PortraitFileId.Value is { } fileId)
            {
                var file = await files.GetAsync(fileId, cancellationToken);
                if (file is null || file.CampaignId != campaignId || file.Kind != Core.Domain.Files.FileKind.Portrait)
                {
                    throw AppException.Validation("portraitFileId", "La imagen debe ser un retrato subido a esta campaña.");
                }
            }

            combatant.SetPortrait(request.PortraitFileId.Value);
        }

        encounter.Touch(now);
        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    public async Task<EncounterDto> RemoveAsync(Guid currentUserId, Guid campaignId, Guid combatantId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var now = clock.UtcNow;
        encounter.Remove(combatantId, now);
        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    public async Task<EncounterDto> TurnAsync(Guid currentUserId, Guid campaignId, EncounterTurnRequest request, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var now = clock.UtcNow;
        if (request.Direction == "next")
        {
            encounter.NextTurn(now);
        }
        else
        {
            encounter.PreviousTurn(now);
        }

        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    /// <summary>Ends the fight (no combatants, round 1). Characters keep their hit points.</summary>
    /// <summary>Ends the fight: the allies stay for the next one, without initiative (<see cref="Dnd5eEncounter.End"/>).</summary>
    public async Task<EncounterDto> EndAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        if (encounter is null)
        {
            return await ToDtoAsync(null, characters, cancellationToken);
        }

        var now = clock.UtcNow;
        encounter.End(now);
        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    public async Task<EncounterDto> ClearAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        if (encounter is null)
        {
            return await ToDtoAsync(null, characters, cancellationToken);
        }

        var now = clock.UtcNow;
        encounter.Clear(now);
        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    /// <summary>Applies hit point changes to creatures (here) and characters (on their sheet), with one save.</summary>
    public async Task<EncounterDto> HitPointsAsync(Guid currentUserId, Guid campaignId, IReadOnlyList<CombatantHitPointsChange> changes, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var now = clock.UtcNow;
        var targets = changes.Select(c => (Change: c, Combatant: encounter.Get(c.CombatantId))).ToList();

        var characterById = characters.ToDictionary(c => c.Id);
        var touched = new List<Dnd5eCharacter>();
        foreach (var (_, combatant) in targets.Where(t => t.Combatant.Kind == CombatantKind.Character))
        {
            touched.Add(characterById.GetValueOrDefault(combatant.CharacterId!.Value)
                ?? throw DomainException.RuleViolation($"{combatant.Name} ya no está activo en la campaña."));
        }

        var sheetsById = await sheets.CalculateManyAsync(touched, cancellationToken);
        var damage = new List<DamageOutcomeDto>();

        foreach (var (change, combatant) in targets)
        {
            if (combatant.Kind == CombatantKind.Creature)
            {
                combatant.SetVitals(change.SetHitPointsCurrent, change.SetTemporaryHitPoints, null);
                if (change.GrantTemporaryHitPoints is { } granted)
                {
                    combatant.GrantTemporaryHitPoints(granted);
                }

                switch (change.HitPointsDelta)
                {
                    case < 0 and var taken:
                        combatant.TakeDamage(-taken);
                        break;
                    case > 0 and var healing:
                        combatant.Heal(healing);
                        break;
                }

                continue;
            }

            var character = characterById[combatant.CharacterId!.Value];
            var maxHp = sheetsById[character.Id].HitPointsMax;
            if (change.SetHitPointsCurrent is not null || change.SetTemporaryHitPoints is not null)
            {
                character.ApplyCombatUpdate(
                    new CombatUpdate
                    {
                        HitPointsCurrent = change.SetHitPointsCurrent is { } current ? Math.Min(current, maxHp) : null,
                        TemporaryHitPoints = change.SetTemporaryHitPoints,
                    },
                    maxHp,
                    now);
            }

            if (change.GrantTemporaryHitPoints is { } temporary && temporary > character.TemporaryHitPoints)
            {
                character.ApplyCombatUpdate(new CombatUpdate { TemporaryHitPoints = temporary }, maxHp, now);
            }

            switch (change.HitPointsDelta)
            {
                case < 0 and var taken:
                    damage.Add(DamageOutcomeDto.From(character.Id, character.ApplyDamage(-taken, now)));
                    break;
                case > 0 and var healing:
                    character.Heal(healing, maxHp, now);
                    break;
            }
        }

        encounter.Touch(now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        foreach (var character in touched.DistinctBy(c => c.Id))
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        await NotifyAsync(campaignId, now, cancellationToken);
        return await ToDtoAsync(encounter, characters, cancellationToken) with { Damage = damage };
    }

    private async Task<Dnd5eEncounter> GetOrCreateAsync(Guid campaignId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        if (encounter is null)
        {
            encounter = Dnd5eEncounter.Create(campaignId, now);
            encounters.Add(encounter);
        }

        return encounter;
    }

    private async Task<Dnd5eEncounter> RequireAsync(Guid campaignId, CancellationToken cancellationToken) =>
        await encounters.GetAsync(campaignId, cancellationToken)
        ?? throw DomainException.NotFound("No hay un combate en curso.");

    private async Task<EncounterDto> SaveAsync(Dnd5eEncounter encounter, IReadOnlyList<Dnd5eCharacter> characters, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await NotifyAsync(encounter.CampaignId, now, cancellationToken);
        return await ToDtoAsync(encounter, characters, cancellationToken);
    }

    private Task NotifyAsync(Guid campaignId, DateTimeOffset now, CancellationToken cancellationToken) =>
        notifier.NotifyAsync(new CampaignEvent(Dnd5eEventTypes.EncounterUpdated, campaignId, null, null, now), cancellationToken);

    private async Task<EncounterDto> ToDtoAsync(Dnd5eEncounter? encounter, IReadOnlyList<Dnd5eCharacter> characters, CancellationToken cancellationToken)
    {
        if (encounter is null)
        {
            return new EncounterDto(1, null, [], null);
        }

        var inFight = encounter.Combatants
            .Where(c => c.CharacterId is not null)
            .Select(c => c.CharacterId!.Value)
            .ToHashSet();
        var members = (await sheets.BuildPartyAsync(characters.Where(c => inFight.Contains(c.Id)).ToList(), cancellationToken))
            .ToDictionary(m => m.Id);

        var combatants = encounter.InTurnOrder().Select(c =>
        {
            var member = c.CharacterId is { } id ? members.GetValueOrDefault(id) : null;
            var portrait = c.PortraitFileId is { } file ? FileUrls.For(file) : member?.PortraitUrl;
            return member is null
                ? new CombatantDto(c.Id, c.Kind.ToString(), c.CharacterId, c.CreatureIndex, c.Name, c.Initiative, c.InitiativeBonus,
                    c.Attitude.ToString(), c.PortraitFileId, portrait, c.ArmorClass, c.HitPointsMax, c.HitPointsCurrent,
                    c.TemporaryHitPoints, c.IsDown, null)
                : new CombatantDto(c.Id, c.Kind.ToString(), c.CharacterId, c.CreatureIndex, c.Name, c.Initiative, c.InitiativeBonus,
                    c.Attitude.ToString(), c.PortraitFileId, portrait, member.ArmorClass, member.HitPointsMax, member.HitPointsCurrent,
                    member.TemporaryHitPoints, member.HitPointsCurrent == 0, member);
        }).ToList();

        return new EncounterDto(encounter.Round, encounter.ActiveCombatantId, combatants, encounter.UpdatedAt);
    }
}
