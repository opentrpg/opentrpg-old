using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Encounters;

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

    public Guid? CharacterId { get; private set; }

    public string? CreatureIndex { get; private set; }

    public string Name { get; private set; } = string.Empty;

    public int? Initiative { get; private set; }

    public int InitiativeBonus { get; private set; }

    public CombatantAttitude Attitude { get; private set; }

    public Guid? PortraitFileId { get; private set; }

    public int ArmorClass { get; private set; }

    public int HitPointsMax { get; private set; }

    public int HitPointsCurrent { get; private set; }

    public int TemporaryHitPoints { get; private set; }

    public int SortOrder { get; private set; }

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
            throw DomainException.RuleViolation(string.Format(Strings.EncounterInitiativeRange, MinInitiative, MaxInitiative));
        }

        Initiative = initiative;
    }

    public void SetAttitude(CombatantAttitude attitude) => Attitude = attitude;

    public void SetPortrait(Guid? fileId) => PortraitFileId = fileId;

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

    public void Heal(int amount)
    {
        RequireCreature();
        if (amount > 0)
        {
            HitPointsCurrent = Math.Min(HitPointsMax, HitPointsCurrent + amount);
        }
    }

    public void GrantTemporaryHitPoints(int amount)
    {
        RequireCreature();
        TemporaryHitPoints = Math.Max(TemporaryHitPoints, Math.Clamp(amount, 0, MaxHitPoints));
    }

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
            throw DomainException.RuleViolation(Strings.EncounterCharacterHitPointsOnSheet);
        }
    }

    private static string CleanName(string name)
    {
        var clean = (name ?? string.Empty).Trim();
        if (clean.Length == 0)
        {
            throw DomainException.RuleViolation(Strings.EncounterNameRequired);
        }

        return clean.Length > NameMaxLength ? clean[..NameMaxLength] : clean;
    }
}
