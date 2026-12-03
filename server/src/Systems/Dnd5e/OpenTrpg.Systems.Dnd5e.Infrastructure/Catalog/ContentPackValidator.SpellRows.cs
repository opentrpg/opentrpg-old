using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void Spell(string path, PackSpellJson spell, ContentPackRows rows, Dictionary<string, string> packSubclasses)
    {
        var index = Index($"{path}.index", "spells", spell.Index);
        var name = RequiredText($"{path}.name", spell.Name, NameMaxLength);
        var level = RequiredInt($"{path}.level", spell.Level, 0, 9);

        var school = RequiredText($"{path}.school", spell.School, ShortTextMaxLength).ToLowerInvariant();
        if (school.Length > 0 && !Schools.Contains(school))
        {
            AddError($"{path}.school", string.Format(Strings.PackSchoolUnknown, string.Join(", ", Schools)));
        }

        var components = new List<string>();
        ForEachText($"{path}.components", spell.Components, (componentPath, component) =>
        {
            var upper = component.ToUpperInvariant();
            if (upper is not ("V" or "S" or "M"))
            {
                AddError(componentPath, Strings.PackComponentUnknown);
            }
            else if (!components.Contains(upper))
            {
                components.Add(upper);
            }
        });

        var classes = new List<string>();
        void AddClass(string classPath, string classIndex)
        {
            if (!_classes.ContainsKey(classIndex))
            {
                AddError(classPath, string.Format(Strings.PackClassNotInCatalog, classIndex));
            }
            else if (!classes.Contains(classIndex))
            {
                classes.Add(classIndex);
            }
        }

        ForEachText($"{path}.classes", spell.Classes, AddClass);
        ForEachText($"{path}.lists", spell.Lists, AddClass);

        var subclasses = new List<string>();
        ForEachText($"{path}.subclasses", spell.Subclasses, (subclassPath, subclassIndex) =>
        {
            if (!_context.SrdSubclasses.ContainsKey(subclassIndex) && !packSubclasses.ContainsKey(subclassIndex))
            {
                AddError(subclassPath, string.Format(Strings.PackSubclassNotInSrdOrPack, subclassIndex));
            }
            else if (!subclasses.Contains(subclassIndex))
            {
                subclasses.Add(subclassIndex);
            }
        });

        var attackType = NullableText($"{path}.attackType", spell.AttackType, 16)?.ToLowerInvariant();
        if (attackType is not (null or "melee" or "ranged"))
        {
            AddError($"{path}.attackType", Strings.PackRangeMeleeRangedNull);
        }

        var dcAbility = NullableText($"{path}.dcAbility", spell.DcAbility, 8)?.ToLowerInvariant();
        if (dcAbility is not null && !Abilities.IsValid(dcAbility))
        {
            AddError($"{path}.dcAbility", Strings.PackAbilityUnknownHint);
        }

        var damageJson = SpellDamage($"{path}.damage", spell.Damage);
        var heal = LevelMap($"{path}.healAtSlotLevel", spell.HealAtSlotLevel, 1, 9);
        var category = SpellCategories.Derive(heals: heal is not null, dealsDamage: damageJson is not null, hasSavingThrow: dcAbility is not null);
        if (spell.Category is not null)
        {
            if (SpellCategories.TryParse(spell.Category) is { } parsed)
            {
                category = parsed;
            }
            else
            {
                AddError($"{path}.category", string.Format(Strings.PackSpellCategoryUnknown, string.Join(", ", Enum.GetNames<SpellCategory>())));
            }
        }

        var castingTime = RequiredText($"{path}.castingTime", spell.CastingTime, ShortTextMaxLength);
        var duration = RequiredText($"{path}.duration", spell.Duration, ShortTextMaxLength);
        var definition = new SpellDefinition
        {
            Index = index ?? string.Empty,
            Name = name,
            LocalizedJson = Localized(path, spell, spell.Localized),
            Level = level ?? 0,
            School = school.Length == 0 ? string.Empty : CultureInfo.InvariantCulture.TextInfo.ToTitleCase(school),
            CastingTime = castingTime,
            Range = RequiredText($"{path}.range", spell.Range, ShortTextMaxLength),
            Components = components,
            Material = NullableText($"{path}.material", spell.Material, LongTextMaxLength),
            Duration = duration,
            Concentration = SpellFlags.Concentration(spell.Concentration ?? false, duration),
            Ritual = SpellFlags.Ritual(spell.Ritual ?? false, castingTime),
            Trigger = Trigger($"{path}.trigger", spell.Trigger),
            Sound = SoundReference($"{path}.sound", spell.Sound),
            Description = Paragraphs($"{path}.description", spell.Description),
            HigherLevel = Paragraphs($"{path}.higherLevel", spell.HigherLevel),
            ClassIndexes = classes,
            SubclassIndexes = subclasses,
            AttackType = attackType,
            DamageJson = damageJson,
            HealJson = heal is null ? null : JsonSerializer.Serialize(heal, CamelCase),
            DcAbility = dcAbility,
            Category = category,
            ProvenanceJson = Provenance(path, spell.Provenance),
            Source = _id,
        };

        var tags = SpellTagList($"{path}.tags", spell.Tags);
        if (index is not null)
        {
            rows.Spells.Add(definition);
            rows.SpellTags.AddRange(tags.Select(tag => new SpellTag { Tag = tag, SpellIndex = index, Source = _id }));
        }
    }

    private string? SpellDamage(string path, List<PackSpellDamageJson?>? damage)
    {
        if (damage is null)
        {
            return null;
        }

        var parts = new List<object>();
        var single = damage.Count == 1;
        for (var i = 0; i < damage.Count; i++)
        {
            var partPath = single ? path : $"{path}[{i}]";
            if (damage[i] is not { } part)
            {
                AddError(partPath, Strings.PackEntryNull);
                continue;
            }

            var type = NullableText($"{partPath}.type", part.Type, 32);
            var atSlotLevel = LevelMap($"{partPath}.atSlotLevel", part.AtSlotLevel, 1, 9);
            var atCharacterLevel = LevelMap($"{partPath}.atCharacterLevel", part.AtCharacterLevel, 1, 20);
            if (atSlotLevel is null && atCharacterLevel is null)
            {
                AddError(partPath, Strings.PackNeedsSlotOrCharacterLevel);
                continue;
            }

            parts.Add(new { type, atSlotLevel, atCharacterLevel });
        }

        return parts.Count == 0 ? null : JsonSerializer.Serialize(parts, CamelCase);
    }

    private SortedDictionary<int, string>? LevelMap(string path, Dictionary<string, string?>? source, int min, int max)
    {
        if (source is null || source.Count == 0)
        {
            return null;
        }

        var map = new SortedDictionary<int, string>();
        foreach (var (key, value) in source)
        {
            if (!int.TryParse(key, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level < min || level > max)
            {
                AddError($"{path}.{key}", string.Format(Strings.PackLevelInvalidKeys, min, max));
                continue;
            }

            var dice = RequiredText($"{path}.{key}", value, Dnd5eItemLimits.DiceMaxLength);
            if (dice.Length > 0)
            {
                map[level] = dice;
            }
        }

        return map.Count == 0 ? null : map;
    }
}
