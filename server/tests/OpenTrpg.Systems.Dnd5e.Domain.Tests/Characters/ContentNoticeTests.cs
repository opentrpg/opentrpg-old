using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class ContentNoticeTests
{
    private static readonly DateTimeOffset At = new(2026, 1, 1, 0, 0, 0, TimeSpan.Zero);

    private static ContentSnapshot Snapshot(string type, string index) => new(type, index, "0011223344556677", At);

    [Fact]
    public void A_used_element_with_a_snapshot_gives_a_content_notice_changed_or_removed()
    {
        IReadOnlyList<ContentSnapshot> snapshots =
            [Snapshot(ContentSnapshot.ClassesType, "brumas-guardian"), Snapshot(ContentSnapshot.SpellsType, "brumas-chispa"), Snapshot(ContentSnapshot.RacesType, "brumas-otra")];
        ContentUse[] uses =
        [
            new(ContentSnapshot.ClassesType, "brumas-guardian", "Guardián", true, 3, "brumas-guardian"),
            new(ContentSnapshot.SpellsType, "brumas-chispa", "brumas-chispa", false, 0, "wizard"),
            new(ContentSnapshot.SpellsType, "brumas-chispa", "brumas-chispa", false, 0, "cleric"),
            new(ContentSnapshot.RacesType, "brumas-raza", "Raza", true),
        ];

        var notices = ChoiceValidity.ContentNotices(snapshots, uses);

        Assert.Equal(2, notices.Count);
        var changed = notices[0];
        Assert.Equal(
            (ChoiceValidity.ContentKind, "classes", "brumas-guardian", "Guardián", 3, "brumas-guardian", InvalidChoiceCodes.ContentChanged),
            (changed.Kind, changed.SetId, changed.Item.Index, changed.Item.Name, changed.Level, changed.ClassIndex, changed.Code));
        var removed = notices[1];
        Assert.Equal(("spells", "wizard", InvalidChoiceCodes.ContentRemoved, 0), (removed.SetId, removed.ClassIndex, removed.Code, removed.Level));
        Assert.True(ChoiceValidity.IsRemoved(notices, "spells", "brumas-chispa"));
        Assert.False(ChoiceValidity.IsRemoved(notices, "classes", "brumas-guardian"));
        Assert.False(ChoiceValidity.IsRemoved(notices, "spells", null));
    }

    [Fact]
    public void Pick_snapshots_stay_with_the_choice_rules_and_do_not_give_content_notices()
    {
        var snapshot = Snapshot(ContentSnapshot.FeatsType, "brumas-paso");
        var notices = ChoiceValidity.ContentNotices([snapshot], [new ContentUse(ContentSnapshot.FeatsType, "brumas-paso", "Paso", true)]);

        Assert.Empty(notices);
        var pick = new ActivePick(null, "asi", 4, "AsiOrFeat", "feats", new ChoiceItem("brumas-paso", "Paso")) { ChosenAt = At };
        Assert.True(snapshot.Covers(pick));
        Assert.False(Snapshot(ContentSnapshot.SpellsType, "brumas-paso").Covers(pick));
    }

    [Fact]
    public void Renaming_merges_snapshots_that_meet_on_the_same_index_and_without_drops_one()
    {
        IReadOnlyList<ContentSnapshot> current = [Snapshot("items", "brumas-farol"), Snapshot("items", "brumas-lampara"), Snapshot("spells", "brumas-farol")];

        var renamed = ContentSnapshotList.Rename(current, "items", "brumas-farol", "brumas-lampara");

        Assert.Equal([("items", "brumas-lampara"), ("spells", "brumas-farol")], renamed.Select(s => (s.Type, s.Index)));
        Assert.Equal([("items", "brumas-lampara")], ContentSnapshotList.Without(renamed, "spells", "brumas-farol").Select(s => (s.Type, s.Index)));
    }
}
