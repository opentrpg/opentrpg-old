using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private static ClassDefinition MapClass(ClassJson c, IReadOnlyList<SubclassJson> subclasses, IReadOnlyDictionary<string, IReadOnlyList<StartingItem>> contents)
    {
        var ability = c.Spellcasting?.SpellcastingAbility?.Index;
        return new ClassDefinition
        {
            Index = c.Index,
            Name = c.Name ?? c.Index,
            HitDie = c.HitDie ?? 0,
            SavingThrows = Indexes(c.SavingThrows),
            ProficiencyNames = (c.Proficiencies ?? [])
                .Where(p => p.Index is null || !p.Index.StartsWith("saving-throw-", StringComparison.Ordinal))
                .Select(p => p.Name ?? p.Index ?? string.Empty)
                .Where(n => n.Length > 0)
                .ToList(),
            SpellcastingAbility = ability,
            IsSpellcaster = ability is not null,
            SpellcastingLevel = ability is null ? 0 : SpellcastingLevels.GetValueOrDefault(c.Index),
            IsPactCaster = PactCasters.Contains(c.Index),
            SubclassFlavor = subclasses.FirstOrDefault(s => s.Class?.Index == c.Index)?.SubclassFlavor ?? string.Empty,
            StartingEquipmentText = StartingEquipment(c.StartingEquipment, c.StartingEquipmentOptions, null),
            StartingEquipmentJson = StructuredStartingEquipment(
                c.StartingEquipment, c.StartingEquipmentOptions, StartingWealth.GetValueOrDefault(c.Index), null, contents).ToJson(),
            SkillChoicesJson = SkillChoices(c.ProficiencyChoices),
            MulticlassJson = Multiclassing(c),
        };
    }

    private static string SkillChoices(List<ProficiencyChoiceJson>? choices)
    {
        const string prefix = "skill-";
        foreach (var choice in choices ?? [])
        {
            var indexes = (choice.From?.Options ?? [])
                .Select(o => o.Item?.Index)
                .ToList();
            if (indexes.Count == 0 || indexes.Any(i => i is null || !i.StartsWith(prefix, StringComparison.Ordinal)))
            {
                continue;
            }

            return JsonSerializer.Serialize(new
            {
                choose = choice.Choose ?? 0,
                from = indexes.Select(i => i![prefix.Length..]).ToList(),
            });
        }

        return "{\"choose\":0,\"from\":[]}";
    }

    private static ClassLevel MapClassLevel(LevelJson l)
    {
        var slots = new int[ClassLevel.SpellSlotLevels];
        if (l.Spellcasting is { } spellcasting)
        {
            for (var level = 1; level <= ClassLevel.SpellSlotLevels; level++)
            {
                if (spellcasting.TryGetProperty($"spell_slots_level_{level}", out var value) && value.ValueKind == JsonValueKind.Number)
                {
                    slots[level - 1] = value.GetInt32();
                }
            }
        }

        return new ClassLevel
        {
            Index = l.Index,
            ClassIndex = l.Class?.Index ?? string.Empty,
            Level = l.Level ?? 0,
            ProfBonus = l.ProfBonus ?? 0,
            AbilityScoreBonuses = l.AbilityScoreBonuses ?? 0,
            FeatureIndexes = Indexes(l.Features),
            ClassSpecificJson = l.ClassSpecific is { ValueKind: JsonValueKind.Object } specific ? specific.GetRawText() : "{}",
            CantripsKnown = OptionalInt(l.Spellcasting, "cantrips_known"),
            SpellsKnown = OptionalInt(l.Spellcasting, "spells_known"),
            SpellSlots = slots,
        };
    }

    private static SubclassDefinition MapSubclass(SubclassJson s) => new()
    {
        Index = s.Index,
        ClassIndex = s.Class?.Index ?? string.Empty,
        Name = s.Name ?? s.Index,
        Flavor = s.SubclassFlavor ?? string.Empty,
        Description = s.Desc ?? [],
    };

    private static SubclassLevel MapSubclassLevel(LevelJson l) => new()
    {
        Index = l.Index,
        SubclassIndex = l.Subclass!.Index!,
        Level = l.Level ?? 0,
        FeatureIndexes = Indexes(l.Features),
    };

    private static FeatureDefinition MapFeature(FeatureJson f) => new()
    {
        Index = f.Index,
        Name = f.Name ?? f.Index,
        ClassIndex = f.Class?.Index ?? string.Empty,
        SubclassIndex = f.Subclass?.Index,
        Level = f.Level ?? 0,
        Description = f.Desc ?? [],
    };

    private static List<string> Indexes(IEnumerable<ReferenceJson>? references) =>
        (references ?? []).Select(r => r.Index).OfType<string>().ToList();

    private static int? OptionalInt(JsonElement? element, string property) =>
        element is { ValueKind: JsonValueKind.Object } e && e.TryGetProperty(property, out var value) && value.ValueKind == JsonValueKind.Number
            ? value.GetInt32()
            : null;
}
