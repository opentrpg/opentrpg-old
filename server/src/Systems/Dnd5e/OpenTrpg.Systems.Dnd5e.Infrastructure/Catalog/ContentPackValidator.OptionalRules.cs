using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void OptionalRule(string path, PackOptionalRuleJson rule, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "optionalRules", rule.Index);
        var kind = Closed($"{path}.kind", rule.Kind, OptionalRuleKinds.All, required: true);
        var name = RequiredText($"{path}.name", rule.Name, NameMaxLength);
        var description = Paragraphs($"{path}.description", rule.Description);
        if (description.Count == 0)
        {
            AddError($"{path}.description", Strings.PackRequiredParagraph);
        }

        var parameters = OptionalRuleParameters($"{path}.parameters", rule.Parameters);
        foreach (var required in kind is null ? [] : OptionalRuleKinds.RequiredParameters(kind))
        {
            if (!parameters.Any(p => p.Index == required))
            {
                AddError($"{path}.parameters", string.Format(Strings.PackOptionalRuleParameterMissing, required));
            }
        }

        if (index is not null && kind is not null)
        {
            rows.OptionalRules.Add(new OptionalRuleDefinition
            {
                Index = index,
                Kind = kind,
                Name = name,
                LocalizedJson = Localized(path, rule, rule.Localized),
                Description = description,
                ParametersJson = OptionalRuleParameter.Serialize(parameters),
                ProvenanceJson = Provenance(path, rule.Provenance),
                Source = _id,
            });
        }
    }

    private List<OptionalRuleParameter> OptionalRuleParameters(string path, List<PackOptionalRuleParameterJson?>? parameters)
    {
        var result = new List<OptionalRuleParameter>();
        if (parameters is { Count: > OptionalRuleDefinition.MaxParameters })
        {
            AddError(path, string.Format(Strings.PackMaxEntries, OptionalRuleDefinition.MaxParameters));
            return result;
        }

        ForEach(path, parameters, (parameterPath, parameter) =>
        {
            var index = Reference($"{parameterPath}.index", parameter.Index);
            if (index is null)
            {
                AddError($"{parameterPath}.index", Strings.PackRequiredField);
            }

            var name = RequiredText($"{parameterPath}.name", parameter.Name, NameMaxLength);
            var localized = Localized(parameterPath, parameter, parameter.Localized);
            var min = RequiredInt($"{parameterPath}.min", parameter.Min, 0, Dnd5eCharacter.MaxPoints);
            var max = RequiredInt($"{parameterPath}.max", parameter.Max, min ?? 0, Dnd5eCharacter.MaxPoints);
            var value = RequiredInt($"{parameterPath}.default", parameter.Default, min ?? 0, max ?? Dnd5eCharacter.MaxPoints);
            if (index is not null && min is not null && max is not null && value is not null)
            {
                if (result.Any(p => p.Index == index))
                {
                    AddError($"{parameterPath}.index", string.Format(Strings.PackPanelIdDuplicate, index));
                    return;
                }

                result.Add(new OptionalRuleParameter(index, min.Value, max.Value, value.Value) { Name = name, Localized = localized == LocalizedText.Empty ? null : System.Text.Json.Nodes.JsonNode.Parse(localized)!.AsObject() });
            }
        });
        return result;
    }
}
