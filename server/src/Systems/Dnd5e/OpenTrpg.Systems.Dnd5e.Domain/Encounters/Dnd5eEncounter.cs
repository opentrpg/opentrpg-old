using OpenTrpg.Core.Domain.Common;

namespace OpenTrpg.Systems.Dnd5e.Domain.Encounters;

/// <summary>What a combatant is: a character of the campaign (player or NPC) or a creature of the catalog.</summary>
public enum CombatantKind
{
    Character,
    Creature,
}

/// <summary>How a combatant stands towards the party.</summary>
public enum CombatantAttitude
{
    Ally,
    Neutral,
    Enemy,
}

/// <summary>
/// The fight in progress of a D&amp;D 5e campaign: round, whose turn it is and the combatants in initiative order.
/// One row per campaign at most; a campaign without a row has no fight. Characters keep their hit points on their
/// sheet; creatures keep theirs here.
/// </summary>
public sealed class Dnd5eEncounter
{
    public const int MaxCombatants = 60;
    public const int MaxRound = 9999;

    private readonly List<EncounterCombatant> _combatants = [];

    private Dnd5eEncounter()
    {
    }

    public Guid CampaignId { get; private set; }

    /// <summary>Current round, from 1.</summary>
    public int Round { get; private set; }

    /// <summary>The combatant whose turn it is, or null before the first turn.</summary>
    public Guid? ActiveCombatantId { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    public IReadOnlyList<EncounterCombatant> Combatants => _combatants;

    public static Dnd5eEncounter Create(Guid campaignId, DateTimeOffset now) => new()
    {
        CampaignId = campaignId,
        Round = 1,
        UpdatedAt = now,
    };

    /// <summary>
    /// Combatants in turn order: higher initiative first (those without one last), then the higher initiative bonus,
    /// then the order they were added in.
    /// </summary>
    public IReadOnlyList<EncounterCombatant> InTurnOrder() =>
        _combatants
            .OrderBy(c => c.Initiative is null)
            .ThenByDescending(c => c.Initiative)
            .ThenByDescending(c => c.InitiativeBonus)
            .ThenBy(c => c.SortOrder)
            .ToList();

    public EncounterCombatant Get(Guid combatantId) =>
        _combatants.FirstOrDefault(c => c.Id == combatantId)
        ?? throw DomainException.NotFound("Ese combatiente no está en el combate.");

    /// <summary>Adds a character (player or NPC); a character is in the fight at most once.</summary>
    public EncounterCombatant AddCharacter(Guid characterId, string name, int initiativeBonus, CombatantAttitude attitude, DateTimeOffset now)
    {
        if (_combatants.Any(c => c.CharacterId == characterId))
        {
            throw DomainException.Conflict("Ese personaje ya está en el combate.", "combatant-exists");
        }

        return Add(EncounterCombatant.ForCharacter(Guid.NewGuid(), CampaignId, characterId, name, initiativeBonus, attitude, NextSortOrder()), now);
    }

    /// <summary>Adds a creature of the catalog with its hit points full; repeated creatures get a number ("Goblin 2").</summary>
    public EncounterCombatant AddCreature(string creatureIndex, string name, int armorClass, int hitPointsMax, int initiativeBonus, CombatantAttitude attitude, DateTimeOffset now)
    {
        var baseName = name.Trim();
        var same = _combatants.Count(c => c.Name == baseName || (c.Name.StartsWith(baseName + " ", StringComparison.Ordinal) && int.TryParse(c.Name[(baseName.Length + 1)..], out _)));
        var numbered = same == 0 ? baseName : $"{baseName} {same + 1}";
        return Add(EncounterCombatant.ForCreature(Guid.NewGuid(), CampaignId, creatureIndex, numbered, armorClass, hitPointsMax, initiativeBonus, attitude, NextSortOrder()), now);
    }

    /// <summary>Takes a combatant out; when it was its turn, the turn passes to the next one.</summary>
    public void Remove(Guid combatantId, DateTimeOffset now)
    {
        var combatant = Get(combatantId);
        if (ActiveCombatantId == combatantId)
        {
            var order = InTurnOrder();
            var index = order.ToList().IndexOf(combatant);
            var next = order.Count > 1 ? order[(index + 1) % order.Count] : null;
            ActiveCombatantId = next?.Id;
        }

        _combatants.Remove(combatant);
        Touch(now);
    }

    /// <summary>Passes the turn to the next combatant; after the last one a new round starts.</summary>
    public void NextTurn(DateTimeOffset now)
    {
        var order = InTurnOrder();
        if (order.Count == 0)
        {
            throw DomainException.RuleViolation("Añade combatientes antes de empezar.");
        }

        var index = ActiveCombatantId is { } active ? order.ToList().FindIndex(c => c.Id == active) : -1;
        if (index < 0)
        {
            ActiveCombatantId = order[0].Id;
        }
        else if (index == order.Count - 1)
        {
            ActiveCombatantId = order[0].Id;
            Round = Math.Min(Round + 1, MaxRound);
        }
        else
        {
            ActiveCombatantId = order[index + 1].Id;
        }

        Touch(now);
    }

    /// <summary>Goes back one turn (to the last combatant of the previous round from the first one).</summary>
    public void PreviousTurn(DateTimeOffset now)
    {
        var order = InTurnOrder();
        var index = ActiveCombatantId is { } active ? order.ToList().FindIndex(c => c.Id == active) : -1;
        if (index < 0)
        {
            return;
        }

        if (index == 0)
        {
            if (Round == 1)
            {
                return;
            }

            Round--;
            ActiveCombatantId = order[^1].Id;
        }
        else
        {
            ActiveCombatantId = order[index - 1].Id;
        }

        Touch(now);
    }

    /// <summary>
    /// Ends the fight and leaves the table ready for the next one: the allied characters (the party and the NPCs on
    /// its side) stay without initiative; creatures and the other NPCs leave. Round 1, nobody's turn.
    /// </summary>
    public void End(DateTimeOffset now)
    {
        _combatants.RemoveAll(c => c.Kind != CombatantKind.Character || c.Attitude != CombatantAttitude.Ally);
        foreach (var c in _combatants)
        {
            c.SetInitiative(null);
        }

        Round = 1;
        ActiveCombatantId = null;
        Touch(now);
    }

    /// <summary>Empties the fight: no combatants, round 1, nobody's turn.</summary>
    public void Clear(DateTimeOffset now)
    {
        _combatants.Clear();
        Round = 1;
        ActiveCombatantId = null;
        Touch(now);
    }

    public void Touch(DateTimeOffset now) => UpdatedAt = now;

    private EncounterCombatant Add(EncounterCombatant combatant, DateTimeOffset now)
    {
        if (_combatants.Count >= MaxCombatants)
        {
            throw DomainException.RuleViolation($"Un combate no admite más de {MaxCombatants} combatientes.");
        }

        _combatants.Add(combatant);
        Touch(now);
        return combatant;
    }

    private int NextSortOrder() => _combatants.Count == 0 ? 0 : _combatants.Max(c => c.SortOrder) + 1;
}

/// <summary>
/// One participant of a <see cref="Dnd5eEncounter"/>. A creature keeps its armor class and hit points here, with the
/// 5e rules: damage takes the temporary hit points first, temporary hit points do not stack (the higher stays),
/// healing never restores them, and the hit points stay between 0 and the maximum.
/// </summary>
public sealed class EncounterCombatant
{
    public const int NameMaxLength = 80;
    public const int CreatureIndexMaxLength = 100;
    public const int MaxHitPoints = 9999;
    public const int MinInitiative = -20;
    public const int MaxInitiative = 99;

    private EncounterCombatant()
    {
    }

    public Guid Id { get; private set; }

    public Guid CampaignId { get; private set; }

    public CombatantKind Kind { get; private set; }

    /// <summary>The character, for <see cref="CombatantKind.Character"/>.</summary>
    public Guid? CharacterId { get; private set; }

    /// <summary>Index of the catalog creature, for <see cref="CombatantKind.Creature"/>.</summary>
    public string? CreatureIndex { get; private set; }

    public string Name { get; private set; } = string.Empty;

    /// <summary>Initiative roll, or null while it has not been rolled.</summary>
    public int? Initiative { get; private set; }

    /// <summary>Initiative bonus, which breaks ties.</summary>
    public int InitiativeBonus { get; private set; }

    public CombatantAttitude Attitude { get; private set; }

    /// <summary>Square picture uploaded for the combatant (a stored file of the campaign), or null.</summary>
    public Guid? PortraitFileId { get; private set; }

    /// <summary>Creature armor class (0 for characters, whose sheet has it).</summary>
    public int ArmorClass { get; private set; }

    /// <summary>Creature maximum hit points (0 for characters).</summary>
    public int HitPointsMax { get; private set; }

    /// <summary>Creature current hit points (0 for characters).</summary>
    public int HitPointsCurrent { get; private set; }

    /// <summary>Creature temporary hit points (0 for characters).</summary>
    public int TemporaryHitPoints { get; private set; }

    /// <summary>Order the combatant was added in (the last tie-breaker).</summary>
    public int SortOrder { get; private set; }

    /// <summary>A creature at 0 hit points.</summary>
    public bool IsDown => Kind == CombatantKind.Creature && HitPointsCurrent == 0;

    internal static EncounterCombatant ForCharacter(Guid id, Guid campaignId, Guid characterId, string name, int initiativeBonus, CombatantAttitude attitude, int sortOrder) => new()
    {
        Id = id,
        CampaignId = campaignId,
        Kind = CombatantKind.Character,
        CharacterId = characterId,
        Name = CleanName(name),
        InitiativeBonus = initiativeBonus,
        Attitude = attitude,
        SortOrder = sortOrder,
    };

    internal static EncounterCombatant ForCreature(Guid id, Guid campaignId, string creatureIndex, string name, int armorClass, int hitPointsMax, int initiativeBonus, CombatantAttitude attitude, int sortOrder)
    {
        var max = Math.Clamp(hitPointsMax, 1, MaxHitPoints);
        return new EncounterCombatant
        {
            Id = id,
            CampaignId = campaignId,
            Kind = CombatantKind.Creature,
            CreatureIndex = creatureIndex,
            Name = CleanName(name),
            ArmorClass = Math.Max(0, armorClass),
            HitPointsMax = max,
            HitPointsCurrent = max,
            InitiativeBonus = initiativeBonus,
            Attitude = attitude,
            SortOrder = sortOrder,
        };
    }

    public void Rename(string name) => Name = CleanName(name);

    public void SetInitiative(int? initiative)
    {
        if (initiative is < MinInitiative or > MaxInitiative)
        {
            throw DomainException.RuleViolation($"La iniciativa debe estar entre {MinInitiative} y {MaxInitiative}.");
        }

        Initiative = initiative;
    }

    public void SetAttitude(CombatantAttitude attitude) => Attitude = attitude;

    public void SetPortrait(Guid? fileId) => PortraitFileId = fileId;

    /// <summary>Damage: the temporary hit points absorb it first; the hit points do not go below 0. Returns the part absorbed.</summary>
    public int TakeDamage(int amount)
    {
        RequireCreature();
        if (amount <= 0)
        {
            return 0;
        }

        var absorbed = Math.Min(TemporaryHitPoints, amount);
        TemporaryHitPoints -= absorbed;
        HitPointsCurrent = Math.Max(0, HitPointsCurrent - (amount - absorbed));
        return absorbed;
    }

    /// <summary>Healing up to the maximum; it never restores temporary hit points.</summary>
    public void Heal(int amount)
    {
        RequireCreature();
        if (amount > 0)
        {
            HitPointsCurrent = Math.Min(HitPointsMax, HitPointsCurrent + amount);
        }
    }

    /// <summary>Temporary hit points do not stack: the higher of the current and the new ones stays.</summary>
    public void GrantTemporaryHitPoints(int amount)
    {
        RequireCreature();
        TemporaryHitPoints = Math.Max(TemporaryHitPoints, Math.Clamp(amount, 0, MaxHitPoints));
    }

    /// <summary>Sets the values as given (an undo, or a correction of the DM); the hit points stay within 0 and the maximum.</summary>
    public void SetVitals(int? hitPointsCurrent, int? temporaryHitPoints, int? hitPointsMax)
    {
        RequireCreature();
        if (hitPointsMax is { } max)
        {
            HitPointsMax = Math.Clamp(max, 1, MaxHitPoints);
        }

        if (temporaryHitPoints is { } temporary)
        {
            TemporaryHitPoints = Math.Clamp(temporary, 0, MaxHitPoints);
        }

        HitPointsCurrent = Math.Clamp(hitPointsCurrent ?? HitPointsCurrent, 0, HitPointsMax);
    }

    private void RequireCreature()
    {
        if (Kind != CombatantKind.Creature)
        {
            throw DomainException.RuleViolation("Los puntos de golpe de un personaje están en su hoja.");
        }
    }

    private static string CleanName(string name)
    {
        var clean = (name ?? string.Empty).Trim();
        if (clean.Length == 0)
        {
            throw DomainException.RuleViolation("Indica un nombre.");
        }

        return clean.Length > NameMaxLength ? clean[..NameMaxLength] : clean;
    }
}
