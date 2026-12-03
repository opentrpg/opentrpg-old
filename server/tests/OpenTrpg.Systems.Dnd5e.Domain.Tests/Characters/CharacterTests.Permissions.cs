using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CharacterTests
{
    [Fact]
    public void Activate_moves_a_draft_to_active_at_full_hp_once()
    {
        var character = NewCharacter();

        character.Activate(12, Now);

        Assert.Equal((CharacterStatus.Active, 12), (character.Status, character.HitPointsCurrent));
        Assert.Equal(DomainErrorKind.Conflict, Assert.Throws<DomainException>(() => character.Activate(12, Now)).Kind);
    }

    [Fact]
    public void RefreshHitPoints_fills_drafts_and_caps_active_characters()
    {
        var character = NewCharacter();
        character.RefreshHitPoints(10);
        Assert.Equal(10, character.HitPointsCurrent);

        character.Activate(10, Now);
        character.ApplyCombatUpdate(new CombatUpdate { HitPointsCurrent = 7 }, 10, Now);
        character.RefreshHitPoints(20);
        Assert.Equal(7, character.HitPointsCurrent);
        character.RefreshHitPoints(5);
        Assert.Equal(5, character.HitPointsCurrent);
    }

    [Fact]
    public void Sheet_edit_mode_depends_on_role_and_status()
    {
        var character = NewCharacter(ownerUserId: _owner);

        Assert.Equal(SheetEditMode.Direct, character.ResolveSheetEdit(_owner, actorIsDm: false));
        Assert.Equal(SheetEditMode.Direct, character.ResolveSheetEdit(_other, actorIsDm: true));
        Assert.Equal(DomainErrorKind.Forbidden, Assert.Throws<DomainException>(() => character.ResolveSheetEdit(_other, false)).Kind);

        character.Activate(10, Now);

        Assert.Equal(SheetEditMode.RequiresApproval, character.ResolveSheetEdit(_owner, false));
        Assert.Equal(SheetEditMode.Direct, character.ResolveSheetEdit(_other, true));
    }

    [Fact]
    public void Delete_submit_track_and_view_permissions()
    {
        var character = NewCharacter(ownerUserId: _owner);

        character.Character.EnsureCanDelete(_owner, false);
        character.Character.EnsureCanSubmit(_owner);
        character.EnsureCanTrack(_owner, false);
        character.EnsureCanTrack(_other, true);
        Assert.True(character.CanViewSheet(_owner, false));
        Assert.False(character.CanViewSheet(_other, false));
        Assert.Throws<DomainException>(() => character.Character.EnsureCanSubmit(_other));
        Assert.Throws<DomainException>(() => character.EnsureCanTrack(_other, false));
        Assert.Throws<DomainException>(() => character.Character.EnsureCanDelete(_other, false));

        character.Activate(10, Now);

        Assert.Equal(DomainErrorKind.Forbidden, Assert.Throws<DomainException>(() => character.Character.EnsureCanDelete(_owner, false)).Kind);
        character.Character.EnsureCanDelete(_other, true);
        Assert.Equal(DomainErrorKind.Conflict, Assert.Throws<DomainException>(() => character.Character.EnsureCanSubmit(_owner)).Kind);
    }
}
