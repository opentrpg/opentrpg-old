using System.Globalization;
using System.Security.Claims;
using System.Text.Json;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Releases;
using FluentValidation;
using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Endpoints;

public sealed record PublishReleaseForm(IFormFile? File, string Version, int BuildNumber, string? Notes, bool? IsMandatory, Guid? FileId);

public static class AdminReleaseEndpoints
{
    public static IEndpointRouteBuilder MapAdminReleaseEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/admin")
            .WithTags("Admin")
            .RequireAuthorization(AuthPolicies.Admin)
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapGet("/releases", async (ListReleasesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(ct)))
            .WithName("ListReleases")
            .WithSummary("APK releases, from newest to oldest.");

        group.MapPost("/releases", PublishAsync)
            .DisableAntiforgery()
            .Accepts<PublishReleaseForm>("multipart/form-data", "application/json")
            .Produces<ReleaseDto>(StatusCodes.Status201Created)
            .WithName("PublishRelease")
            .WithSummary("Publishes a release. Multipart: file (APK), version, buildNumber, notes?, isMandatory?; or JSON with the fileId of an APK already uploaded with kind AppRelease. 409 if the version or build number already exist.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .ProducesProblem(StatusCodes.Status409Conflict)
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        group.MapDelete("/releases/{id:guid}", async (Guid id, DeleteReleaseHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteRelease")
            .WithSummary("Deletes the release and its APK.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/stats", async (GetAdminStatsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(AppEndpoints.ApiVersion, ct)))
            .WithName("GetAdminStats")
            .WithSummary("API version and counts of users, campaigns, characters, scheduled sessions and files, plus the latest release.");

        return app;
    }

    private static async Task<IResult> PublishAsync(
        HttpRequest request,
        ClaimsPrincipal user,
        IFileStorage storage,
        IValidator<PublishReleaseRequest> validator,
        PublishReleaseHandler handler,
        CancellationToken cancellationToken)
    {
        PublishReleaseRequest metadata;
        IFormFile? file = null;
        if (request.HasJsonContentType())
        {
            try
            {
                metadata = await request.ReadFromJsonAsync<PublishReleaseRequest>(cancellationToken)
                    ?? throw AppException.Validation("body", Strings.ReleaseBodyMissing);
            }
            catch (JsonException)
            {
                throw AppException.Validation("body", Strings.ReleaseBodyInvalidJson);
            }
        }
        else
        {
            var form = await FileEndpoints.ReadUploadFormAsync(request, storage, cancellationToken);
            file = form.Files.GetFile("file");
            metadata = new PublishReleaseRequest(
                NullIfEmpty(form["version"].ToString()),
                ParseInt(form, "buildNumber"),
                NullIfEmpty(form["notes"].ToString()),
                ParseBool(form, "isMandatory"),
                ParseGuid(form, "fileId"));
        }

        var validation = await validator.ValidateAsync(metadata, cancellationToken);
        if (!validation.IsValid)
        {
            return ValidationProblems.From(validation);
        }

        await using var content = file?.OpenReadStream();
        var release = await handler.HandleAsync(user.GetUserId(), metadata, content, file?.FileName, cancellationToken);
        return TypedResults.Created("/api/v1/admin/releases", release);
    }

    private static string? NullIfEmpty(string value) => value.Length == 0 ? null : value;

    private static int? ParseInt(IFormCollection form, string field)
    {
        var value = form[field].ToString().Trim();
        if (value.Length == 0)
        {
            return null;
        }

        return int.TryParse(value, NumberStyles.None, CultureInfo.InvariantCulture, out var number)
            ? number
            : throw AppException.Validation(field, Strings.ReleaseBuildNumberInvalid);
    }

    private static bool? ParseBool(IFormCollection form, string field)
    {
        var value = form[field].ToString().Trim();
        return value.ToLowerInvariant() switch
        {
            "" => null,
            "true" or "1" or "on" => true,
            "false" or "0" or "off" => false,
            _ => throw AppException.Validation(field, Strings.ReleaseBooleanInvalid),
        };
    }

    private static Guid? ParseGuid(IFormCollection form, string field)
    {
        var value = form[field].ToString().Trim();
        if (value.Length == 0)
        {
            return null;
        }

        return Guid.TryParse(value, out var id) ? id : throw AppException.Validation(field, Strings.IdentifierInvalid);
    }
}
