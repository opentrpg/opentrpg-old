using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Api.Abstractions.Resources;

namespace OpenTrpg.Core.Api.Filters;

public static class GameSystemFilters
{
    public static TBuilder RequireCharacterSystem<TBuilder>(this TBuilder builder, string systemId, string routeParameter = "id")
        where TBuilder : IEndpointConventionBuilder =>
        builder.AddEndpointFilter(async (context, next) =>
        {
            var http = context.HttpContext;
            if (TryGetGuid(http, routeParameter, out var characterId))
            {
                var ownership = await http.RequestServices.GetRequiredService<ICharacterRepository>()
                    .GetOwnershipAsync(characterId, http.RequestAborted);
                if (ownership is not null)
                {
                    await EnsureSystemAsync(http, ownership.CampaignId, systemId, Strings.CharacterNotFound);
                }
            }

            return await next(context);
        });

    public static TBuilder RequireCampaignSystem<TBuilder>(this TBuilder builder, string systemId, string routeParameter = "campaignId")
        where TBuilder : IEndpointConventionBuilder =>
        builder.AddEndpointFilter(async (context, next) =>
        {
            var http = context.HttpContext;
            if (TryGetGuid(http, routeParameter, out var campaignId))
            {
                await EnsureSystemAsync(http, campaignId, systemId, Strings.CampaignNotFound);
            }

            return await next(context);
        });

    private static bool TryGetGuid(HttpContext http, string routeParameter, out Guid value)
    {
        value = Guid.Empty;
        return http.Request.RouteValues.TryGetValue(routeParameter, out var raw)
            && Guid.TryParse(raw?.ToString(), out value);
    }

    private static async Task EnsureSystemAsync(HttpContext http, Guid campaignId, string systemId, string notFoundMessage)
    {
        var campaignSystem = await http.RequestServices.GetRequiredService<ICampaignRepository>()
            .GetSystemIdAsync(campaignId, http.RequestAborted);
        if (campaignSystem is not null && !string.Equals(campaignSystem, systemId, StringComparison.Ordinal))
        {
            throw AppException.NotFound(notFoundMessage);
        }
    }
}
