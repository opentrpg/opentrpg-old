using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Sessions;

public sealed partial class GameSession : EntityBase
{
    public SessionRsvp Respond(Guid userId, RsvpStatus status, string? comment, DateTimeOffset now)
    {
        if (Status == SessionStatus.Cancelled)
        {
            throw DomainException.Conflict(Strings.SessionCancelled);
        }

        var rsvp = FindRsvp(userId);
        if (rsvp is null)
        {
            rsvp = SessionRsvp.Create(Id, userId, status, comment, now);
            _rsvps.Add(rsvp);
        }
        else
        {
            rsvp.Update(status, comment, now);
        }

        return rsvp;
    }

    public (IReadOnlyList<Reminder> Removed, IReadOnlyList<Reminder> Added) SyncReminders(IEnumerable<int> offsetsMinutes, DateTimeOffset now)
    {
        var removed = _reminders.Where(r => r.SentAt is null).ToList();
        foreach (var reminder in removed)
        {
            _reminders.Remove(reminder);
        }

        var added = new List<Reminder>();
        if (Status == SessionStatus.Scheduled)
        {
            foreach (var offset in offsetsMinutes.Distinct().OrderByDescending(o => o))
            {
                var sendAt = StartsAt - TimeSpan.FromMinutes(offset);
                if (sendAt > now)
                {
                    added.Add(Reminder.Create(Id, offset, sendAt));
                }
            }

            _reminders.AddRange(added);
        }

        return (removed, added);
    }
}
