using System.Text.Json;
using System.Text.Json.Nodes;
using FluentValidation;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public static class Dnd5eItemRules
{
    private static readonly ItemSystemDtoValidator TemplateValidator = new();

    private static readonly ItemSystemOverridesDtoValidator OverridesValidator = new();

    public static void ValidateTemplate(JsonObject? system, IValidationSink errors) =>
        Validate(system, TemplateValidator, errors);

    public static void ValidateOverrides(JsonObject? system, IValidationSink errors) =>
        Validate(system, OverridesValidator, errors);

    public static ItemSystemData NormalizeTemplate(JsonObject? system)
    {
        var dto = Checked(system, TemplateValidator) ?? new ItemSystemDto();
        var rules = dto.ToRules();
        return new ItemSystemData(rules.ToJson().ToJsonString(), rules.Tags());
    }

    public static string? NormalizeOverrides(JsonObject? system) =>
        Checked(system, OverridesValidator)?.ToDomain().Normalize().ToJsonString();

    public static string? CatalogFilterProblem(string filter, string value) =>
        filter == ItemCatalogFilters.Rarity && !CatalogQueryDefaults.TryParseEnum<ItemRarity>(value, out _)
            ? string.Format(Strings.ItemRarityListInvalid, string.Join(", ", Enum.GetNames<ItemRarity>()))
            : null;

    public static string? CatalogFilterTag(string filter, string? value) => filter switch
    {
        ItemCatalogFilters.Rarity => CatalogQueryDefaults.TryParseEnum<ItemRarity>(value, out var rarity) ? Dnd5eItemTags.Rarity(rarity) : null,
        ItemCatalogFilters.Magic => Dnd5eItemTags.AnyRarity,
        _ => null,
    };

    private static T? Read<T>(JsonObject? system, IValidationSink errors)
        where T : class
    {
        if (system is null)
        {
            return null;
        }

        try
        {
            return system.Deserialize<T>(JsonSerializerOptions.Web) ?? throw new JsonException();
        }
        catch (Exception e) when (e is JsonException or InvalidOperationException or FormatException)
        {
            errors.Add("system", Strings.Dnd5eItemDataInvalid);
            return null;
        }
    }

    private static T? Validate<T>(JsonObject? system, IValidator<T> validator, IValidationSink errors)
        where T : class
    {
        if (Read<T>(system, errors) is not { } dto)
        {
            return null;
        }

        foreach (var error in validator.Validate(dto).Errors)
        {
            errors.Add(error.PropertyName, error.ErrorMessage);
        }

        return dto;
    }

    private static T? Checked<T>(JsonObject? system, IValidator<T> validator)
        where T : class
    {
        var errors = new ErrorList();
        var dto = Validate(system, validator, errors);
        return errors.Count == 0
            ? dto
            : throw AppException.Validation(errors.GroupBy(e => e.Field).ToDictionary(g => g.Key, g => g.Select(e => e.Message).ToArray()));
    }

    private sealed class ErrorList : List<(string Field, string Message)>, IValidationSink
    {
        void IValidationSink.Add(string field, string message) => Add((field, message));
    }
}
