using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Users;
using Microsoft.Net.Http.Headers;
using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Endpoints;

public sealed record UploadFileForm(IFormFile File, string Kind, Guid? CampaignId, Guid? CharacterId);

public static class FileEndpoints
{
    public const long MultipartOverheadBytes = 1024 * 1024;

    public static IEndpointRouteBuilder MapFileEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/files")
            .WithTags("Files")
            .RequireAuthorization()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("", UploadAsync)
            .DisableAntiforgery()
            .Accepts<UploadFileForm>("multipart/form-data")
            .Produces<StoredFileDto>(StatusCodes.Status201Created)
            .WithName("UploadFile")
            .WithSummary("Uploads a file (multipart: file, kind, campaignId?, characterId?). MapImage and LoreAttachment: DM; Portrait: character owner or DM; LibraryDocument and AppRelease: administrator.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        group.MapGet("/{id:guid}", DownloadAsync)
            .Produces(StatusCodes.Status200OK, contentType: "application/octet-stream")
            .Produces(StatusCodes.Status206PartialContent, contentType: "application/octet-stream")
            .WithName("DownloadFile")
            .WithSummary("File content with ETag and Range support. Campaign files, members only; global files, any user.");

        return app;
    }

    private static async Task<IResult> UploadAsync(
        HttpRequest request,
        ClaimsPrincipal user,
        IFileStorage storage,
        UploadFileHandler handler,
        CancellationToken cancellationToken)
    {
        var form = await ReadUploadFormAsync(request, storage, cancellationToken);
        var file = form.Files.GetFile("file") ?? throw AppException.Validation("file", Strings.FileMissing);
        var command = new UploadFileCommand(
            file.OpenReadStream(),
            file.FileName,
            form["kind"].ToString(),
            ParseGuid(form, "campaignId"),
            ParseGuid(form, "characterId"),
            user.IsInRole(nameof(UserRole.Admin)));

        await using (command.Content)
        {
            var stored = await handler.HandleAsync(user.GetUserId(), command, cancellationToken);
            return TypedResults.Created(FileUrls.For(stored.Id), stored);
        }
    }

    internal static async Task<IFormCollection> ReadUploadFormAsync(HttpRequest request, IFileStorage storage, CancellationToken cancellationToken)
    {
        var tooLarge = string.Format(Strings.FileTooLarge, storage.MaxUploadBytes / (1024 * 1024));
        if (request.ContentLength > storage.MaxUploadBytes + MultipartOverheadBytes)
        {
            throw AppException.PayloadTooLarge(tooLarge);
        }

        if (!request.HasFormContentType)
        {
            throw AppException.Validation("file", Strings.UploadNotMultipart);
        }

        try
        {
            return await request.ReadFormAsync(cancellationToken);
        }
        catch (InvalidDataException) when (request.ContentLength is null)
        {
            throw AppException.PayloadTooLarge(tooLarge);
        }
        catch (InvalidDataException)
        {
            throw AppException.Validation("file", Strings.FormInvalid);
        }
        catch (BadHttpRequestException exception) when (exception.StatusCode == StatusCodes.Status413PayloadTooLarge)
        {
            throw AppException.PayloadTooLarge(tooLarge);
        }
    }

    private static async Task<IResult> DownloadAsync(Guid id, ClaimsPrincipal user, HttpContext http, GetFileHandler handler, CancellationToken cancellationToken)
    {
        var file = await handler.HandleAsync(user.GetUserId(), id, cancellationToken);

        http.Response.Headers.CacheControl = "private, max-age=86400";
        http.Response.Headers.XContentTypeOptions = "nosniff";
        return Results.File(
            file.Content,
            file.ContentType,
            lastModified: file.LastModified,
            entityTag: new EntityTagHeaderValue(file.ETag),
            enableRangeProcessing: true);
    }

    private static Guid? ParseGuid(IFormCollection form, string field)
    {
        var value = form[field].ToString();
        if (string.IsNullOrWhiteSpace(value))
        {
            return null;
        }

        return Guid.TryParse(value, out var id) ? id : throw AppException.Validation(field, Strings.IdentifierInvalid);
    }
}
