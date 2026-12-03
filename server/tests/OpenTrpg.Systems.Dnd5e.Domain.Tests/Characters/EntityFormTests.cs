using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class EntityFormTests
{
    [Fact]
    public void Damage_inside_a_form_hits_the_form_first_and_keeps_the_concentration_check_on_the_full_amount()
    {
        var owner = EntityTests.Pilot(out var sheet);
        owner.ApplyCombatUpdate(new CombatUpdate { ConcentratingOnSpellIndex = "bless" }, sheet.HitPointsMax, Now);
        var form = NewForm(owner, 30);

        var result = owner.ApplyDamage(24, Now, form);

        Assert.Equal((6, sheet.HitPointsMax), (form.HitPointsCurrent, owner.HitPointsCurrent));
        Assert.Equal(12, result.ConcentrationCheckDc);
        Assert.False(result.Form!.Reverted);
        Assert.Equal(EntityStatus.Active, form.Status);
    }

    [Fact]
    public void A_form_at_zero_reverts_and_the_excess_goes_to_the_owner_temporary_hit_points_first()
    {
        var owner = EntityTests.Pilot(out var sheet);
        owner.ApplyCombatUpdate(new CombatUpdate { TemporaryHitPoints = 3 }, sheet.HitPointsMax, Now);
        var form = NewForm(owner, 10);

        var result = owner.ApplyDamage(15, Now, form);

        Assert.True(result.Form!.Reverted);
        Assert.Equal(5, result.Form.Overflow);
        Assert.Equal((0, sheet.HitPointsMax - 2), (owner.TemporaryHitPoints, owner.HitPointsCurrent));
    }

    [Fact]
    public void A_form_keeps_its_fixed_maximum_and_heals_up_to_it()
    {
        var owner = EntityTests.Pilot(out _);
        var form = NewForm(owner, 13);
        owner.ApplyDamage(5, Now, form);

        form.Restore(50, form.FormHitPointsMax!.Value, Now);

        Assert.Equal((13, 13), (form.HitPointsCurrent, form.FormHitPointsMax));
    }

    private static CharacterEntity NewForm(Dnd5eCharacter owner, int hitPoints) =>
        CharacterEntity.CreateForm(owner.CampaignId, owner.Id, EntityTests.Form, "rasgo-forma", "lobo-ejemplo", null, hitPoints, Now);
}
