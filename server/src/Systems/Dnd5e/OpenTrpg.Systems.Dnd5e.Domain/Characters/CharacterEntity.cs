using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public enum EntityStatus
{
    Active,

    Inactive,

    Lost,
}

public sealed record EntityHit(int Absorbed, int Taken, int Overflow);

public sealed partial class CharacterEntity : EntityBase
{
    public const int KeyMaxLength = 100;
    public const int NameMaxLength = 100;
    public const int MaxHitPoints = 999;

    private CharacterEntity()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid CharacterId { get; private set; }

    public EntityKind Kind { get; private set; }

    public string EntityKey { get; private set; } = string.Empty;

    public string SourceIndex { get; private set; } = string.Empty;

    public string? FormIndex { get; private set; }

    public string Name { get; private set; } = string.Empty;

    public int HitPointsCurrent { get; private set; }

    public int TemporaryHitPoints { get; private set; }

    public int? FormHitPointsMax { get; private set; }

    public EntityStatus Status { get; private set; }

    public bool QuickRepair { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    public bool IsForm => Kind == EntityKind.Form;

    public static CharacterEntity CreateVehicle(Guid campaignId, Guid characterId, EntityRule rule, string sourceIndex, string? name, int maxHp, DateTimeOffset now) =>
        Create(campaignId, characterId, rule, sourceIndex, name, maxHp, now);

    public static CharacterEntity CreateForm(Guid campaignId, Guid characterId, EntityRule rule, string sourceIndex, string? formIndex, string? name, int maxHp, DateTimeOffset now)
    {
        var form = Create(campaignId, characterId, rule, sourceIndex, name, maxHp, now);
        form.FormIndex = formIndex;
        form.FormHitPointsMax = form.HitPointsCurrent;
        return form;
    }

    private static CharacterEntity Create(Guid campaignId, Guid characterId, EntityRule rule, string sourceIndex, string? name, int maxHp, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rule);
        return new CharacterEntity
        {
            Id = Guid.NewGuid(),
            CampaignId = campaignId,
            CharacterId = characterId,
            Kind = rule.Kind,
            EntityKey = rule.Key,
            SourceIndex = sourceIndex,
            Name = NormalizeName(string.IsNullOrWhiteSpace(name) ? rule.Name : name),
            HitPointsCurrent = Math.Clamp(maxHp, 0, MaxHitPoints),
            Status = maxHp > 0 ? EntityStatus.Active : EntityStatus.Inactive,
            SlotWindowOpen = rule.Kind == EntityKind.Vehicle,
            CreatedAt = now,
            UpdatedAt = now,
        };
    }

    public EntityHit TakeDamage(int amount, DateTimeOffset now)
    {
        if (amount < 0)
        {
            throw DomainException.RuleViolation(Strings.SheetDamageNegative);
        }

        var absorbed = Math.Min(TemporaryHitPoints, amount);
        TemporaryHitPoints -= absorbed;
        var taken = Math.Min(HitPointsCurrent, amount - absorbed);
        HitPointsCurrent -= taken;
        if (amount > 0)
        {
            QuickRepair = false;
            SlotWindowOpen = false;
        }

        if (HitPointsCurrent == 0 && Status == EntityStatus.Active)
        {
            Status = EntityStatus.Inactive;
        }

        UpdatedAt = now;
        return new EntityHit(absorbed, taken, amount - absorbed - taken);
    }

    public void Restore(int amount, int maxHp, DateTimeOffset now)
    {
        EnsureNotLost();
        if (amount < 0)
        {
            throw DomainException.RuleViolation(Strings.SheetHealingNegative);
        }

        HitPointsCurrent = Math.Clamp(HitPointsCurrent + amount, 0, Math.Max(HitPointsCurrent, Math.Min(MaxHitPoints, maxHp)));
        Refresh(now);
    }

    public void SetHitPoints(int? current, int? temporary, int maxHp, DateTimeOffset now)
    {
        EnsureNotLost();
        var max = Math.Clamp(maxHp, 0, MaxHitPoints);
        if (current is { } value && (value < 0 || value > max))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetCurrentHitPointsRange, max));
        }

        if (temporary is < 0 or > Dnd5eCharacter.MaxTemporaryHitPoints)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetTemporaryHitPointsRange, Dnd5eCharacter.MaxTemporaryHitPoints));
        }

        HitPointsCurrent = current ?? HitPointsCurrent;
        TemporaryHitPoints = temporary ?? TemporaryHitPoints;
        Refresh(now);
    }

    public void RestoreFull(int maxHp, DateTimeOffset now)
    {
        HitPointsCurrent = Math.Clamp(maxHp, 0, MaxHitPoints);
        QuickRepair = false;
        Status = EntityStatus.Active;
        Refresh(now);
    }

    public int CurrentWithin(int maxHp) => Math.Clamp(HitPointsCurrent, 0, Math.Max(0, maxHp));

    private void Refresh(DateTimeOffset now)
    {
        if (Status != EntityStatus.Lost)
        {
            Status = HitPointsCurrent > 0 ? EntityStatus.Active : EntityStatus.Inactive;
        }

        if (Status == EntityStatus.Active)
        {
            QuickRepair = false;
        }

        UpdatedAt = now;
    }

    private void EnsureNotLost()
    {
        if (Status == EntityStatus.Lost)
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntityLost, Name));
        }
    }

    public static string NormalizeName(string? name)
    {
        var trimmed = name?.Trim() ?? string.Empty;
        if (trimmed.Length == 0)
        {
            throw DomainException.RuleViolation(Strings.SheetEntityNameRequired);
        }

        return trimmed.Length > NameMaxLength
            ? throw DomainException.RuleViolation(string.Format(Strings.SheetEntityNameTooLong, NameMaxLength))
            : trimmed;
    }
}
