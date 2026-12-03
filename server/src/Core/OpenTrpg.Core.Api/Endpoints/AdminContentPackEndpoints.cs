using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Endpoints;

public sealed record ImportContentPackForm(IFormFile File);

public static class AdminContentPackEndpoints
{
    public static string ValidationTitle => Strings.ContentPackInvalidTitle;

    public static IEndpointRouteBuilder MapAdminContentPackEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/admin/content-packs")
            .WithTags("Admin")
            .RequireAuthorization(AuthPolicies.Admin)
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapGet("", async (ListContentPacksHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListContentPacks")
            .WithSummary("Content packs of the instance (each system's base pack first): id, system, name, version, format version, edition, release date, isBase, import date, counts and requires.");

        group.MapPost("", ImportAsync)
            .DisableAntiforgery()
            .Accepts<ImportContentPackForm>("multipart/form-data", "application/json")
            .Produces<ContentPackImportResultDto>(StatusCodes.Status201Created)
            .Produces<ContentPackReportDto>(StatusCodes.Status200OK)
            .WithName("ImportContentPack")
            .WithSummary("Imports or replaces a content pack (format 1): multipart with file, or the pack JSON as the body. It is not enabled in any campaign. 400 with errors: list of \"path: message\". dryRun=true validates and returns the report (added, changed, removed, renamed, affected campaigns and characters) without writing. A replacement that affects characters needs confirm=true; without it, 409 import-affects-characters with the report.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .ProducesProblem(StatusCodes.Status409Conflict)
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        group.MapDelete("/{id}", async (string id, DeleteContentPackHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteContentPack")
            .WithSummary("Deletes the pack content and its activation in campaigns. Characters keep their indexes and the sheet flags it as unavailable (catalogMissing). 409 base-pack for the base pack.")
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }

    private static async Task<IResult> ImportAsync(
        HttpRequest request,
        IFileStorage storage,
        ImportContentPackHandler handler,
        bool? dryRun,
        bool? confirm,
        CancellationToken cancellationToken)
    {
        try
        {
            await using var content = await ReadPackAsync(request, storage, cancellationToken);
            if (dryRun == true)
            {
                return TypedResults.Ok(await handler.PreviewAsync(content, cancellationToken));
            }

            var result = await handler.HandleAsync(content, confirm == true, cancellationToken);
            return TypedResults.Created("/api/v1/admin/content-packs", result);
        }
        catch (ContentPackConfirmationRequiredException exception)
        {
            return TypedResults.Problem(
                statusCode: StatusCodes.Status409Conflict,
                title: Strings.ProblemConflictTitle,
                detail: exception.Message,
                extensions: new Dictionary<string, object?>
                {
                    ["code"] = ContentPackConfirmationRequiredException.Code,
                    ["report"] = exception.Report,
                });
        }
        catch (ContentPackInvalidException exception)
        {
            return Invalid(exception.Message, exception.Errors);
        }
        catch (AppException exception) when (exception.Kind == AppErrorKind.Validation)
        {
            var errors = (exception.Errors ?? new Dictionary<string, string[]>())
                .SelectMany(e => e.Value.Select(message => $"{e.Key}: {message}"))
                .ToList();
            return Invalid(exception.Message, errors);
        }
    }

    private static IResult Invalid(string detail, IReadOnlyList<string> errors) =>
        TypedResults.Problem(
            statusCode: StatusCodes.Status400BadRequest,
            title: ValidationTitle,
            detail: detail,
            extensions: new Dictionary<string, object?> { ["errors"] = errors });

    private static async Task<MemoryStream> ReadPackAsync(HttpRequest request, IFileStorage storage, CancellationToken cancellationToken)
    {
        if (request.HasJsonContentType())
        {
            if (request.ContentLength > ContentPackLimits.MaxFileBytes)
            {
                throw TooLarge();
            }

            return await BufferAsync(request.Body, cancellationToken);
        }

        var form = await FileEndpoints.ReadUploadFormAsync(request, storage, cancellationToken);
        var file = form.Files.GetFile("file") ?? throw AppException.Validation("file", Strings.ContentPackFileMissing);
        if (file.Length > ContentPackLimits.MaxFileBytes)
        {
            throw TooLarge();
        }

        await using var stream = file.OpenReadStream();
        return await BufferAsync(stream, cancellationToken);
    }

    private static async Task<MemoryStream> BufferAsync(Stream source, CancellationToken cancellationToken)
    {
        var buffer = new MemoryStream();
        var chunk = new byte[81920];
        int read;
        while ((read = await source.ReadAsync(chunk, cancellationToken)) > 0)
        {
            if (buffer.Length + read > ContentPackLimits.MaxFileBytes)
            {
                await buffer.DisposeAsync();
                throw TooLarge();
            }

            buffer.Write(chunk, 0, read);
        }

        buffer.Position = 0;
        return buffer;
    }

    private static AppException TooLarge() =>
        AppException.PayloadTooLarge(string.Format(Strings.ContentPackTooLarge, ContentPackLimits.MaxFileBytes / (1024 * 1024)));
}
