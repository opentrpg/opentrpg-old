using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public bool SyncRaceGrants(OptionGrants? race, OptionGrants? subrace, DateTimeOffset now)
    {
        if (race is not null && subrace is not null && SubraceIndex is not null && subrace.HasSpells)
        {
            var overridden = subrace.Spells.Select(s => s.Index).Concat(subrace.Cantrips).ToHashSet(StringComparer.Ordinal);
            race = race with
            {
                Spells = race.Spells.Where(s => !overridden.Contains(s.Index)).ToList(),
                Cantrips = race.Cantrips.Where(c => !overridden.Contains(c)).ToList(),
            };
        }

        var changed = SyncGrants(OriginChoiceKeys.RaceGrantPrefix, RaceIndex is null ? null : race, Strings.SheetLabelRace, now);
        changed |= SyncGrants(OriginChoiceKeys.SubraceGrantPrefix, SubraceIndex is null ? null : subrace, Strings.SheetLabelSubrace, now);
        return changed;
    }

    private bool SyncGrants(string prefix, OptionGrants? grants, string origin, DateTimeOffset now)
    {
        var level = Math.Max(1, TotalLevel);
        var desired = new (string Suffix, string Kind, string Name, IEnumerable<string> Items)[]
        {
            ("skills", OriginChoiceKeys.SkillKind, Strings.SheetGrantSkills, grants?.Skills ?? []),
            ("armor", OriginChoiceKeys.ArmorKind, Strings.SheetGrantArmor, grants?.Armor ?? []),
            ("weapons", OriginChoiceKeys.WeaponKind, Strings.SheetGrantWeapons, grants?.Weapons ?? []),
            ("tools", OriginChoiceKeys.ToolKind, Strings.SheetGrantTools, grants?.Tools ?? []),
            ("languages", OriginChoiceKeys.LanguageKind, Strings.SheetGrantLanguages, grants?.Languages ?? []),
            ("saving-throws", OriginChoiceKeys.SavingThrowKind, Strings.SheetGrantSavingThrows, grants?.SavingThrows ?? []),
            ("cantrips", OriginChoiceKeys.CantripKind, Strings.SheetGrantCantrips, grants?.Cantrips ?? []),
            ("spells", OriginChoiceKeys.SpellKind, Strings.SheetGrantSpells, (grants?.Spells ?? []).Where(s => (s.MinLevel ?? 0) <= level).Select(s => s.Index)),
        };

        var changed = false;
        var keys = new HashSet<string>(StringComparer.Ordinal);
        foreach (var (suffix, kind, name, items) in desired)
        {
            var key = prefix + suffix;
            keys.Add(key);
            var indexes = items.Where(i => !string.IsNullOrWhiteSpace(i)).Select(i => i.Trim()).Distinct(StringComparer.Ordinal).ToList();
            var existing = OriginChoice(key);
            if (indexes.Count == 0)
            {
                changed |= existing is not null && RemoveOriginChoices(k => k == key);
                continue;
            }

            if (existing is not null && existing.Selection.Kind == kind && existing.Selection.Selected.Select(s => s.Index).SequenceEqual(indexes, StringComparer.Ordinal))
            {
                ApplyOriginChoiceEffects(existing);
                continue;
            }

            RecordOriginChoice(
                key,
                new ChoiceSelection { Kind = kind, Name = string.Format(Strings.SheetOriginChoiceName, name, origin), Selected = indexes.Select(i => new ChoiceItem(i, i)).ToList() },
                now);
            changed = true;
        }

        changed |= RemoveOriginChoices(k => k.StartsWith(prefix, StringComparison.Ordinal) && !k[prefix.Length..].Contains('.', StringComparison.Ordinal) && !keys.Contains(k));
        return changed;
    }

    public bool SyncGroupGrants(RaceChoices? race, RaceChoices? subrace, RaceChoices? background, DateTimeOffset now)
    {
        var changed = SyncGroupGrants(OriginChoiceKeys.RacePrefix, RaceIndex is null ? null : race, Strings.SheetLabelRace, now);
        changed |= SyncGroupGrants(OriginChoiceKeys.SubracePrefix, SubraceIndex is null ? null : subrace, Strings.SheetLabelSubrace, now);
        changed |= SyncGroupGrants(OriginChoiceKeys.BackgroundPrefix, BackgroundIndex is null ? null : background, Strings.SheetLabelBackground, now);
        return changed;
    }

    private bool SyncGroupGrants(string prefix, RaceChoices? choices, string origin, DateTimeOffset now)
    {
        var kinds = new (string Segment, string Kind, string Name, IReadOnlyList<GrantGroup> Groups)[]
        {
            (OriginChoiceKeys.Skills, OriginChoiceKeys.SkillKind, Strings.SheetGrantSkills, choices?.Skills ?? []),
            (OriginChoiceKeys.Languages, OriginChoiceKeys.LanguageKind, Strings.SheetGrantLanguages, choices?.Languages ?? []),
            (OriginChoiceKeys.Tools, OriginChoiceKeys.ToolKind, Strings.SheetGrantTools, choices?.Tools ?? []),
        };
        var changed = false;
        var keys = new HashSet<string>(StringComparer.Ordinal);
        foreach (var (segment, kind, name, groups) in kinds)
        {
            foreach (var group in groups.Where(g => g.Fixed.Count > 0))
            {
                var key = OriginChoiceKeys.GroupGrant(prefix, segment, group.Key);
                keys.Add(key);
                var items = group.Fixed.Select(f => new ChoiceItem(f.Index, f.Name)).ToList();
                if (OriginChoice(key) is { } existing && existing.Selection.Kind == kind
                    && existing.Selection.Selected.Select(s => s.Index).SequenceEqual(items.Select(i => i.Index), StringComparer.Ordinal))
                {
                    ApplyOriginChoiceEffects(existing);
                    continue;
                }

                RecordOriginChoice(key, new ChoiceSelection { Kind = kind, Name = string.Format(Strings.SheetOriginChoiceName, group.Label ?? name, origin), Selected = items }, now);
                changed = true;
            }
        }

        var grantPrefix = OriginChoiceKeys.GrantPrefix(prefix);
        changed |= RemoveOriginChoices(k => k.StartsWith(grantPrefix, StringComparison.Ordinal) && k[grantPrefix.Length..].Contains('.', StringComparison.Ordinal) && !keys.Contains(k));
        return changed;
    }

    private void RemoveOriginProficiency(ProficiencyType type, string key, ProficiencySource source)
    {
        if (FindProficiency(type, key) is { } proficiency && proficiency.Source == source && !proficiency.Expertise)
        {
            _proficiencies.Remove(proficiency);
        }
    }

    public static ProficiencySource OriginProficiencySource(string key) =>
        OriginChoiceKeys.IsBackground(key) ? ProficiencySource.Background : ProficiencySource.Race;
}
