using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class LevelUpRules
{
    public static void EnsureCanLevelUp(LoadedDnd5eCharacter loaded, Guid actorUserId)
    {
        ArgumentNullException.ThrowIfNull(loaded);
        if (!loaded.Character.CanViewSheet(actorUserId, loaded.IsDm))
        {
            throw AppException.Forbidden(Strings.CharLevelUpForbidden);
        }

        loaded.Character.LevelUpTarget(loaded.IsDm);
    }
}
