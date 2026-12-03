using System.Globalization;

namespace OpenTrpg.Core.Infrastructure.Email;

internal sealed class EmailCulture : IDisposable
{
    private readonly CultureInfo _previous;

    private EmailCulture(string language)
    {
        _previous = CultureInfo.CurrentUICulture;
        CultureInfo.CurrentUICulture = CultureInfo.GetCultureInfo(language);
    }

    public static IDisposable? For(string? language) =>
        string.IsNullOrWhiteSpace(language) ? null : new EmailCulture(language);

    public void Dispose() => CultureInfo.CurrentUICulture = _previous;
}
