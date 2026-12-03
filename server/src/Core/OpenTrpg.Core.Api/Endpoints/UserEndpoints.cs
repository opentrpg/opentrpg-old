using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Users;

namespace OpenTrpg.Core.Api.Endpoints;

public static class UserEndpoints
{
    public static IEndpointRouteBuilder MapUserEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/users")
            .WithTags("Users")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapGet("/search", async ([AsParameters] SearchUsersQuery query, SearchUsersHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(query, ct)))
            .WithName("SearchUsers")
            .WithSummary("Searches active users by email or name (minimum 2 characters).")
            .ProducesValidationProblem();

        return app;
    }
}
