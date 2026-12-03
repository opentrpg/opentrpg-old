using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void ConditionRow(string path, PackConditionDefinitionJson condition, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "conditions", condition.Index);
        var name = RequiredText($"{path}.name", condition.Name, NameMaxLength);
        var description = Paragraphs($"{path}.description", condition.Description);
        if (index is not null)
        {
            rows.Conditions.Add(new ConditionDefinition
            {
                Index = index,
                Name = name,
                LocalizedJson = Localized(path, condition, condition.Localized),
                Description = description,
                ProvenanceJson = Provenance(path, condition.Provenance),
                Source = _id,
            });
        }
    }

    private void Rule(string path, PackRuleJson rule, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "rules", rule.Index);
        var title = RequiredText($"{path}.title", rule.Title, NameMaxLength);
        var category = NullableText($"{path}.category", rule.Category, RuleDefinition.CategoryMaxLength)?.ToLowerInvariant() ?? "general";
        var body = Paragraphs($"{path}.body", rule.Body);
        if (body.Count == 0)
        {
            AddError($"{path}.body", Strings.PackRequiredParagraph);
        }

        var tags = TextList($"{path}.tags", rule.Tags, RuleDefinition.MaxTags, ShortTextMaxLength);
        if (index is not null)
        {
            rows.Rules.Add(new RuleDefinition { Index = index, Title = title, LocalizedJson = Localized(path, rule, rule.Localized), Category = category, Body = body, Tags = tags, ProvenanceJson = Provenance(path, rule.Provenance), Source = _id });
        }
    }

    private void Reference(PackReferenceJson? reference, ContentPackRows rows)
    {
        if (reference is null)
        {
            return;
        }

        foreach (var (kind, entries) in ReferenceLists(reference))
        {
            ForEach($"reference.{kind}", entries, (path, entry) =>
            {
                var index = Index($"{path}.index", $"reference.{kind}", entry.Index);
                var name = RequiredText($"{path}.name", entry.Name, NameMaxLength);
                var description = Paragraphs($"{path}.description", entry.Description);
                var items = new List<string>();
                if (kind == ReferenceEntry.EquipmentCategories)
                {
                    ForEachText($"{path}.items", entry.Items, (itemPath, item) =>
                    {
                        if (Reference(itemPath, item) is { } itemIndex && !items.Contains(itemIndex))
                        {
                            items.Add(itemIndex);
                            _itemReferences.Add((itemPath, itemIndex, false));
                        }
                    });
                }
                else if (entry.Items is not null)
                {
                    AddError($"{path}.items", Strings.PackOnlyEquipmentCategoriesHaveItems);
                }

                if (kind == ReferenceEntry.SpellTags)
                {
                    if (index is not null)
                    {
                        TaggedSpells($"{path}.spells", index, entry.Spells, rows);
                    }
                }
                else if (entry.Spells is not null)
                {
                    AddError($"{path}.spells", Strings.PackOnlySpellTagsHaveSpells);
                }

                if (index is not null && kind == ReferenceEntry.EquipmentCategories)
                {
                    rows.EquipmentCategories.Add(new EquipmentCategory { Index = index, Name = name, ItemIndexes = items, Source = _id });
                }

                if (index is not null)
                {
                    rows.ReferenceEntries.Add(new ReferenceEntry
                    {
                        Kind = kind,
                        Index = index,
                        Name = name,
                        LocalizedJson = Localized(path, entry, entry.Localized),
                        DescriptionJson = JsonSerializer.Serialize(description),
                        ProvenanceJson = Provenance(path, entry.Provenance),
                        Source = _id,
                    });
                }
            });
        }
    }

    private static IEnumerable<(string Kind, List<PackReferenceEntryJson?>? Entries)> ReferenceLists(PackReferenceJson reference) =>
    [
        (ReferenceEntry.Languages, reference.Languages),
        (ReferenceEntry.WeaponProperties, reference.WeaponProperties),
        (ReferenceEntry.EquipmentCategories, reference.EquipmentCategories),
        (ReferenceEntry.DamageTypes, reference.DamageTypes),
        (ReferenceEntry.MagicSchools, reference.MagicSchools),
        (ReferenceEntry.Tools, reference.Tools),
        (ReferenceEntry.SpellTags, reference.SpellTags),
        (ReferenceEntry.ArmorProperties, reference.ArmorProperties),
    ];
}
