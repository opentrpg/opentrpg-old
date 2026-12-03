using System.Net.Http.Json;

namespace OpenTrpg.Core.Api.Tests.Localization;

public static class LanguageRequestExtensions
{
    public static Task<HttpResponseMessage> SendWithLanguageAsync(this HttpClient client, HttpMethod method, string url, string language, object? body)
    {
        var request = new HttpRequestMessage(method, url)
        {
            Content = body switch
            {
                null => null,
                HttpContent content => content,
                _ => JsonContent.Create(body),
            },
        };
        request.Headers.TryAddWithoutValidation("Accept-Language", language);
        return client.SendAsync(request);
    }
}
