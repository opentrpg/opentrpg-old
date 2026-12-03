using System.Globalization;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record SetCompanionRequest(string BeastIndex, string Name);

public sealed class SetCompanionRequestValidator : AbstractValidator<SetCompanionRequest>
{
    public SetCompanionRequestValidator()
    {
        RuleFor(x => x.BeastIndex)
            .Must(b => !string.IsNullOrWhiteSpace(b)).WithMessage(_ => Strings.CharCompanionBeastRequired)
            .MaximumLength(CharacterCompanion.BeastIndexMaxLength).WithMessage(_ => Strings.CharCompanionBeastInvalid);
        RuleFor(x => x.Name)
            .Must(n => !string.IsNullOrWhiteSpace(n)).WithMessage(_ => Strings.CharCompanionNameRequired)
            .Must(n => n is null || n.Trim().Length <= CharacterCompanion.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharCompanionNameTooLong, CharacterCompanion.NameMaxLength));
    }
}

public sealed record CompanionHpRequest(int? Delta, int? Current);

public sealed class CompanionHpRequestValidator : AbstractValidator<CompanionHpRequest>
{
    public CompanionHpRequestValidator()
    {
        RuleFor(x => x).Must(x => (x.Delta is null) != (x.Current is null))
            .WithMessage(_ => Strings.CharCompanionHitPointsChangeRequired)
            .OverridePropertyName("delta");
        RuleFor(x => x.Delta).InclusiveBetween(-CharacterCompanion.MaxHitPoints, CharacterCompanion.MaxHitPoints)
            .WithMessage(_ => string.Format(Strings.CharCompanionDeltaRange, CharacterCompanion.MaxHitPoints));
        RuleFor(x => x.Current).InclusiveBetween(0, CharacterCompanion.MaxHitPoints)
            .WithMessage(_ => string.Format(Strings.CharCompanionHitPointsRange, CharacterCompanion.MaxHitPoints));
    }
}

public sealed record CompanionResult(CharacterDetailDto? Character, ChangeRequestDto? ChangeRequest);

public sealed record CompanionPayload(string BeastIndex, string BeastName, string Name, Guid? CompanionId = null)
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web);

    public string ToJson() => JsonSerializer.Serialize(this, Options);

    public static CompanionPayload? Parse(string json)
    {
        try
        {
            var payload = JsonSerializer.Deserialize<CompanionPayload>(json, Options);
            return payload is { BeastIndex.Length: > 0, Name.Length: > 0 } ? payload : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }
}

public sealed class SetCompanionHandler(
    Dnd5eCharacterLoader loader,
    CompanionPlanner planner,
    ICharacterCompanionRepository companions,
    ICharacterSheetService sheets,
    IChangeRequestRepository changeRequests,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<CompanionResult> HandleAsync(
        Guid currentUserId,
        Guid characterId,
        SetCompanionRequest request,
        CancellationToken cancellationToken = default,
        Guid? companionId = null,
        bool add = false)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        character.EnsureCanTrack(currentUserId, loaded.IsDm);
        var grant = await planner.GrantAsync(character, cancellationToken) ?? throw CompanionPlanner.NoCompanionFeature();
        var beast = await planner.RequireBeastAsync(grant.Rule, request.BeastIndex, cancellationToken);
        var name = CharacterCompanion.NormalizeName(request.Name);
        var all = await companions.ListByCharacterAsync(character.Id, cancellationToken);
        var existing = add ? null
            : companionId is { } id ? all.FirstOrDefault(c => c.Id == id) ?? throw CompanionPlanner.NoCompanion()
            : all.FirstOrDefault();
        var now = clock.UtcNow;

        var direct = existing is null
            || string.Equals(existing.BeastIndex, beast.Index, StringComparison.Ordinal)
            || character.ResolveSheetEdit(currentUserId, loaded.IsDm) == SheetEditMode.Direct;
        if (direct)
        {
            await planner.ApplyAsync(character, beast.Index, name, now, cancellationToken, existing?.Id, add || existing is null);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
            return new CompanionResult(await sheets.BuildDetailAsync(character, cancellationToken), null);
        }

        var before = new CompanionPayload(existing!.BeastIndex, (await planner.BeastAsync(existing.BeastIndex, cancellationToken))?.Name ?? existing.BeastIndex, existing.Name);
        var changeRequest = ChangeRequest.Create(
            character.CampaignId,
            character.Id,
            currentUserId,
            Dnd5eChangeRequestTypes.Companion,
            new CompanionPayload(beast.Index, beast.Name, name, existing.Id).ToJson(),
            now,
            before.ToJson());
        changeRequests.Add(changeRequest);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(character.CampaignId, character.Id, changeRequest.Id, now, cancellationToken);

        var view = (await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: changeRequest.Id), cancellationToken)).Single();
        return new CompanionResult(null, ChangeRequestDto.From(view, await systems.ForCampaignAsync(view.Request.CampaignId, cancellationToken)));
    }
}

public sealed class CompanionTrackingHandler(
    CharacterTracker tracker,
    CompanionPlanner planner,
    ICharacterCompanionRepository companions,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> TrackHitPointsAsync(Guid currentUserId, Guid characterId, CompanionHpRequest request, CancellationToken cancellationToken = default, Guid? companionId = null)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var companion = await FindAsync(character.Id, companionId, cancellationToken);
        var grant = await planner.GrantAsync(character, cancellationToken);
        var max = await planner.MaxHitPointsAsync(companion, grant, await planner.ContextAsync(character, grant, cancellationToken), cancellationToken);
        companion.TrackHitPoints(request.Delta, request.Current, max, clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task DeleteAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default, Guid? companionId = null)
    {
        var loaded = await tracker.LoadWithRoleAsync(currentUserId, characterId, cancellationToken);
        if (companionId is null && !loaded.IsDm)
        {
            throw AppException.Forbidden(Strings.CharCompanionDmOnlyRemove);
        }

        var companion = await FindAsync(loaded.Character.Id, companionId, cancellationToken);
        companions.Remove(companion);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await tracker.NotifyAsync(loaded.Character, cancellationToken);
    }

    private async Task<CharacterCompanion> FindAsync(Guid characterId, Guid? companionId, CancellationToken cancellationToken) =>
        companionId is { } id
            ? (await companions.ListByCharacterAsync(characterId, cancellationToken)).FirstOrDefault(c => c.Id == id) ?? throw CompanionPlanner.NoCompanion()
            : await companions.GetByCharacterAsync(characterId, cancellationToken) ?? throw CompanionPlanner.NoCompanion();
}
