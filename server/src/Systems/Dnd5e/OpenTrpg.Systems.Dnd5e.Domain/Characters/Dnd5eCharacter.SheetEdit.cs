using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public const int UnclassedNpcHitPoints = 4;

    public static string UnclassedNpcHitPointsNote => Strings.SheetUnclassedNpcHitPointsNote;

    public bool IsUnclassedNpc => Character.OwnerUserId is null && _classes.Count == 0;

    public void GiveUnclassedNpcHitPoints(DateTimeOffset now)
    {
        if (!IsUnclassedNpc || _overrides.Any(o => o.Field == OverrideFields.HitPointsMax))
        {
            return;
        }

        _overrides.Add(CharacterOverride.Create(Id, new OverrideEntry(OverrideFields.HitPointsMax, UnclassedNpcHitPoints, UnclassedNpcHitPointsNote)));
        Touch(now);
    }

    public void RefreshHitPoints(int maxHp)
    {
        var max = Math.Max(0, maxHp);
        HitPointsCurrent = Status == CharacterStatus.Draft ? max : Math.Min(HitPointsCurrent, max);
    }

    public void ApplySheetEdit(SheetEdit edit, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(edit);

        var profile = Character.PrepareProfile(edit.Profile);
        var background = PrepareBackground(edit);
        var race = edit.RaceIndex is null ? RaceIndex : NormalizeOptional(edit.RaceIndex, IndexMaxLength, Strings.SheetLabelRace);
        var subrace = edit.SubraceIndex is not null
            ? NormalizeOptional(edit.SubraceIndex, IndexMaxLength, Strings.SheetLabelSubrace)
            : race == RaceIndex ? SubraceIndex : null;
        if (subrace is not null && race is null)
        {
            throw DomainException.RuleViolation(Strings.SheetSubraceWithoutRace);
        }

        var backgroundIndex = edit.BackgroundIndex is null ? BackgroundIndex : NormalizeOptional(edit.BackgroundIndex, IndexMaxLength, Strings.SheetLabelBackground);
        var alignment = edit.Alignment is null ? Alignment : NormalizeOptional(edit.Alignment, AlignmentMaxLength, Strings.SheetLabelAlignment);
        edit.BaseAbilities?.Validate();
        var classes = edit.Classes is null ? null : NormalizeClasses(edit.Classes);
        var proficiencies = edit.Proficiencies is null ? null : NormalizeProficiencies(edit.Proficiencies);
        var spells = edit.Spells is null ? null : NormalizeSpells(edit.Spells);
        if (spells is not null && edit.KeepSpellPreparation)
        {
            spells = spells
                .Select(e => _spells.FirstOrDefault(s => s.SpellIndex == e.SpellIndex && s.ClassIndex == e.ClassIndex) is { } existing && !e.AlwaysPrepared
                    ? e with { IsPrepared = existing.IsPrepared }
                    : e)
                .ToList();
        }

        var overrides = edit.Overrides is null ? null : NormalizeOverrides(edit.Overrides);
        var hpMode = edit.HpMode ?? HpMode;
        EnsureHpModeConsistent(hpMode, overrides?.Select(o => o.Field) ?? _overrides.Select(o => o.Field));
        var backgroundDetail = edit.BackgroundDetail is null
            ? BackgroundDetail
            : NormalizePersonality(edit.BackgroundDetail, Strings.SheetBackgroundDetailsLabel, BackgroundDetailMaxLength);

        DropStaleOriginChoices(race, subrace, backgroundIndex);
        Character.ApplyProfile(profile);
        ApplyBackground(background);
        RaceIndex = race;
        SubraceIndex = subrace;
        BackgroundIndex = backgroundIndex;
        Alignment = alignment;
        ApplyRacialBonuses = edit.ApplyRacialBonuses ?? ApplyRacialBonuses;
        HpMode = hpMode;
        if (edit.BaseAbilities is { } abilities)
        {
            ApplyBaseAbilities(abilities);
        }

        if (classes is not null)
        {
            ApplyClasses(classes);
        }

        if (proficiencies is not null)
        {
            ApplyProficiencies(proficiencies);
        }

        if (spells is not null)
        {
            ApplySpells(spells);
        }

        if (overrides is not null)
        {
            ApplyOverrides(overrides);
        }

        if (proficiencies is not null || spells is not null)
        {
            ReapplyOriginChoiceEffects();
        }

        BackgroundDetail = backgroundDetail;
        Touch(now);
    }

    public void SetBaseAbilities(AbilityScores abilities, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(abilities);
        abilities.Validate();
        ApplyBaseAbilities(abilities);
        Touch(now);
    }

    public void SetHpMode(HpMode mode, DateTimeOffset now)
    {
        EnsureHpModeConsistent(mode, _overrides.Select(o => o.Field));
        HpMode = mode;
        Touch(now);
    }

    public void ReplaceClasses(IEnumerable<ClassEntry> classes, DateTimeOffset now)
    {
        ApplyClasses(NormalizeClasses(classes));
        Touch(now);
    }

    public void ReplaceProficiencies(IEnumerable<ProficiencyEntry> proficiencies, DateTimeOffset now)
    {
        ApplyProficiencies(NormalizeProficiencies(proficiencies));
        Touch(now);
    }

    public void ReplaceSpells(IEnumerable<SpellEntry> spells, DateTimeOffset now)
    {
        ApplySpells(NormalizeSpells(spells));
        Touch(now);
    }

    public void ReplaceOverrides(IEnumerable<OverrideEntry> overrides, DateTimeOffset now)
    {
        var normalized = NormalizeOverrides(overrides);
        EnsureHpModeConsistent(HpMode, normalized.Select(o => o.Field));
        ApplyOverrides(normalized);
        Touch(now);
    }
}
