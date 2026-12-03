using System.Text.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CreationFields(int? HeightInches, int? WeightPounds)
{
    public static CreationFields Parse(JsonElement? creation)
    {
        if (creation is not { ValueKind: JsonValueKind.Object } json)
        {
            return new CreationFields(null, null);
        }

        CreationFields? fields;
        try
        {
            fields = json.Deserialize<CreationFields>(JsonSerializerOptions.Web);
        }
        catch (JsonException)
        {
            throw AppException.Validation("system", Strings.Dnd5eCreationFieldsInvalid);
        }

        var errors = new Dictionary<string, string[]>();
        if (fields?.HeightInches is { } height && height is < Dnd5eCharacter.MinHeightInches or > Dnd5eCharacter.MaxHeightInches)
        {
            errors["system.heightInches"] = [SheetPatchValidator.HeightMessage];
        }

        if (fields?.WeightPounds is { } weight && weight is < Dnd5eCharacter.MinWeightPounds or > Dnd5eCharacter.MaxWeightPounds)
        {
            errors["system.weightPounds"] = [SheetPatchValidator.WeightMessage];
        }

        return errors.Count > 0 ? throw AppException.Validation(errors) : fields ?? new CreationFields(null, null);
    }
}
