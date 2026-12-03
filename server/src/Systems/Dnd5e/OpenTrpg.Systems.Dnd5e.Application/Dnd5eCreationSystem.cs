using OpenTrpg.Core.Application.ContentPacks;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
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

public sealed class Dnd5eCreationSystem(
    Dnd5eCharacterParts parts,
    IDnd5eCharacterRepository characters,
    ICharacterSheetService sheets,
    OriginChoicesPlanner originChoices,
    OriginChoicesHandler originChoicesHandler,
    SpellPreparationPlanner preparation,
    IContentTextSource texts,
    IDateTimeProvider clock) : ICreationSystem
{
    public async Task InitializeAsync(CharacterRef character, JsonElement? creation, CancellationToken cancellationToken = default)
    {
        var fields = CreationFields.Parse(creation);
        var created = Dnd5eCharacter.Create(character.Character);
        if (fields.HeightInches is not null || fields.WeightPounds is not null)
        {
            created.SetHeightAndWeight(fields.HeightInches, fields.WeightPounds, clock.UtcNow);
        }

        await sheets.RecalculateAsync(created, cancellationToken);
        characters.Add(created);
        character.System = created;
    }

    public async Task<JsonObject> GetOriginChoicesAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        return Dnd5eCharacterParts.ToJsonObject(OriginChoicesPlanner.ToDto(loaded, await originChoices.PlanAsync(loaded, cancellationToken), await texts.GetAsync(cancellationToken)));
    }

    public async Task SaveOriginChoicesAsync(CharacterRef character, JsonElement answers, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var request = Dnd5eCharacterParts.FromJson<SaveOriginChoicesRequest>(answers)
            ?? throw AppException.Validation("choices", Strings.Dnd5eCreationChoicesInvalid);
        await originChoicesHandler.ApplyAsync(loaded, request, clock.UtcNow, cancellationToken);
    }

    public async Task EnsureReadyForSubmitAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        if (loaded.RaceIndex is null)
        {
            throw AppException.Validation("raceIndex", Strings.Dnd5eCreationRaceMissing);
        }

        if (loaded.Classes.Count == 0)
        {
            throw AppException.Validation("classes", Strings.Dnd5eCreationClassMissing);
        }

        await EnsureReadyForActivationAsync(character, cancellationToken);
    }

    public async Task EnsureReadyForActivationAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        if (!loaded.IsUnclassedNpc)
        {
            await originChoices.EnsureCompleteAsync(loaded, cancellationToken);
        }
    }

    public async Task PrepareActivationAsync(CharacterRef character, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        loaded.GiveUnclassedNpcHitPoints(now);
        var sheet = await sheets.CalculateAsync(loaded, cancellationToken);
        loaded.EnterPlay(sheet.HitPointsMax);
        await preparation.RequireInitialPreparationAsync(loaded, now, cancellationToken);
    }
}
