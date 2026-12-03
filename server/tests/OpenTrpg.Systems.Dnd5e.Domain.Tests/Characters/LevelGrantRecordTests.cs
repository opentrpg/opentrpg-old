using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class LevelGrantRecordTests
{
    private static readonly DateTimeOffset Granted = new(2026, 12, 4, 11, 3, 0, TimeSpan.Zero);

    [Fact]
    public void The_first_seen_time_wins_and_completion_closes_the_grant()
    {
        var grant = LevelGrant.Create(Guid.NewGuid(), Guid.NewGuid(), 3, Guid.NewGuid(), Granted);

        Assert.True(grant.MarkSeen(Granted.AddSeconds(20)));
        Assert.False(grant.MarkSeen(Granted.AddMinutes(1)));
        Assert.True(grant.Complete(Granted.AddMinutes(1)));
        Assert.False(grant.Complete(Granted.AddMinutes(2)));

        Assert.Equal((Granted.AddSeconds(20), Granted.AddMinutes(1), false), (grant.SeenAt, grant.CompletedAt, grant.IsOpen));
    }

    [Fact]
    public void A_completed_grant_is_not_marked_as_seen_afterwards()
    {
        var grant = LevelGrant.Create(Guid.NewGuid(), Guid.NewGuid(), 2, Guid.NewGuid(), Granted);
        grant.Complete(Granted.AddMinutes(1));

        Assert.False(grant.MarkSeen(Granted.AddMinutes(2)));
        Assert.Null(grant.SeenAt);
    }
}
