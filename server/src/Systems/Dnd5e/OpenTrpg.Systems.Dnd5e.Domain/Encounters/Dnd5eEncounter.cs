using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Encounters;

public enum CombatantKind
{
    Character,
    Creature,
}

public enum CombatantAttitude
{
    Ally,
    Neutral,
    Enemy,
}

public sealed class Dnd5eEncounter
{
    public const int MaxCombatants = 60;
    public const int MaxRound = 9999;

    private readonly List<EncounterCombatant> _combatants = [];

    private Dnd5eEncounter()
    {
    }

    public Guid CampaignId { get; private set; }

    public int Round { get; private set; }

    public Guid? ActiveCombatantId { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    public IReadOnlyList<EncounterCombatant> Combatants => _combatants;

    public bool IsUnderway =>
        ActiveCombatantId is not null
        || _combatants.Any(c => c.Initiative is not null || c.Kind != CombatantKind.Character || c.Attitude != CombatantAttitude.Ally);

    public static Dnd5eEncounter Create(Guid campaignId, DateTimeOffset now) => new()
    {
        CampaignId = campaignId,
        Round = 1,
        UpdatedAt = now,
    };

    public IReadOnlyList<EncounterCombatant> InTurnOrder() =>
        _combatants
            .OrderBy(c => c.Initiative is null)
            .ThenByDescending(c => c.Initiative)
            .ThenByDescending(c => c.InitiativeBonus)
            .ThenBy(c => c.SortOrder)
            .ToList();

    public EncounterCombatant Get(Guid combatantId) =>
        _combatants.FirstOrDefault(c => c.Id == combatantId)
        ?? throw DomainException.NotFound(Strings.EncounterCombatantNotFound);

    public EncounterCombatant AddCharacter(Guid characterId, string name, int initiativeBonus, CombatantAttitude attitude, DateTimeOffset now)
    {
        if (_combatants.Any(c => c.CharacterId == characterId))
        {
            throw DomainException.Conflict(Strings.EncounterCharacterAlreadyPresent, "combatant-exists");
        }

        return Add(EncounterCombatant.ForCharacter(Guid.NewGuid(), CampaignId, characterId, name, initiativeBonus, attitude, NextSortOrder()), now);
    }

    public EncounterCombatant AddCreature(string creatureIndex, string name, int armorClass, int hitPointsMax, int initiativeBonus, CombatantAttitude attitude, DateTimeOffset now)
    {
        var baseName = name.Trim();
        var same = _combatants.Count(c => c.Name == baseName || (c.Name.StartsWith(baseName + " ", StringComparison.Ordinal) && int.TryParse(c.Name[(baseName.Length + 1)..], out _)));
        var numbered = same == 0 ? baseName : $"{baseName} {same + 1}";
        return Add(EncounterCombatant.ForCreature(Guid.NewGuid(), CampaignId, creatureIndex, numbered, armorClass, hitPointsMax, initiativeBonus, attitude, NextSortOrder()), now);
    }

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

    public void NextTurn(DateTimeOffset now)
    {
        var order = InTurnOrder();
        if (order.Count == 0)
        {
            throw DomainException.RuleViolation(Strings.EncounterAddCombatantsFirst);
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
            throw DomainException.RuleViolation(string.Format(Strings.EncounterTooManyCombatants, MaxCombatants));
        }

        _combatants.Add(combatant);
        Touch(now);
        return combatant;
    }

    private int NextSortOrder() => _combatants.Count == 0 ? 0 : _combatants.Max(c => c.SortOrder) + 1;
}
