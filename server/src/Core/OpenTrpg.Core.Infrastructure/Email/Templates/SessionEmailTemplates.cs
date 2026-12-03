using System.Globalization;
using System.Net;
using System.Text;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Infrastructure.Resources;

namespace OpenTrpg.Core.Infrastructure.Email.Templates;

public static class SessionEmailTemplates
{
    private static string[] DayNames =>
    [
        Strings.EmailDaySunday, Strings.EmailDayMonday, Strings.EmailDayTuesday, Strings.EmailDayWednesday,
        Strings.EmailDayThursday, Strings.EmailDayFriday, Strings.EmailDaySaturday,
    ];

    private static string[] MonthNames =>
    [
        Strings.EmailMonthJanuary, Strings.EmailMonthFebruary, Strings.EmailMonthMarch, Strings.EmailMonthApril,
        Strings.EmailMonthMay, Strings.EmailMonthJune, Strings.EmailMonthJuly, Strings.EmailMonthAugust,
        Strings.EmailMonthSeptember, Strings.EmailMonthOctober, Strings.EmailMonthNovember, Strings.EmailMonthDecember,
    ];

    public static string FormatLocal(DateTimeOffset instant, string timeZoneId)
    {
        var local = CampaignSchedule.ToLocal(instant, timeZoneId);
        return string.Format(Strings.EmailLocalDateFormat, DayNames[(int)local.DayOfWeek], local.Day, MonthNames[local.Month - 1], local.Year, local);
    }

    public static string RsvpText(RsvpStatus? status) => status switch
    {
        RsvpStatus.Yes => Strings.EmailRsvpYes,
        RsvpStatus.No => Strings.EmailRsvpNo,
        RsvpStatus.Maybe => Strings.EmailRsvpMaybe,
        _ => Strings.EmailRsvpNone,
    };

    public static string FormatDuration(int minutes) => minutes switch
    {
        < 60 => string.Format(Strings.EmailDurationMinutes, minutes),
        _ when minutes % 60 == 0 => string.Format(Strings.EmailDurationHours, minutes / 60),
        _ => string.Format(Strings.EmailDurationHoursMinutes, minutes / 60, minutes % 60),
    };

    public static string ReminderSubject(SessionEmailContext session) =>
        OneLine(string.Format(Strings.EmailReminderSubject, session.Title, FormatLocal(session.StartsAt, session.TimeZoneId)));

    public static string NoticeSubject(SessionEmailContext session, string subject) =>
        OneLine($"[{session.CampaignName}] {subject}");

    public static EmailMessage Reminder(SessionEmailContext session, EmailRecipient recipient, RsvpStatus? rsvp, string link)
    {
        var details = Details(session, rsvp);
        var intro = string.Format(Strings.EmailReminderIntro, session.CampaignName);
        return Build(recipient, ReminderSubject(session), intro, details, session.Notes, Strings.EmailReminderButton, link);
    }

    public static EmailMessage Notice(SessionEmailContext session, EmailRecipient recipient, string subject, string message, string link)
    {
        var intro = string.Format(Strings.EmailNoticeIntro, session.Title, session.CampaignName);
        return Build(recipient, NoticeSubject(session, subject), intro, [], message, Strings.EmailNoticeButton, link);
    }

    private static List<(string Label, string Value)> Details(SessionEmailContext session, RsvpStatus? rsvp)
    {
        var details = new List<(string, string)>
        {
            (Strings.EmailDetailSession, $"{session.Number} · {session.Title}"),
            (Strings.EmailDetailWhen, $"{FormatLocal(session.StartsAt, session.TimeZoneId)} ({session.TimeZoneId})"),
        };
        if (session.DurationMinutes is { } minutes)
        {
            details.Add((Strings.EmailDetailDuration, FormatDuration(minutes)));
        }

        if (!string.IsNullOrWhiteSpace(session.Location))
        {
            details.Add((Strings.EmailDetailWhere, session.Location));
        }

        details.Add((Strings.EmailDetailRsvp, RsvpText(rsvp)));
        return details;
    }

    private static EmailMessage Build(
        EmailRecipient recipient,
        string subject,
        string intro,
        IReadOnlyList<(string Label, string Value)> details,
        string? body,
        string buttonText,
        string link)
    {
        var text = new StringBuilder();
        text.AppendLine(string.Format(Strings.EmailGreeting, recipient.DisplayName)).AppendLine().AppendLine(intro).AppendLine();
        foreach (var (label, value) in details)
        {
            text.AppendLine($"{label}: {value}");
        }

        if (details.Count > 0)
        {
            text.AppendLine();
        }

        if (!string.IsNullOrWhiteSpace(body))
        {
            text.AppendLine(body.Trim()).AppendLine();
        }

        text.AppendLine($"{buttonText}: {link}").AppendLine().Append(Strings.EmailSignature);

        var html = new StringBuilder();
        html.AppendLine("<!DOCTYPE html>")
            .AppendLine($"<html lang=\"{CultureInfo.CurrentUICulture.TwoLetterISOLanguageName}\">")
            .AppendLine("<body style=\"font-family: Arial, Helvetica, sans-serif; color: #222; line-height: 1.5;\">")
            .AppendLine($"  <p>{WebUtility.HtmlEncode(string.Format(Strings.EmailGreeting, recipient.DisplayName))}</p>")
            .AppendLine($"  <p>{WebUtility.HtmlEncode(intro)}</p>");
        if (details.Count > 0)
        {
            html.AppendLine("  <table style=\"border-collapse: collapse;\">");
            foreach (var (label, value) in details)
            {
                html.AppendLine($"    <tr><td style=\"padding: 2px 12px 2px 0; color: #555;\">{WebUtility.HtmlEncode(label)}</td><td><strong>{WebUtility.HtmlEncode(value)}</strong></td></tr>");
            }

            html.AppendLine("  </table>");
        }

        if (!string.IsNullOrWhiteSpace(body))
        {
            html.AppendLine($"  <p style=\"white-space: pre-wrap;\">{WebUtility.HtmlEncode(body.Trim())}</p>");
        }

        var href = WebUtility.HtmlEncode(link);
        html.AppendLine($"  <p><a href=\"{href}\" style=\"display: inline-block; padding: 10px 18px; background: #8b1e1e; color: #fff; text-decoration: none; border-radius: 4px;\">{WebUtility.HtmlEncode(buttonText)}</a></p>")
            .AppendLine($"  <p style=\"font-size: 13px; color: #555;\">{WebUtility.HtmlEncode(Strings.EmailLinkFallback)}<br><a href=\"{href}\">{href}</a></p>")
            .AppendLine($"  <p>{WebUtility.HtmlEncode(Strings.EmailSignature)}</p>")
            .AppendLine("</body>")
            .Append("</html>");

        return new EmailMessage(recipient.Email, subject, html.ToString(), text.ToString());
    }

    private static string OneLine(string value) => value.Replace('\r', ' ').Replace('\n', ' ');
}
