using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Application;

public static class Dnd5eEventTypes
{
    public const string PartyRest = "party.rest";

    public const string PartyNewDay = "party.newDay";

    public const string LevelUpGranted = "levelUp.granted";

    public const string LevelUpCompleted = "levelUp.completed";

    public const string LevelUpSeen = "levelUp.seen";

    public const string EncounterUpdated = "encounter.updated";

    public static IReadOnlyList<string> All { get; } = [PartyRest, PartyNewDay, LevelUpGranted, LevelUpCompleted, LevelUpSeen, EncounterUpdated];
}
