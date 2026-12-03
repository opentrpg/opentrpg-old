using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class GetLevelUpPlanHandler(Dnd5eCharacterLoader characters, LevelUpPlanner planner, IContentTextSource texts)
{
    public async Task<LevelUpPlanDto> HandleAsync(Guid currentUserId, Guid characterId, string? classIndex, CancellationToken cancellationToken = default)
    {
        var loaded = await characters.LoadAsync(characterId, currentUserId, cancellationToken);
        LevelUpRules.EnsureCanLevelUp(loaded, currentUserId);
        var plan = await planner.BuildAsync(loaded.Character, classIndex, new HashSet<string>(StringComparer.Ordinal), cancellationToken);
        return plan.ToDto(await texts.GetAsync(cancellationToken));
    }
}
