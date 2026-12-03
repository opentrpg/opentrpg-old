using System.Globalization;
using System.Net;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Infrastructure.Resources;

namespace OpenTrpg.Core.Infrastructure.Email.Templates;

public static class AccountEmailTemplates
{
    public static string SetupSubject => Strings.EmailSetupSubject;

    public static string ResetSubject => Strings.EmailResetSubject;

    public static EmailMessage Setup(string to, string displayName, string link) => Build(
        to,
        SetupSubject,
        displayName,
        intro: Strings.EmailSetupIntro,
        buttonText: Strings.EmailSetupButton,
        link,
        expiry: Strings.EmailSetupExpiry);

    public static EmailMessage Reset(string to, string displayName, string link) => Build(
        to,
        ResetSubject,
        displayName,
        intro: Strings.EmailResetIntro,
        buttonText: Strings.EmailResetButton,
        link,
        expiry: Strings.EmailResetExpiry);

    private static string Language => CultureInfo.CurrentUICulture.TwoLetterISOLanguageName;

    private static EmailMessage Build(string to, string subject, string displayName, string intro, string buttonText, string link, string expiry)
    {
        var text = $"""
            {string.Format(Strings.EmailGreeting, displayName)}

            {intro}

            {link}

            {expiry}

            {Strings.EmailSignature}
            """;

        var href = WebUtility.HtmlEncode(link);
        var html = $"""
            <!DOCTYPE html>
            <html lang="{Language}">
            <body style="font-family: Arial, Helvetica, sans-serif; color: #222; line-height: 1.5;">
              <p>{WebUtility.HtmlEncode(string.Format(Strings.EmailGreeting, displayName))}</p>
              <p>{WebUtility.HtmlEncode(intro)}</p>
              <p><a href="{href}" style="display: inline-block; padding: 10px 18px; background: #8b1e1e; color: #fff; text-decoration: none; border-radius: 4px;">{WebUtility.HtmlEncode(buttonText)}</a></p>
              <p style="font-size: 13px; color: #555;">{WebUtility.HtmlEncode(Strings.EmailLinkFallback)}<br><a href="{href}">{href}</a></p>
              <p style="font-size: 13px; color: #555;">{WebUtility.HtmlEncode(expiry)}</p>
              <p>{WebUtility.HtmlEncode(Strings.EmailSignature)}</p>
            </body>
            </html>
            """;

        return new EmailMessage(to, subject, html, text);
    }
}
