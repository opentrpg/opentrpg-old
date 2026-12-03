namespace OpenTrpg.Core.Api.Hosting;

public sealed class ReminderOptions
{
    public const string SectionName = "Reminders";

    public bool Enabled { get; set; } = true;

    public int PollSeconds { get; set; } = 60;
}
