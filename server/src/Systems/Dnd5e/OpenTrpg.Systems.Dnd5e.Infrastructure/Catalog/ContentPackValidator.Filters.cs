using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? Filter(string path, PackChoiceFilterJson? filter)
    {
        if (filter is null)
        {
            return null;
        }

        var spellList = NullableText($"{path}.spellList", filter.SpellList, IndexMaxLength)?.ToLowerInvariant();
        if (spellList is not null && spellList != ChoiceFilter.AnyList && !_classes.ContainsKey(spellList))
        {
            AddError($"{path}.spellList", Strings.PackMustBeCatalogClassOrAny);
        }

        var levels = new List<int>();
        for (var i = 0; i < (filter.SpellLevels?.Count ?? 0); i++)
        {
            if (RequiredInt($"{path}.spellLevels[{i}]", filter.SpellLevels![i], 0, 9) is { } spellLevel && !levels.Contains(spellLevel))
            {
                levels.Add(spellLevel);
            }
        }

        var source = NullableText($"{path}.source", filter.Source, ShortTextMaxLength)?.ToLowerInvariant();
        if (source is not null && !FilterSources.Contains(source))
        {
            AddError($"{path}.source", string.Format(Strings.PackAllowedValues, string.Join(", ", FilterSources)));
        }

        var schools = new List<string>();
        ForEachText($"{path}.schools", filter.Schools, (schoolPath, value) =>
        {
            var school = value.ToLowerInvariant();
            if (!SpellSchools.All.Contains(school, StringComparer.Ordinal))
            {
                AddError(schoolPath, string.Format(Strings.PackSchoolUnknown, string.Join(", ", SpellSchools.All)));
            }
            else if (!schools.Contains(school))
            {
                schools.Add(school);
            }
        });

        var exceptAt = new List<int>();
        for (var i = 0; i < (filter.SchoolsExceptAt?.Count ?? 0); i++)
        {
            if (RequiredInt($"{path}.schoolsExceptAt[{i}]", filter.SchoolsExceptAt![i], 1, 20) is { } exceptLevel && !exceptAt.Contains(exceptLevel))
            {
                exceptAt.Add(exceptLevel);
            }
        }

        if (exceptAt.Count > 0 && schools.Count == 0)
        {
            AddError($"{path}.schoolsExceptAt", Strings.PackOnlyWithSchools);
        }

        var weaponCategories = new List<string>();
        ForEachText($"{path}.weaponCategories", filter.WeaponCategories, (categoryPath, value) =>
        {
            var category = value.ToLowerInvariant();
            if (!WeaponCategories.Contains(category))
            {
                AddError(categoryPath, string.Format(Strings.PackAllowedValues, string.Join(", ", WeaponCategories)));
            }
            else if (!weaponCategories.Contains(category))
            {
                weaponCategories.Add(category);
            }
        });

        var tags = SpellTagList($"{path}.tags", filter.Tags);
        var tools = TextList($"{path}.tools", filter.Tools, 20, IndexMaxLength);
        return LevelChoiceJson.Serialize(new
        {
            tags = tags.Count > 0 ? tags : null,
            tools = tools.Count > 0 ? tools : null,
            spellList,
            spellLevels = levels,
            maxSpellLevelBySlots = filter.MaxSpellLevelBySlots ?? false,
            source,
            cantripsOnly = filter.CantripsOnly ?? false,
            schools = schools.Count > 0 ? schools : null,
            schoolsExceptAt = exceptAt.Count > 0 ? exceptAt.Order().ToList() : null,
            weaponCategories = weaponCategories.Count > 0 ? weaponCategories : null,
            firearms = filter.Firearms,
            ritualOnly = filter.RitualOnly == true ? true : (bool?)null,
        });
    }

    private void CheckLevelChoiceReferences(ContentPackRows rows)
    {
        var sets = (_context.OptionSets ?? new Dictionary<string, string>())
            .Where(s => IsOtherSource(s.Value))
            .Select(s => s.Key)
            .Concat(rows.OptionSets.Select(s => s.SetId))
            .ToHashSet(StringComparer.Ordinal);
        foreach (var (path, setId) in _setReferences.Where(r => !sets.Contains(r.SetId)))
        {
            AddError(path, string.Format(Strings.PackOptionSetNotFound, setId));
        }

        var options = (_context.Options ?? new Dictionary<string, (string SetId, string Source)>())
            .Where(o => IsOtherSource(o.Value.Source))
            .Select(o => (Index: o.Key, o.Value.SetId))
            .Concat(rows.Options.Select(o => (o.Index, o.SetId)))
            .ToLookup(o => o.Index, o => o.SetId, StringComparer.Ordinal);
        foreach (var (path, setId, index) in _optionReferences)
        {
            if (!options.Contains(index) || (setId is not null && !options[index].Contains(setId, StringComparer.Ordinal)))
            {
                AddError(path, setId is null
                    ? string.Format(Strings.PackOptionNotFound, index)
                    : string.Format(Strings.PackOptionNotInSet, index, setId));
            }
        }

        var spells = (_context.Spells ?? new Dictionary<string, string>())
            .Where(s => IsOtherSource(s.Value))
            .Select(s => s.Key)
            .Concat(rows.Spells.Select(s => s.Index))
            .ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index) in _spellReferences.Where(r => !spells.Contains(r.Index)))
        {
            AddError(path, string.Format(Strings.PackSpellNotInCatalogOrPack, index));
        }

        var races = (_context.Races ?? new Dictionary<string, string>())
            .Where(r => IsOtherSource(r.Value))
            .Select(r => r.Key)
            .Concat(rows.Races.Select(r => r.Index))
            .ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index) in _raceReferences.Where(r => !races.Contains(r.Index)))
        {
            AddError(path, string.Format(Strings.PackRaceNotFound, index));
        }

        var classes = _context.Classes.Keys.Concat(rows.Classes.Select(c => c.Index)).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index) in _classReferences.Where(r => !classes.Contains(r.Index)))
        {
            AddError(path, string.Format(Strings.PackClassNotFound, index));
        }

        var subclasses = _context.SrdSubclasses.Keys.Concat(rows.Subclasses.Select(c => c.Index)).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index) in _subclassReferences.Where(r => !subclasses.Contains(r.Index)))
        {
            AddError(path, string.Format(Strings.PackSubclassNotFound, index));
        }
    }
}
