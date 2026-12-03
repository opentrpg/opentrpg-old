using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Characters;
using Microsoft.AspNetCore.Http.HttpResults;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Api.Endpoints;
using OpenTrpg.Systems.Dnd5e.Application;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static partial class Dnd5eCharacterEndpoints
{
    public static IEndpointRouteBuilder MapDnd5eCharacterEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/characters/{id:guid}")
            .WithTags(Dnd5eModule.Tag("Characters"))
            .RequireAuthorization()
            .RequireCharacterSystem(Dnd5eSystem.SystemId)
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        MapSheetRoutes(group);
        MapCompanionRoutes(group);
        MapEntityRoutes(group);
        MapSpellAndResourceRoutes(group);
        MapCounterRoutes(group);
        MapChoiceAndActionRoutes(group);

        return app;
    }
}
