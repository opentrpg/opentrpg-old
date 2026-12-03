using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Setup;

namespace OpenTrpg.Core.Api.Endpoints;

public static class SetupEndpoints
{
    public static IEndpointRouteBuilder MapSetupEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/setup")
            .WithTags("Setup")
            .AddEndpointFilter<ValidationFilter>();

        group.MapGet("/status", async (GetSetupStatusHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .AllowAnonymous()
            .WithName("GetSetupStatus")
            .WithSummary("Tells whether the instance needs to create its first administrator.");

        group.MapPost("/admin", async (CreateInitialAdminRequest request, CreateInitialAdminHandler handler, CancellationToken ct) =>
                TypedResults.Created((string?)null, await handler.HandleAsync(request, ct)))
            .AllowAnonymous()
            .WithName("CreateInitialAdmin")
            .WithSummary("Creates the first administrator (only if there are no users yet).")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }
}
