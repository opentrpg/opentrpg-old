using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static partial class Dnd5eCharacterEndpoints
{
    private static void MapCounterRoutes(RouteGroupBuilder group)
    {
        group.MapPut("/counters/{key}", async (Guid id, string key, CounterValueRequest request, ClaimsPrincipal user, CounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.SetAsync(user.GetUserId(), id, key, request, ct)))
            .WithName("SetCharacterCounter")
            .WithSummary("Sets a counter of the character by hand ({ value }: 0 to its maximum). Owner or DM, without approval.")
            .ProducesValidationProblem();

        group.MapPost("/counters/events", async (Guid id, CounterEventRequest request, ClaimsPrincipal user, CounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.EventAsync(user.GetUserId(), id, request, ct)))
            .WithName("AddCharacterCounterEvent")
            .WithSummary("Adds an amount to every counter of the character that listens to the event ({ on: DamageDealt|DamagePrevented, amount: 1-999 }). Damage taken is counted by the server. 400 if no counter listens. Owner or DM, without approval.")
            .ProducesValidationProblem();

        group.MapPost("/counter-actions/{key}", async (Guid id, string key, CounterActionRequest? request, ClaimsPrincipal user, CounterActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RunAsync(user.GetUserId(), id, key, request, ct)))
            .WithName("RunCharacterCounterAction")
            .WithSummary("Runs a counter action of the character ({ value? }: the rolled total, required when the add formula has dice, within its range). Spends one use when the action has uses (400 when none is left), adds to the counter up to its maximum and returns { key, counter, value, total, dice, character }. Owner or DM, without approval.")
            .ProducesValidationProblem();
    }
}
