using System.Reflection;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eSheetSystem(
    Dnd5eCharacterParts parts,
    ICharacterSheetService sheets,
    IDnd5eCharacterRepository characters,
    ICatalogRepository catalog,
    IEquippedGearProvider gearProvider,
    IValidator<SheetPatch> patchValidator,
    Campaigns.CreationRulesChecker creationRules,
    Characters.Entities.EntityOccupancies occupancies,
    IContentTextSource texts) : ISheetSystem
{
    private static readonly SheetSchema SchemaValue = new(
        typeof(SheetPatch).GetProperties(BindingFlags.Public | BindingFlags.Instance)
            .Where(p => p.GetCustomAttribute<JsonIgnoreAttribute>() is not { Condition: JsonIgnoreCondition.Always })
            .Select(p => JsonNamingPolicy.CamelCase.ConvertName(p.Name))
            .ToList(),
        OverrideFields.Fixed,
        [OverrideFields.AbilityPrefix, OverrideFields.SavePrefix, OverrideFields.SkillPrefix]);

    public SheetSchema Schema => SchemaValue;

    public string EditRequestType => Dnd5eChangeRequestTypes.EditSheet;

    public async Task<SystemSheet> CalculateAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        return new Dnd5eSystemSheet(loaded, await sheets.CalculateAsync(loaded, cancellationToken));
    }

    public async Task<IReadOnlyDictionary<Guid, SystemSheet>> CalculateManyAsync(IReadOnlyList<CharacterRef> references, CancellationToken cancellationToken = default)
    {
        var missing = references.Where(r => r.System is not Dnd5eCharacter).Select(r => r.Id).ToList();
        if (missing.Count > 0)
        {
            var loaded = (await characters.ListByIdsAsync(missing, cancellationToken)).ToDictionary(c => c.Id);
            foreach (var reference in references.Where(r => r.System is not Dnd5eCharacter))
            {
                reference.System = loaded.GetValueOrDefault(reference.Id) ?? throw CharacterErrors.CharacterNotFound();
            }
        }

        var list = references.Select(r => (Dnd5eCharacter)r.System!).ToList();
        var sheetCatalog = await SheetCatalog.LoadAsync(catalog, list, includeSpells: false, cancellationToken);
        sheetCatalog.Texts = await texts.GetAsync(cancellationToken);
        var gear = await gearProvider.GetAsync(list.Select(c => c.Id).ToList(), cancellationToken, list.ToDictionary(c => c.Id, sheetCatalog.Enhancements));
        var seats = await occupancies.FactsAsync(list.Select(c => c.Id), cancellationToken);
        return list.ToDictionary(
            c => c.Id,
            c => (SystemSheet)new Dnd5eSystemSheet(
                c,
                SheetCalculator.Calculate(sheetCatalog.InputFor(c, gear.GetValueOrDefault(c.Id) ?? EquippedGear.None) with { Occupancy = seats.GetValueOrDefault(c.Id) }),
                sheetCatalog));
    }

    public async Task<SystemSheet> RecalculateAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        return new Dnd5eSystemSheet(loaded, await sheets.RecalculateAsync(loaded, cancellationToken));
    }

    public async Task<JsonObject> ValidateEditAsync(CharacterRef character, JsonElement patch, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var parsed = await ParseAsync(patch, cancellationToken);
        await sheets.EnsureCatalogReferencesAsync(loaded, parsed.ToSheetEdit(), cancellationToken);
        return JsonNode.Parse(SheetPatchJson.Serialize(parsed)) as JsonObject ?? [];
    }

    public async Task ApplyEditAsync(CharacterRef character, JsonElement patch, DateTimeOffset now, CancellationToken cancellationToken = default) =>
        await ApplyAsync(character, await ParseAsync(patch, cancellationToken), keepSpellPreparation: false, now, cancellationToken);

    public async Task ApplyAsync(CharacterRef character, SheetPatch patch, bool keepSpellPreparation, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        await creationRules.EnsurePatchAsync(loaded, patch, cancellationToken);
        var edit = patch.ToSheetEdit() with { KeepSpellPreparation = keepSpellPreparation };
        await sheets.EnsureCatalogReferencesAsync(loaded, edit, cancellationToken);
        var firstClass = loaded.OrderedClasses.FirstOrDefault()?.ClassIndex;
        loaded.ApplySheetEdit(edit, now);
        if ((patch.Classes is not null || patch.Proficiencies is not null)
            && (loaded.Status == CharacterStatus.Draft || loaded.OrderedClasses.FirstOrDefault()?.ClassIndex != firstClass))
        {
            await FirstClassProficiencies.SyncAsync(catalog, loaded, firstClass, cancellationToken);
        }

        if (edit.Classes is not null)
        {
            await ChoiceGrants.ApplyAsync(catalog, loaded, [], now, cancellationToken);
        }

        await sheets.RecalculateAsync(loaded, cancellationToken);
    }

    public async Task<bool> ApplyWithoutApprovalAsync(CharacterRef character, JsonObject patch, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var parsed = SheetPatchJson.TryDeserialize(patch.ToJsonString()) ?? new SheetPatch();
        if (!parsed.HasHeightOrWeight)
        {
            return false;
        }

        var loaded = await parts.LoadAsync(character, cancellationToken);
        loaded.SetHeightAndWeight(SheetPatch.ClearableNumber(parsed.HeightInches), SheetPatch.ClearableNumber(parsed.WeightPounds), now);
        foreach (var field in SheetPatch.HeightAndWeightFields)
        {
            patch.Remove(field);
        }

        return true;
    }

    public async Task<JsonObject> SnapshotAsync(CharacterRef character, JsonElement patch, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var parsed = Parse(patch);
        return JsonNode.Parse(SheetPatchJson.Serialize(SheetPatchSnapshot.Before(loaded, parsed))) as JsonObject ?? [];
    }

    public async Task<JsonObject> BuildDetailAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        return Dnd5eCharacterParts.ToJsonObject(await sheets.BuildSystemDetailAsync(loaded, cancellationToken));
    }

    public RosterLine BuildRosterLine(CharacterRef character, SystemSheet sheet, bool canViewSheet)
    {
        var calculated = (Dnd5eSystemSheet)sheet;
        var c = calculated.Character;
        var sheetCatalog = calculated.Catalog ?? throw new InvalidOperationException("The roster sheet carries its catalog.");
        var line = new Dnd5eRosterLineDto(
            sheetCatalog.RaceName(c.RaceIndex),
            c.OrderedClasses
                .Select(k => new CharacterClassSummaryDto(
                    k.ClassIndex,
                    sheetCatalog.ClassName(k.ClassIndex),
                    sheetCatalog.SubclassName(k.SubclassIndex),
                    k.Level))
                .ToList(),
            c.TotalLevel,
            canViewSheet ? c.HitPointsCurrent : null,
            canViewSheet ? calculated.Sheet.HitPointsMax : null);
        return new RosterLine(Dnd5eCharacterParts.ToJsonObject(line));
    }

    public static SheetPatch Parse(JsonElement patch) =>
        SheetPatchJson.TryDeserialize(patch.GetRawText())
            ?? throw AppException.Validation("payload", Strings.Dnd5eSheetPayloadInvalid);

    public async Task<SheetPatch> ParseAsync(JsonElement patch, CancellationToken cancellationToken, string? errorField = null)
    {
        var parsed = Parse(patch);
        var validation = await patchValidator.ValidateAsync(parsed, cancellationToken);
        if (!validation.IsValid && errorField is null)
        {
            throw AppException.Validation(validation.Errors
                .GroupBy(e => JsonNamingPolicy.CamelCase.ConvertName(e.PropertyName))
                .ToDictionary(g => g.Key, g => g.Select(e => e.ErrorMessage).Distinct().ToArray()));
        }

        if (!validation.IsValid)
        {
            var error = validation.Errors[0];
            throw AppException.Validation(errorField ?? JsonNamingPolicy.CamelCase.ConvertName(error.PropertyName), error.ErrorMessage);
        }

        return parsed;
    }
}
