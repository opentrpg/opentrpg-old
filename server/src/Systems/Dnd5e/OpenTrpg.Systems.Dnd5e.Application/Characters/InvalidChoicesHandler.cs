using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class InvalidChoicesHandler(
    Dnd5eCharacterLoader loader,
    InvalidChoicesPlanner planner,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IContentTextSource texts,
    IDateTimeProvider clock)
{
    public async Task<InvalidChoicesDto> GetAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        loaded.Character.EnsureCanTrack(currentUserId, loaded.IsDm);
        var sheet = await sheets.CalculateAsync(loaded.Character, cancellationToken);
        var plan = await planner.PlanAsync(loaded.Character, sheet, cancellationToken);
        var resolved = await texts.GetAsync(cancellationToken);
        return new InvalidChoicesDto(
            loaded.Character.Id,
            plan.Select(p => InvalidChoicesPlanner.ToDto(p.Invalid)).ToList(),
            plan.Select(p => p.Choice.ToDto(resolved)).ToList());
    }

    public async Task<CharacterDetailDto> ReplaceAsync(Guid currentUserId, Guid characterId, ReplaceInvalidChoicesRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        character.EnsureCanTrack(currentUserId, loaded.IsDm);
        var now = clock.UtcNow;
        await ApplyAsync(character, request, now, cancellationToken);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
        return await sheets.BuildDetailAsync(character, cancellationToken);
    }

    public async Task ApplyAsync(Dnd5eCharacter character, ReplaceInvalidChoicesRequest request, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var sheet = await sheets.CalculateAsync(character, cancellationToken);
        var plan = await planner.PlanAsync(character, sheet, cancellationToken);
        if (plan.Count == 0)
        {
            throw AppException.Conflict(Strings.CharInvalidNothingToReplace);
        }

        var answers = request.Choices ?? [];
        if (answers.FirstOrDefault(a => plan.All(p => p.Choice.Rule.Key != a.Key?.Trim())) is { } unknown)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharInvalidNoPendingReplacement, unknown.Key));
        }

        await planner.ApplyAsync(character, plan, answers, now, cancellationToken);
        await sheets.RecalculateAsync(character, cancellationToken);
    }
}
