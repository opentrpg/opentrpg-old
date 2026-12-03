using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record RetrainFeatDto(string Index, string Name, IReadOnlyList<string> Description, string? PrerequisitesText, bool Eligible, string? Reason, AbilityIncreaseDto? AbilityIncrease)
{
    public string? OriginalName { get; init; }
}

public sealed record RetrainChoiceDto(
    Guid ChoiceId,
    string ClassIndex,
    int Level,
    string Label,
    IReadOnlyDictionary<string, int>? Asi,
    ChoiceItemDto? Feat,
    string? Ability,
    IReadOnlyDictionary<string, int> AbilityScores,
    IReadOnlyDictionary<string, int> AbilityMax,
    IReadOnlyList<RetrainFeatDto> Feats);

public sealed record RetrainingDto(Guid CharacterId, IReadOnlyList<RetrainChoiceDto> Choices);

public sealed record RetrainRequest(Guid ChoiceId, IReadOnlyDictionary<string, int>? Asi, string? Feat, string? Ability);

public sealed record RetrainResult(CharacterDetailDto? Character, ChangeRequestDto? ChangeRequest);
