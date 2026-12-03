using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Characters;

public sealed record RestRequestDto(
    Guid Id,
    Guid CampaignId,
    Guid CharacterId,
    string CharacterName,
    Guid RequestedByUserId,
    string RequestedByDisplayName,
    string Kind,
    string Status,
    DateTimeOffset RequestedAt,
    Guid? ResolvedByUserId,
    string? ResolvedByDisplayName,
    DateTimeOffset? ResolvedAt,
    string? Comment)
{
    [JsonExtensionData]
    public Dictionary<string, JsonElement>? Payload { get; init; }

    public static RestRequestDto From(RestRequestView view)
    {
        var request = view.Request;
        return new RestRequestDto(
            request.Id,
            request.CampaignId,
            request.CharacterId,
            view.CharacterName,
            request.RequestedByUserId,
            view.RequestedByDisplayName,
            request.Kind,
            request.Status.ToString(),
            request.RequestedAt,
            request.ResolvedByUserId,
            view.ResolvedByDisplayName,
            request.ResolvedAt,
            request.Comment)
        {
            Payload = JsonFields.From(RestPayloads.Parse(request.PayloadJson)),
        };
    }
}

public sealed record CreateRestRequestRequest(string Kind)
{
    [JsonExtensionData]
    public Dictionary<string, JsonElement>? Payload { get; init; }
}

internal static class RestPayloads
{
    public static JsonObject? Parse(string json)
    {
        try
        {
            return JsonNode.Parse(json) as JsonObject;
        }
        catch (JsonException)
        {
            return null;
        }
    }
}

public sealed record ResolveRestRequestRequest(string? Comment);

public sealed class ResolveRestRequestRequestValidator : AbstractValidator<ResolveRestRequestRequest>
{
    public ResolveRestRequestRequestValidator()
    {
        RuleFor(x => x.Comment).MaximumLength(RestRequest.CommentMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterRestCommentTooLong, RestRequest.CommentMaxLength));
    }
}

public static class RestRequestErrors
{
    public static string AskTheDm => Strings.CharacterRestAskTheDm;

    public static AppException NotFound() => AppException.NotFound(Strings.CharacterRestRequestNotFound);

    public static AppException NoPending() => AppException.NotFound(Strings.CharacterRestNoPending);
}

public sealed class RestRequestLoader(IRestRequestRepository requests, ICampaignAccess access)
{
    public async Task<(RestRequest Request, CampaignRole Role)> LoadAsync(Guid requestId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var request = await requests.GetByIdAsync(requestId, cancellationToken) ?? throw RestRequestErrors.NotFound();
        var role = await access.GetRoleAsync(request.CampaignId, actorUserId, cancellationToken) ?? throw RestRequestErrors.NotFound();
        return (request, role);
    }

    public async Task<RestRequestDto> ToDtoAsync(Guid requestId, CancellationToken cancellationToken) =>
        RestRequestDto.From((await requests.ListViewsAsync(new RestRequestQuery(Id: requestId), cancellationToken)).Single());

    public async Task<IReadOnlyList<RestRequest>> CancelPendingAsync(IReadOnlyCollection<Guid> characterIds, Guid actorUserId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var pending = await requests.ListPendingAsync(characterIds, cancellationToken);
        foreach (var request in pending)
        {
            request.Cancel(actorUserId, now);
        }

        return pending;
    }

    public static async Task NotifyAsync(ICampaignNotifier notifier, IEnumerable<RestRequest> updated, DateTimeOffset now, CancellationToken cancellationToken)
    {
        foreach (var request in updated)
        {
            await notifier.RestRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, now, cancellationToken);
        }
    }
}
