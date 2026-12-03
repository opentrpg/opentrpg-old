using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Sessions;

public static class CampaignSchedule
{
    public const int TimeZoneIdMaxLength = 64;
    public const int MaxOffsets = 10;
    public const int MinOffsetMinutes = 1;

    public const int MaxOffsetMinutes = 43_200;

    public const string FallbackTimeZoneId = "Europe/Madrid";

    public static readonly IReadOnlyList<int> DefaultOffsetsMinutes = [1440, 120];

    public static bool TryFindTimeZone(string? id, out TimeZoneInfo timeZone)
    {
        timeZone = TimeZoneInfo.Utc;
        if (string.IsNullOrWhiteSpace(id) || id.Length > TimeZoneIdMaxLength || id != id.Trim())
        {
            return false;
        }

        try
        {
            timeZone = TimeZoneInfo.FindSystemTimeZoneById(id);
            return true;
        }
        catch (Exception ex) when (ex is TimeZoneNotFoundException or InvalidTimeZoneException or ArgumentException)
        {
            return false;
        }
    }

    public static bool IsValidTimeZone(string? id) => TryFindTimeZone(id, out _);

    public static string RequireTimeZone(string? id) =>
        IsValidTimeZone(id) ? id! : throw DomainException.RuleViolation(Strings.ScheduleTimeZoneInvalid);

    public static DateTimeOffset ToLocal(DateTimeOffset instant, string timeZoneId) =>
        TimeZoneInfo.ConvertTime(instant, TryFindTimeZone(timeZoneId, out var zone) ? zone : TimeZoneInfo.Utc);

    public static string ToLocalIso(DateTimeOffset instant, string timeZoneId) =>
        ToLocal(instant, timeZoneId).ToString("yyyy-MM-dd'T'HH:mm:sszzz", CultureInfo.InvariantCulture);

    public static bool AreValidOffsets(IReadOnlyCollection<int>? offsets) =>
        offsets is not null
        && offsets.Count <= MaxOffsets
        && offsets.All(o => o is >= MinOffsetMinutes and <= MaxOffsetMinutes)
        && offsets.Distinct().Count() == offsets.Count;

    public static IReadOnlyList<int> RequireOffsets(IReadOnlyCollection<int>? offsets) =>
        AreValidOffsets(offsets)
            ? offsets!.OrderByDescending(o => o).ToList()
            : throw DomainException.RuleViolation(
                string.Format(Strings.ScheduleReminderOffsets, MaxOffsets, MinOffsetMinutes, MaxOffsetMinutes));

    public static string SerializeOffsets(IReadOnlyList<int> offsets) => JsonSerializer.Serialize(offsets);

    public static IReadOnlyList<int> ParseOffsets(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return DefaultOffsetsMinutes;
        }

        try
        {
            return JsonSerializer.Deserialize<int[]>(json) ?? [];
        }
        catch (JsonException)
        {
            return DefaultOffsetsMinutes;
        }
    }
}
