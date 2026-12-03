using OpenTrpg.Core.Application.Abstractions;
using Microsoft.AspNetCore.Localization;

namespace OpenTrpg.Core.Api.Hosting;

internal sealed class HttpRequestLanguage(IHttpContextAccessor accessor) : IRequestLanguage
{
    public string? Current =>
        accessor.HttpContext?.Features.Get<IRequestCultureFeature>() is { Provider: not null } feature
            ? feature.RequestCulture.UICulture.TwoLetterISOLanguageName
            : null;
}
