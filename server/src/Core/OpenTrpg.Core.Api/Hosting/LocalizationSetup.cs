using System.Globalization;
using Microsoft.AspNetCore.Localization;

namespace OpenTrpg.Core.Api.Hosting;

public static class LocalizationSetup
{
    public static readonly string[] SupportedUiCultures = ["en", "es"];

    public static IApplicationBuilder UseAppLocalization(this IApplicationBuilder app)
    {
        var options = new RequestLocalizationOptions
        {
            DefaultRequestCulture = new RequestCulture(CultureInfo.CurrentCulture, new CultureInfo(SupportedUiCultures[0])),
            SupportedCultures = [CultureInfo.CurrentCulture],
            SupportedUICultures = [.. SupportedUiCultures.Select(c => new CultureInfo(c))],
            FallBackToParentUICultures = true,
            RequestCultureProviders = [new AcceptLanguageHeaderRequestCultureProvider()],
        };
        return app.UseRequestLocalization(options);
    }
}
