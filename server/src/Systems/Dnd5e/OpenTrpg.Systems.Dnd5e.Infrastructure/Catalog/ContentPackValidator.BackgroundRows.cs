using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void Background(string path, PackBackgroundJson background, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "backgrounds", background.Index);
        var skills = new List<string>();
        ForEachText($"{path}.skillProficiencies", background.SkillProficiencies, (skillPath, skill) =>
        {
            var key = skill.ToLowerInvariant();
            if (_skills.TryGetValue(key, out var skillName))
            {
                skills.Add(skillName);
            }
            else
            {
                AddError(skillPath, string.Format(Strings.PackSkillUnknownAnimal, skill));
            }
        });

        var definition = new BackgroundDefinition
        {
            Index = index ?? string.Empty,
            Name = RequiredText($"{path}.name", background.Name, NameMaxLength),
            FeatureName = OptionalText($"{path}.featureName", background.FeatureName, NameMaxLength),
            FeatureDescription = Paragraphs($"{path}.featureDescription", background.FeatureDescription),
            SkillProficiencies = skills,
            StartingEquipmentText = OptionalText($"{path}.startingEquipmentText", background.StartingEquipmentText, LongTextMaxLength),
            StartingEquipmentJson = background.StartingEquipment is { } equipment ? ParseStartingEquipment($"{path}.startingEquipment", equipment) : null,
            ChoicesJson = OriginChoices($"{path}.choices", background.Choices),
            PersonalityJson = background.Personality is { } personality ? Personality($"{path}.personality", personality)?.ToJson() : null,
            OptionalTablesJson = BackgroundTables($"{path}.optionalTables", background.OptionalTables) is { Count: > 0 } tables
                ? BackgroundTable.ToJson(tables)
                : null,
            ProvenanceJson = Provenance(path, background.Provenance),
            Source = _id,
        };

        if (index is not null)
        {
            rows.Backgrounds.Add(definition);
        }
    }
}
