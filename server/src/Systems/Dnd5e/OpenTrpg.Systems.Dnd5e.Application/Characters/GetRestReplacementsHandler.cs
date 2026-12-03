using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class GetRestReplacementsHandler(Dnd5eCharacterLoader loader, LevelUpPlanner planner, IContentTextSource texts)
{
    public async Task<RestReplacementsDto> HandleAsync(Guid currentUserId, Guid characterId, string? kind, CancellationToken cancellationToken = default)
    {
        var restKind = Enum.TryParse<RestKind>(kind?.Trim(), ignoreCase: true, out var parsed) && Enum.IsDefined(parsed)
            ? parsed
            : throw AppException.Validation("kind", Strings.PartyRestKindInvalid);
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        loaded.Character.EnsureCanTrack(currentUserId, loaded.IsDm);
        var choices = await planner.BuildRestReplacementsAsync(loaded.Character, restKind, cancellationToken);
        var resolved = await texts.GetAsync(cancellationToken);
        return new RestReplacementsDto(choices.Select(c => c.ToDto(resolved)).ToList());
    }
}
