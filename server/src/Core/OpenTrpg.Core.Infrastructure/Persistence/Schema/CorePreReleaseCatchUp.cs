namespace OpenTrpg.Core.Infrastructure.Persistence.Schema;

public static class CorePreReleaseCatchUp
{
    public static IReadOnlyList<string> Steps { get; } =
    [
        "ALTER TABLE \"Users\" ADD COLUMN IF NOT EXISTS \"PreferredLanguage\" character varying(8)",
        "ALTER TABLE \"Campaigns\" ALTER COLUMN \"PlayersCanTakeFromStash\" DROP DEFAULT",
        "ALTER TABLE \"Campaigns\" ALTER COLUMN \"ReminderOffsetsMinutesJson\" DROP DEFAULT",
        "ALTER TABLE \"Campaigns\" ALTER COLUMN \"StashCopperPieces\" DROP DEFAULT",
        "ALTER TABLE \"Campaigns\" ALTER COLUMN \"TimeZoneId\" DROP DEFAULT",
        "ALTER TABLE \"Characters\" ALTER COLUMN \"Bonds\" DROP DEFAULT",
        "ALTER TABLE \"Characters\" ALTER COLUMN \"Flaws\" DROP DEFAULT",
        "ALTER TABLE \"Characters\" ALTER COLUMN \"Ideals\" DROP DEFAULT",
        "ALTER TABLE \"Characters\" ALTER COLUMN \"PersonalityTraits\" DROP DEFAULT",
        "ALTER TABLE \"Characters\" ALTER COLUMN \"Version\" DROP DEFAULT",
        "ALTER TABLE \"ItemTemplates\" ALTER COLUMN \"Effects\" DROP DEFAULT",
        "ALTER TABLE \"ItemTemplates\" ALTER COLUMN \"Modifiers\" DROP DEFAULT",
        "ALTER TABLE \"ItemTemplates\" ALTER COLUMN \"PropertyTags\" DROP DEFAULT",
        "ALTER TABLE \"ItemTemplates\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"Users\" ALTER COLUMN \"NotificationsEnabled\" DROP DEFAULT",
    ];
}
