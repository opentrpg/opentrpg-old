using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.ChangeRequests;

public sealed record ChangeRequestDto(
    Guid Id,
    Guid CampaignId,
    Guid CharacterId,
    string CharacterName,
    Guid RequestedByUserId,
    string RequestedByDisplayName,
    string Type,
    string TypeLabel,
    JsonElement Payload,
    string Status,
    Guid? ResolvedByUserId,
    string? ResolvedByDisplayName,
    DateTimeOffset? ResolvedAt,
    string? Comment,
    DateTimeOffset CreatedAt,
    JsonElement? Before)
{
    private static readonly JsonElement EmptyObject = JsonDocument.Parse("{}").RootElement.Clone();

    public static ChangeRequestDto From(ChangeRequestView view, IGameSystem system)
    {
        var request = view.Request;
        return new ChangeRequestDto(
            request.Id,
            request.CampaignId,
            request.CharacterId,
            view.CharacterName,
            request.RequestedByUserId,
            view.RequestedByDisplayName,
            request.Type,
            LabelOf(system, request.Type),
            ParsePayload(request.PayloadJson),
            request.Status.ToString(),
            request.ResolvedByUserId,
            view.ResolvedByDisplayName,
            request.ResolvedAt,
            request.Comment,
            request.CreatedAt,
            request.BeforeJson is null ? null : ParsePayload(request.BeforeJson));
    }

    public static string LabelOf(IGameSystem system, string type) => type switch
    {
        ChangeRequestTypes.Activate => Strings.ChangeRequestTypeActivate,
        ChangeRequestTypes.AddItem => Strings.ChangeRequestTypeAddItem,
        ChangeRequestTypes.RemoveItem => Strings.ChangeRequestTypeRemoveItem,
        ChangeRequestTypes.CustomItem => Strings.ChangeRequestTypeCustomItem,
        ChangeRequestTypes.AdjustMoney => Strings.ChangeRequestTypeAdjustMoney,
        ChangeRequestTypes.Other => Strings.ChangeRequestTypeOther,
        _ => system.ChangeRequests.TypeLabel(type) ?? type,
    };

    private static JsonElement ParsePayload(string json)
    {
        try
        {
            using var document = JsonDocument.Parse(json);
            return document.RootElement.ValueKind == JsonValueKind.Object ? document.RootElement.Clone() : EmptyObject;
        }
        catch (JsonException)
        {
            return EmptyObject;
        }
    }
}
