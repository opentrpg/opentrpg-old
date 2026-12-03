using System.Net;
using OpenTrpg.Core.Application.Sessions;
using OpenTrpg.Core.Domain.Sessions;
using static OpenTrpg.Core.Api.Tests.Sessions.SessionTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Sessions;

public sealed partial class ReminderTests
{
    [Fact]
    public async Task The_processor_emails_every_member_and_marks_the_reminder_as_sent()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = new DateTimeOffset(DateTime.UtcNow.Date.AddDays(3).AddHours(18), TimeSpan.Zero);
        var session = await scenario.Dm.CreateSessionAsync(
            scenario.CampaignId, "La mina perdida", startsAt, durationMinutes: 210, location: "Taberna del Dragón", notes: "Traed dados\nY algo de picar");
        await scenario.Player.RespondAsync(session.Id, "Yes");
        var users = new[] { scenario.Owner, scenario.Dm, scenario.Player };

        await factory.ProcessRemindersAsync(startsAt.AddHours(-25));
        Assert.All(users, u => Assert.Empty(factory.Emails.SentTo(u.Email)));

        await factory.ProcessRemindersAsync(startsAt.AddHours(-24).AddMinutes(1));

        var reminders = await factory.RemindersOfAsync(session.Id);
        Assert.NotNull(reminders[0].SentAt);
        Assert.Equal(startsAt.AddHours(-24).AddMinutes(1), reminders[0].SentAt);
        Assert.Null(reminders[1].SentAt);
        Assert.All(users, u => Assert.Single(factory.Emails.SentTo(u.Email)));

        var toPlayer = factory.Emails.LastSentTo(scenario.Player.Email);
        var expectedDate = SessionLocal(startsAt);
        Assert.Equal($"Reminder: La mina perdida — {expectedDate}", toPlayer.Subject);
        Assert.Contains("Taberna del Dragón", toPlayer.TextBody);
        Assert.Contains("Traed dados", toPlayer.TextBody);
        Assert.Contains("3 h 30 min", toPlayer.TextBody);
        Assert.Contains("Europe/Madrid", toPlayer.TextBody);
        Assert.Contains("You will attend", toPlayer.TextBody);
        Assert.Contains("Taberna del Dragón", WebUtility.HtmlDecode(toPlayer.HtmlBody));
        Assert.Contains("Not answered yet", factory.Emails.LastSentTo(scenario.Dm.Email).TextBody);

        var (sessionId, token, url) = FakeEmailSender.ExtractSessionLink(toPlayer);
        Assert.Equal(session.Id, sessionId);
        Assert.StartsWith($"{ApiFactory.DefaultPublicUrl}/sessions/{session.Id}?token=", url);
        Assert.NotEmpty(token);

        await factory.ProcessRemindersAsync(startsAt.AddHours(-23));
        Assert.All(users, u => Assert.Single(factory.Emails.SentTo(u.Email)));

        await factory.ProcessRemindersAsync(startsAt.AddHours(-2));
        Assert.All(users, u => Assert.Equal(2, factory.Emails.SentTo(u.Email).Count));
        Assert.All(await factory.RemindersOfAsync(session.Id), r => Assert.NotNull(r.SentAt));
    }

    [Fact]
    public async Task Users_with_notifications_disabled_do_not_receive_reminders()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = FromNow(TimeSpan.FromDays(3));
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: startsAt);
        await scenario.Player.SetNotificationsAsync(false);

        await factory.ProcessRemindersAsync(startsAt.AddHours(-24).AddMinutes(1));

        Assert.Empty(factory.Emails.SentTo(scenario.Player.Email));
        Assert.Single(factory.Emails.SentTo(scenario.Dm.Email));
        Assert.Single(factory.Emails.SentTo(scenario.Owner.Email));
        Assert.NotNull((await factory.RemindersOfAsync(session.Id))[0].SentAt);

        await factory.SetUserActiveAsync(scenario.Dm.Id, false);
        await factory.ProcessRemindersAsync(startsAt.AddHours(-2));
        Assert.Single(factory.Emails.SentTo(scenario.Dm.Email));
        Assert.Equal(2, factory.Emails.SentTo(scenario.Owner.Email).Count);
    }

    [Fact]
    public async Task A_failing_sender_increments_attempts_retries_after_five_minutes_and_gives_up_at_the_third_failure()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = FromNow(TimeSpan.FromDays(3));
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: startsAt);
        var due = startsAt.AddHours(-24).AddMinutes(1);
        var users = new[] { scenario.Owner.Email, scenario.Dm.Email, scenario.Player.Email };
        factory.Emails.FailWhen = m => users.Contains(m.To) ? new InvalidOperationException("SMTP caído") : null;
        try
        {
            await factory.ProcessRemindersAsync(due);
            var first = (await factory.RemindersOfAsync(session.Id))[0];
            Assert.Equal((1, null, null), (first.Attempts, first.SentAt, first.FailedAt));
            Assert.Equal("SMTP caído", first.LastError);

            await factory.ProcessRemindersAsync(due.AddMinutes(4));
            Assert.Equal(1, (await factory.RemindersOfAsync(session.Id))[0].Attempts);

            await factory.ProcessRemindersAsync(due.AddMinutes(5));
            Assert.Equal(2, (await factory.RemindersOfAsync(session.Id))[0].Attempts);

            await factory.ProcessRemindersAsync(due.AddMinutes(10));
            var abandoned = (await factory.RemindersOfAsync(session.Id))[0];
            Assert.Equal(3, abandoned.Attempts);
            Assert.Equal(due.AddMinutes(10), abandoned.FailedAt);
            Assert.Null(abandoned.SentAt);

            await factory.ProcessRemindersAsync(due.AddMinutes(30));
            Assert.Equal(3, (await factory.RemindersOfAsync(session.Id))[0].Attempts);
            Assert.NotNull((await scenario.Dm.GetSessionAsync(session.Id)).Reminders![0].FailedAt);
            Assert.All(users, email => Assert.Empty(factory.Emails.SentTo(email)));
        }
        finally
        {
            factory.Emails.FailWhen = null;
        }
    }

    [Fact]
    public async Task A_reminder_that_failed_once_is_sent_when_the_retry_succeeds()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = FromNow(TimeSpan.FromDays(3));
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: startsAt);
        var due = startsAt.AddHours(-24).AddMinutes(1);
        var users = new[] { scenario.Owner.Email, scenario.Dm.Email, scenario.Player.Email };

        factory.Emails.FailWhen = m => users.Contains(m.To) ? new InvalidOperationException("SMTP caído") : null;
        try
        {
            await factory.ProcessRemindersAsync(due);
        }
        finally
        {
            factory.Emails.FailWhen = null;
        }

        await factory.ProcessRemindersAsync(due.AddMinutes(5));

        var reminder = (await factory.RemindersOfAsync(session.Id))[0];
        Assert.Equal((1, due.AddMinutes(5)), (reminder.Attempts, reminder.SentAt));
        Assert.All(users, email => Assert.Single(factory.Emails.SentTo(email)));
    }

    [Fact]
    public async Task One_unreachable_recipient_does_not_block_or_duplicate_the_others()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = FromNow(TimeSpan.FromDays(3));
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: startsAt);
        factory.Emails.FailWhen = m => m.To == scenario.Dm.Email ? new InvalidOperationException("Buzón inexistente") : null;
        try
        {
            await factory.ProcessRemindersAsync(startsAt.AddHours(-24).AddMinutes(1));
            await factory.ProcessRemindersAsync(startsAt.AddHours(-24).AddMinutes(10));
        }
        finally
        {
            factory.Emails.FailWhen = null;
        }

        var reminder = (await factory.RemindersOfAsync(session.Id))[0];
        Assert.NotNull(reminder.SentAt);
        Assert.Contains("Buzón inexistente", reminder.LastError);
        Assert.Single(factory.Emails.SentTo(scenario.Owner.Email));
        Assert.Single(factory.Emails.SentTo(scenario.Player.Email));
        Assert.Empty(factory.Emails.SentTo(scenario.Dm.Email));
    }
}
