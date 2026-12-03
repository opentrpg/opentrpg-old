using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record OptionCostDto(string Resource, string ResourceName, int Amount)
{
    public string Label => $"{Amount} {ResourceName}";
}

public sealed record OptionRequirementDto(string ChoiceKey, string Index);

public sealed record CharacterOptionCostDto(string Index, string Name, string Resource, string ResourceName, int Amount)
{
    public string Label => $"{Amount} {ResourceName}";
}

public static class OptionCosts
{
    public static string ResourceName(string key, Dnd5eCharacter? character, IEnumerable<OptionDefinition>? options = null, Func<string, string?>? catalogName = null) =>
        catalogName?.Invoke(key)
        ?? character?.Resources.FirstOrDefault(r => r.Key == key)?.Name
        ?? options?.Select(o => o.Resource).FirstOrDefault(r => r?.Key == key)?.Name
        ?? key;

    public static OptionCostDto? Of(OptionDefinition? option, Dnd5eCharacter? character, IEnumerable<OptionDefinition>? options = null, Func<string, string?>? catalogName = null) =>
        option?.Cost is { } cost ? new OptionCostDto(cost.Resource, ResourceName(cost.Resource, character, options, catalogName), cost.Amount) : null;

    public static List<CharacterOptionCostDto> ForCharacter(Dnd5eCharacter character, Func<string, OptionDefinition?> option, Func<string, string?>? catalogName = null, Func<OptionDefinition, string>? optionName = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(option);
        var result = new List<CharacterOptionCostDto>();
        foreach (var pick in character.ActivePicks())
        {
            if (result.Any(r => r.Index == pick.Item.Index) || option(pick.Item.Index) is not { Cost: { } cost } definition)
            {
                continue;
            }

            result.Add(new CharacterOptionCostDto(definition.Index, optionName?.Invoke(definition) ?? definition.Name, cost.Resource, ResourceName(cost.Resource, character, catalogName: catalogName), cost.Amount));
        }

        return result;
    }
}
