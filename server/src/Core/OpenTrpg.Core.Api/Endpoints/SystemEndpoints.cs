using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Api.Endpoints;

public static class SystemEndpoints
{
    public static IEndpointRouteBuilder MapSystemEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/systems")
            .WithTags("Systems")
            .RequireAuthorization()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapGet("/", (ListSystemsHandler handler) => TypedResults.Ok(handler.Handle()))
            .WithName("ListGameSystems")
            .WithSummary("Game systems registered in the instance (id, name, version, which one is the default, and the item categories and catalog filters each declares, labelled in the request language).");

        return app;
    }
}
