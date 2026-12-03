using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class ClassDefinition
{
    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public int HitDie { get; init; }

    public IReadOnlyList<string> SavingThrows { get; init; } = [];

    public IReadOnlyList<string> ProficiencyNames { get; init; } = [];

    public string? SpellcastingAbility { get; init; }

    public bool IsSpellcaster { get; init; }

    public int SpellcastingLevel { get; init; }

    public bool IsPactCaster { get; init; }

    public string? SpellPreparation { get; init; }

    public int? SpellbookStartingSpells { get; init; }

    public bool UsesSpellbook => SpellbookStartingSpells is not null;

    public string SubclassFlavor { get; init; } = string.Empty;

    public string SkillChoicesJson { get; init; } = "{\"choose\":0,\"from\":[]}";

    public string StartingEquipmentText { get; init; } = string.Empty;

    public string? StartingEquipmentJson { get; init; }

    public StartingEquipment? StartingEquipment => Catalog.StartingEquipment.Parse(StartingEquipmentJson);

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public int SubclassLevel { get; init; }

    public string? SpellcastingJson { get; init; }

    public ClassSpellcastingInfo? Spellcasting => ClassSpellcastingInfo.Parse(SpellcastingJson);

    public string? MulticlassJson { get; init; }

    public ClassMulticlassing? Multiclassing => ClassMulticlassing.Parse(MulticlassJson);

    public string? ResourcesJson { get; init; }

    public IReadOnlyList<OptionResource> Resources => LevelChoiceJson.ParseResources(ResourcesJson, Source);

    public string? SpellListJson { get; init; }

    public ClassSpellList? SpellList => ClassSpellList.Parse(SpellListJson);

    public bool IsAuxiliary { get; init; }

    public string? PrerequisitesJson { get; init; }

    public OptionPrerequisites Prerequisites => LevelChoiceJson.ParsePrerequisites(PrerequisitesJson);

    public const int PrerequisitesTextMaxLength = 2000;

    public string? PrerequisitesText { get; init; }

    public bool CountsAsCasterLevel { get; init; }

    public bool MayGainSubclassSpellcasting =>
        SpellcastingLevel == 0 && !IsPactCaster && Spellcasting?.Progression is null or ClassSpellcastingInfo.HitPoints or ClassSpellcastingInfo.RitualsOnly;

    public string? SaveDcsJson { get; init; }

    public string? PanelJson { get; init; }

    public const int ColorLength = 7;

    public string? Color { get; init; }

    public IReadOnlyList<PanelRow> Panel => PanelRow.ParseAll(PanelJson);

    public IReadOnlyList<ClassSaveDc> SaveDcs => [.. ClassSaveDc.ParseAll(SaveDcsJson).Select(d => d with { Source = Source })];

    public bool PreparesSpells => (SpellPreparation ?? Spellcasting?.Preparation) == ClassSpellcastingInfo.Prepared;
}

public sealed record ClassSaveDc(string Name, string Ability)
{
    public const int NameMaxLength = 100;

    public string? LocalizedJson { get; init; }

    public string? Source { get; init; }

    public static IReadOnlyList<ClassSaveDc> ParseAll(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            using var document = System.Text.Json.JsonDocument.Parse(json);
            if (document.RootElement.ValueKind != System.Text.Json.JsonValueKind.Array)
            {
                return [];
            }

            var result = new List<ClassSaveDc>();
            foreach (var entry in document.RootElement.EnumerateArray())
            {
                if (entry.ValueKind == System.Text.Json.JsonValueKind.Object
                    && entry.TryGetProperty("name", out var name) && name.ValueKind == System.Text.Json.JsonValueKind.String
                    && entry.TryGetProperty("ability", out var ability) && ability.ValueKind == System.Text.Json.JsonValueKind.String
                    && Abilities.IsValid(ability.GetString()!))
                {
                    result.Add(new ClassSaveDc(name.GetString()!, ability.GetString()!)
                    {
                        LocalizedJson = entry.TryGetProperty("localized", out var localized) && localized.ValueKind == System.Text.Json.JsonValueKind.Object ? localized.GetRawText() : null,
                    });
                }
            }

            return result;
        }
        catch (System.Text.Json.JsonException)
        {
            return [];
        }
    }
}
