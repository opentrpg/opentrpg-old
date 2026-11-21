using Microsoft.AspNetCore.Http.Features;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.Net.Http.Headers;
using OpenTrpg.Core.Application.Common;

namespace OpenTrpg.Core.Api.Endpoints;

/// <summary>
/// Reads request bodies with an explicit limit, streaming: a multipart body gives its first file part, any other body
/// is taken whole. Answers 413 as soon as the limit is passed (nothing larger is ever buffered) and 400 when the
/// multipart body is malformed or has no file.
/// </summary>
internal static class RequestBodies
{
    /// <summary>Room for the multipart boundaries and headers around the file.</summary>
    private const long MultipartOverheadBytes = 64 * 1024;

    /// <summary>The whole body (or its file part) in memory, at most <paramref name="maxBytes"/>.</summary>
    public static async Task<ReadOnlyMemory<byte>> ReadLimitedAsync(HttpRequest request, long maxBytes, string tooLargeMessage, CancellationToken cancellationToken)
    {
        using var buffer = new MemoryStream();
        await CopyLimitedAsync(request, buffer, maxBytes, tooLargeMessage, cancellationToken);
        return buffer.ToArray();
    }

    /// <summary>Copies the body (or its file part) to <paramref name="destination"/>, at most <paramref name="maxBytes"/>.</summary>
    public static async Task CopyLimitedAsync(HttpRequest request, Stream destination, long maxBytes, string tooLargeMessage, CancellationToken cancellationToken)
    {
        if (request.ContentLength > maxBytes + MultipartOverheadBytes)
        {
            throw AppException.PayloadTooLarge(tooLargeMessage);
        }

        // The host-wide limit follows the file uploads; this endpoint has its own.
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
                    throw AppException.Validation("file", "El formulario no es válido.");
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

                throw AppException.Validation("file", "Falta el archivo.");
            }

            await CopyAsync(request.Body, destination, maxBytes, tooLargeMessage, cancellationToken);
        }
        catch (InvalidDataException)
        {
            throw AppException.Validation("file", "El formulario no es válido.");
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
