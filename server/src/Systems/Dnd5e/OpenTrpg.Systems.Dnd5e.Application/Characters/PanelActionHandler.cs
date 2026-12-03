using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class PanelActionHandler(CharacterTracker tracker, ICatalogRepository catalog, ICharacterRepository characters, CounterEvents counters, IDateTimeProvider clock)
{
    public async Task<PanelActionResultDto> HandleAsync(Guid currentUserId, Guid characterId, PanelActionRequest request, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var entry = character.Classes.FirstOrDefault(c => c.ClassIndex == request.ClassIndex)
            ?? throw AppException.Validation("row", string.Format(Strings.CharPanelRowNotFound, request.Row));
        var definition = (await catalog.ListClassesByIndexAsync([entry.ClassIndex], cancellationToken)).FirstOrDefault();
        var subclass = entry.SubclassIndex is null ? null : (await catalog.ListSubclassesByIndexAsync([entry.SubclassIndex], cancellationToken)).FirstOrDefault();
        var row = PanelRow.Merge(definition?.Panel ?? [], subclass?.Panel ?? []).FirstOrDefault(r => r.Id == request.Row && r.AppliesAt(entry.Level))
            ?? throw AppException.Validation("row", string.Format(Strings.CharPanelRowNotFound, request.Row));
        var parameters = request.Params ?? new PanelActionParams(null, null, null, null, null);
        if (parameters.TargetCharacterId is not null && parameters.Target != "other")
        {
            throw AppException.Validation("params.target", Strings.CharPanelTargetOtherMissing);
        }

        if (parameters.TargetCharacterId is { } targetId
            && (await characters.GetOwnershipAsync(targetId, cancellationToken))?.CampaignId != character.CampaignId)
        {
            throw AppException.Validation("params.targetCharacterId", Strings.CharPanelTargetCharacterInvalid);
        }

        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var runner = new PanelEffectRunner(character, sheet, PanelResolver.Context(sheet, entry.ClassIndex, entry.Level, character), entry.ClassIndex, parameters, clock.UtcNow)
        {
            Round = row.Effects?.Any(e => e.Kind == PanelEffectKinds.Counter) == true ? await counters.RoundAsync(character, cancellationToken) : null,
        };

        var results = row.Kind switch
        {
            PanelKinds.Pool => runner.Pool(row),
            PanelKinds.Action or PanelKinds.State => runner.Action(row),
            PanelKinds.Target => runner.Target(row),
            PanelKinds.Die => runner.Die(row),
            PanelKinds.Boxes or PanelKinds.Counter => runner.Use(row),
            PanelKinds.StoredRolls => runner.StoredRoll(row),
            PanelKinds.HitPointCast => runner.HitPointCast(),
            _ => throw AppException.Validation("row", string.Format(Strings.CharPanelNotRunnable, row.Id)),
        };
        return new PanelActionResultDto(await tracker.SaveAsync(character, cancellationToken), results);
    }
}
