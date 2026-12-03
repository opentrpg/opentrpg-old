using Microsoft.AspNetCore.Http.Features;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.Net.Http.Headers;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Endpoints;

internal static class RequestBodies
{
    private const long MultipartOverheadBytes = 64 * 1024;

    public static async Task<ReadOnlyMemory<byte>> ReadLimitedAsync(HttpRequest request, long maxBytes, string tooLargeMessage, CancellationToken cancellationToken)
    {
        using var buffer = new MemoryStream();
        await CopyLimitedAsync(request, buffer, maxBytes, tooLargeMessage, cancellationToken);
        return buffer.ToArray();
    }

    public static async Task CopyLimitedAsync(HttpRequest request, Stream destination, long maxBytes, string tooLargeMessage, CancellationToken cancellationToken)
    {
        if (request.ContentLength > maxBytes + MultipartOverheadBytes)
        {
            throw AppException.PayloadTooLarge(tooLargeMessage);
        }

        if (request.HttpContext.Features.Get<IHttpMaxRequestBodySizeFeature>() is { IsReadOnly: false } sizeFeature)
        {
            sizeFeature.MaxRequestBodySize = maxBytes + MultipartOverheadBytes;
        }

        try
        {
            if (MediaTypeHeaderValue.TryParse(request.ContentType, out var mediaType)
                && mediaType.MediaType.Equals("multipart/form-data", StringComparison.OrdinalIgnoreCase))
            {
                var boundary = HeaderUtilities.RemoveQuotes(mediaType.Boundary).Value;
                if (string.IsNullOrWhiteSpace(boundary))
                {
                    throw AppException.Validation("file", Strings.FormInvalid);
                }

                var reader = new MultipartReader(boundary, request.Body);
                while (await reader.ReadNextSectionAsync(cancellationToken) is { } section)
                {
                    if (ContentDispositionHeaderValue.TryParse(section.ContentDisposition, out var disposition) && disposition.IsFileDisposition())
                    {
                        await CopyAsync(section.Body, destination, maxBytes, tooLargeMessage, cancellationToken);
                        return;
                    }
                }

                throw AppException.Validation("file", Strings.ArchiveFileMissing);
            }

            await CopyAsync(request.Body, destination, maxBytes, tooLargeMessage, cancellationToken);
        }
        catch (InvalidDataException)
        {
            throw AppException.Validation("file", Strings.FormInvalid);
        }
        catch (BadHttpRequestException exception) when (exception.StatusCode == StatusCodes.Status413PayloadTooLarge)
        {
            throw AppException.PayloadTooLarge(tooLargeMessage);
        }
    }

    private static async Task CopyAsync(Stream source, Stream destination, long maxBytes, string tooLargeMessage, CancellationToken cancellationToken)
    {
        var buffer = new byte[81920];
        long total = 0;
        int read;
        while ((read = await source.ReadAsync(buffer, cancellationToken)) > 0)
        {
            total += read;
            if (total > maxBytes)
            {
                throw AppException.PayloadTooLarge(tooLargeMessage);
            }

            await destination.WriteAsync(buffer.AsMemory(0, read), cancellationToken);
        }
    }
}
