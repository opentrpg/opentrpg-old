using System.Globalization;

namespace OpenTrpg.Core.Infrastructure.Email;

internal sealed class EmailCulture : IDisposable
{
    private const string Fallback = "en";

    private readonly CultureInfo _previous;

    private EmailCulture(CultureInfo culture)
    {
        _previous = CultureInfo.CurrentUICulture;
        CultureInfo.CurrentUICulture = culture;
    }

    public static IDisposable For(string? language) => new EmailCulture(Resolve(language));

    public static IDisposable ForSelf(string? language) => For(language ?? CultureInfo.CurrentUICulture.Name);

    public void Dispose() => CultureInfo.CurrentUICulture = _previous;

    private static CultureInfo Resolve(string? language)
    {
        if (string.IsNullOrWhiteSpace(language))
        {
            return CultureInfo.GetCultureInfo(Fallback);
        }

        try
        {
            return CultureInfo.GetCultureInfo(language);
        }
        catch (CultureNotFoundException)
        {
            return CultureInfo.GetCultureInfo(Fallback);
        }
    }
}
