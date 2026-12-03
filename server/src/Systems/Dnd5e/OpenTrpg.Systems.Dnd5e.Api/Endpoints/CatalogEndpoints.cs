using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.ContentPacks;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Net.Http.Headers;
using OpenTrpg.Systems.Dnd5e.Api.Endpoints;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static class CatalogEndpoints
{
    public static IEndpointRouteBuilder MapCatalogEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/catalog")
            .WithTags(Dnd5eModule.Tag("Catalog"))
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .AddEndpointFilter<CatalogScopeFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapGet("/attribution", (GetAttributionHandler handler) => TypedResults.Ok(handler.Handle()))
            .WithName("GetCatalogAttribution")
            .WithSummary("CC-BY 4.0 attribution text of the SRD 5.1, mandatory in the app.");

        group.MapGet("/classes", async (ListClassesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogClasses")
            .WithSummary("Catalog classes ordered by name.");

        group.MapGet("/classes/{index}", async (string index, GetClassHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogClass")
            .WithSummary("Detail of a class: levels with spell slots and features, and subclasses with their features.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/races", async (ListRacesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogRaces")
            .WithSummary("Catalog races (SRD and content packs) ordered by name.");

        group.MapGet("/races/{index}", async (string index, GetRaceHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogRace")
            .WithSummary("Detail of a race with its features and subraces.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/spells", async ([AsParameters] SearchSpellsQuery query, SearchSpellsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(query, ct)))
            .WithName("SearchCatalogSpells")
            .WithSummary("Paged spells with search by name and filters (level, class, school, ritual, concentration).")
            .ProducesValidationProblem();

        group.MapGet("/spells/{index}", async (string index, GetSpellHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogSpell")
            .WithSummary("Detail of a spell.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/creatures", async ([AsParameters] SearchCreaturesQuery query, SearchCreaturesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(query, ct)))
            .WithName("SearchCatalogCreatures")
            .WithSummary("Catalog creatures (SRD monsters and pack creatures) ordered by CR and name, with filters maxCr (0.25 = 1/4), fly and swim (true: only with that speed; false: only without it), type (\"beast\"), q (name) and companionOnly (true: only the companion-only creatures, hidden otherwise). A pack creature whose sameAs exists in the base catalog is hidden.")
            .ProducesValidationProblem();

        group.MapGet("/creatures/{index}", async (string index, GetCreatureHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogCreature")
            .WithSummary("Full statistics of a creature: abilities, AC, HP, speeds, senses, traits, actions, reactions and legendary actions. A pack index whose sameAs exists in the base catalog returns the base creature.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/rules", async (string? q, string? category, ListRulesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(q, category, ct)))
            .WithName("ListCatalogRules")
            .WithSummary("Rules documents of the content packs (variants, firearms...) ordered by title, with search q and filter category; empty with only the SRD.");

        group.MapGet("/rules/{index}", async (string index, GetRuleHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogRule")
            .WithSummary("Full text of a rules document.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/reference/{kind}", async (string kind, ListReferenceEntriesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(kind, ct)))
            .WithName("ListCatalogReferenceEntries")
            .WithSummary("Catalog vocabulary (languages, weaponProperties, equipmentCategories, damageTypes, magicSchools or tools): those of the SRD and those of the packs.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/items", async ([AsParameters] SearchItemsQuery query, SearchItemsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(query, ct)))
            .WithName("SearchCatalogItems")
            .WithSummary("Catalog items (SRD and content packs) paged with search by name and filters by category and rarity.")
            .ProducesValidationProblem();

        group.MapGet("/items/{id:guid}", async (Guid id, ClaimsPrincipal user, GetItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetCatalogItem")
            .WithSummary("Detail of an SRD item, or of a homebrew item if you are a member of its campaign (404 otherwise).")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/trinkets", async (ListTrinketsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogTrinkets")
            .WithSummary("Trinket table (d100) of the content packs, ordered by roll; empty with only the SRD.");

        group.MapGet("/roll-tables", async (string? subclass, [FromQuery(Name = "class")] string? classIndex, ListRollTablesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(new ListRollTablesQuery(subclass, classIndex), ct)))
            .WithName("ListCatalogRollTables")
            .WithSummary("Roll tables of the content packs, with filters subclass= and class=; empty with only the SRD.");

        group.MapGet("/conditions", async (ListConditionsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogConditions")
            .WithSummary("Catalog conditions (SRD and packs) ordered by name.");

        group.MapGet("/sounds", async (ListSoundsHandler handler, CancellationToken ct) => TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogSounds")
            .WithSummary("Sounds of the content packs (Ogg Opus) ordered by name, with duration, sha256 and the url of their bytes; none in the SRD.");

        group.MapGet("/sounds/{index}", async (string index, GetSoundFileHandler handler, CancellationToken ct) =>
            {
                var file = await handler.HandleAsync(index, ct);
                return TypedResults.File(file.Data, file.ContentType, entityTag: new EntityTagHeaderValue($"\"{file.Sha256}\""));
            })
            .WithName("GetCatalogSound")
            .WithSummary("Bytes of a pack sound as audio/ogg, with a strong ETag (its sha256); If-None-Match answers 304.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/event-sounds", async (ListEventSoundsHandler handler, CancellationToken ct) => TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogEventSounds")
            .WithSummary("Event sounds the packs declare (event key, sound index, pack); with campaignId only the enabled packs.");

        group.MapGet("/ability-score-methods", async (OpenTrpg.Systems.Dnd5e.Application.Campaigns.ListAbilityScoreMethodsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogAbilityScoreMethods")
            .WithSummary("Ability score methods declared by the packs (roll, array, pointBuy); none in the SRD, where the scores are typed in.");

        group.MapGet("/hit-point-modes", async (OpenTrpg.Systems.Dnd5e.Application.Campaigns.ListHitPointModesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogHitPointModes")
            .WithSummary("Level-up hit point modes declared by the packs (roll, fixed).");

        group.MapGet("/npc-names", async (ListNpcNamesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogNpcNames")
            .WithSummary("NPC name tables of the enabled packs (syllables per race; a table without races is the generic one). Empty: no generator.");

        group.MapGet("/skills", async (ListSkillsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogSkills")
            .WithSummary("SRD skills ordered by name.");

        group.MapGet("/backgrounds", async (ListBackgroundsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogBackgrounds")
            .WithSummary("Catalog backgrounds (SRD and content packs) ordered by name.");

        group.MapGet("/equipment-categories/{index}", async (string index, GetEquipmentCategoryHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogEquipmentCategory")
            .WithSummary("Catalog items of an equipment category (\"martial-weapons\", \"holy-symbols\"...) to choose the starting equipment.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/sources", async (ListCatalogSourcesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListCatalogSources")
            .WithSummary("Catalog sources: the SRD and the imported content packs (id, name, version, isBase), to label their content; with campaignId, enabled says whether the campaign has them active.");

        group.MapGet("/features/{index}", async (string index, GetFeatureHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogFeature")
            .WithSummary("Detail of a class or subclass feature.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/options/{index}", async (string index, GetOptionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(index, ct)))
            .WithName("GetCatalogOption")
            .WithSummary("Detail of a feat or of an option of an option set (fighting style, invocation...), the target of the feat and option links in texts.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        return app;
    }
}
