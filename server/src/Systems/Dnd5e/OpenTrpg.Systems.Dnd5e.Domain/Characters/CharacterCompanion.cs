using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class CharacterCompanion : EntityBase
{
    public const int NameMaxLength = 100;
    public const int BeastIndexMaxLength = 100;
    public const int MaxHitPoints = 999;

    private CharacterCompanion()
    {
    }

    public Guid CharacterId { get; private set; }

    public string BeastIndex { get; private set; } = string.Empty;

    public string Name { get; private set; } = string.Empty;

    public int HitPointsCurrent { get; private set; }

    public int? HitPointsMaxOverride { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    public static CharacterCompanion Create(Guid characterId, string beastIndex, string name, int maxHp, DateTimeOffset now) => new()
    {
        CharacterId = characterId,
        BeastIndex = NormalizeBeast(beastIndex),
        Name = NormalizeName(name),
        HitPointsCurrent = Math.Clamp(maxHp, 0, MaxHitPoints),
        CreatedAt = now,
        UpdatedAt = now,
    };

    public void Rename(string name, DateTimeOffset now)
    {
        Name = NormalizeName(name);
        UpdatedAt = now;
    }

    public void ChangeBeast(string beastIndex, string name, int maxHp, DateTimeOffset now)
    {
        BeastIndex = NormalizeBeast(beastIndex);
        Name = NormalizeName(name);
        HitPointsCurrent = Math.Clamp(maxHp, 0, MaxHitPoints);
        UpdatedAt = now;
    }

    public void TrackHitPoints(int? delta, int? current, int maxHp, DateTimeOffset now)
    {
        if ((delta is null) == (current is null))
        {
            throw DomainException.RuleViolation(Strings.SheetCompanionHitPointsInput);
        }

        var max = Math.Max(0, maxHp);
        if (current is { } value && (value < 0 || value > max))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetCompanionHitPointsRange, max));
        }

        HitPointsCurrent = current ?? Math.Clamp(Math.Min(HitPointsCurrent, max) + delta!.Value, 0, max);
        UpdatedAt = now;
    }

    public void RestoreHitPoints(int maxHp, DateTimeOffset now)
    {
        HitPointsCurrent = Math.Clamp(maxHp, 0, MaxHitPoints);
        UpdatedAt = now;
    }

    public int CurrentWithin(int maxHp) => Math.Clamp(HitPointsCurrent, 0, Math.Max(0, maxHp));

    public static string NormalizeName(string? name)
    {
        var trimmed = name?.Trim() ?? string.Empty;
        if (trimmed.Length == 0)
        {
            throw DomainException.RuleViolation(Strings.SheetCompanionNameRequired);
        }

        if (trimmed.Length > NameMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetCompanionNameTooLong, NameMaxLength));
        }

        return trimmed;
    }

    private static string NormalizeBeast(string? beastIndex)
    {
        var trimmed = beastIndex?.Trim() ?? string.Empty;
        if (trimmed.Length == 0 || trimmed.Length > BeastIndexMaxLength)
        {
            throw DomainException.RuleViolation(Strings.SheetCompanionBeastRequired);
        }

        return trimmed;
    }
}
