using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.ChangeRequests;

namespace OpenTrpg.Core.Application.Characters;

public sealed record CharacterDetailDto
{
    public required Guid Id { get; init; }

    public required Guid CampaignId { get; init; }

    public required Guid? OwnerUserId { get; init; }

    public required string? OwnerDisplayName { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? PreviousOwnerName { get; init; }

    public required string Name { get; init; }

    public required string Status { get; init; }

    public required int CopperPieces { get; init; }

    public required string Notes { get; init; }

    public required string Backstory { get; init; }

    public required string PersonalityTraits { get; init; }

    public required string Ideals { get; init; }

    public required string Bonds { get; init; }

    public required string Flaws { get; init; }

    public required int? HeightInches { get; init; }

    public required int? WeightPounds { get; init; }

    public required Guid? PortraitFileId { get; init; }

    public required string? PortraitUrl { get; init; }

    public required DateTimeOffset CreatedAt { get; init; }

    public required DateTimeOffset UpdatedAt { get; init; }

    public required IReadOnlyList<ChangeRequestDto> PendingChangeRequests { get; init; }

    [JsonExtensionData]
    public Dictionary<string, JsonElement>? SystemFields { get; init; }
}

public sealed record CharacterSummaryDto
{
    public required Guid Id { get; init; }

    public required Guid CampaignId { get; init; }

    public required Guid? OwnerUserId { get; init; }

    public required string? OwnerDisplayName { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? PreviousOwnerName { get; init; }

    public required string Name { get; init; }

    public required string Status { get; init; }

    public required string? PortraitUrl { get; init; }

    [JsonExtensionData]
    public Dictionary<string, JsonElement>? SystemFields { get; init; }
}
