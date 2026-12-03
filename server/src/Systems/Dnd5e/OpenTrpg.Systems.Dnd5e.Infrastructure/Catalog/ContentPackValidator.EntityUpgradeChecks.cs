using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void CheckEntityUpgradeReferences(ContentPackRows rows)
    {
        if (_entityUpgrades.Count == 0)
        {
            return;
        }

        var declared = rows.Features
            .Select(f => (Rule: f.Entity, ClassIndex: (string?)f.ClassIndex, f.SubclassIndex))
            .Concat(rows.Options.Select(o => (Rule: o.Entity, ClassIndex: (string?)null, SubclassIndex: (string?)null)))
            .Where(e => e.Rule is not null)
            .ToList();
        foreach (var (path, setId, upgrade) in _entityUpgrades)
        {
            var owners = declared.Where(e => e.Rule!.Key == upgrade.Entity).ToList();
            if (owners.Count == 0)
            {
                AddError($"{path}.entity", string.Format(Strings.PackEntityUpgradeUnknown, upgrade.Entity));
                continue;
            }

            var choosers = rows.LevelChoiceRules.Where(r => r.SetId == setId).ToList();
            if (!owners.Any(o => o.ClassIndex is null
                || choosers.Any(r => r.ClassIndex == o.ClassIndex && (o.SubclassIndex is null || r.SubclassIndex is null || r.SubclassIndex == o.SubclassIndex))))
            {
                AddError($"{path}.entity", string.Format(Strings.PackEntityUpgradeOtherClass, upgrade.Entity, setId));
            }

            var rule = owners[0].Rule!;
            if (rule.Kind != EntityKind.Vehicle && (upgrade.Seats.Count > 0 || upgrade.Slots.Count > 0 || upgrade.Toggles.Count > 0))
            {
                AddError(path, Strings.PackEntityFieldNotForKind);
            }

            if (upgrade.Seats.Any(s => s.Role == SeatRole.Pilot || rule.Seats.Any(b => b.Key == s.Key)))
            {
                AddError($"{path}.seats", Strings.PackEntityUpgradeSeat);
            }

            var slotted = rule.Slots.Count > 0 || _entityUpgrades.Any(u => u.Upgrade.Entity == upgrade.Entity && u.Upgrade.Slots.Count > 0);
            if (upgrade.InstalledEnhancement is not null && !slotted)
            {
                AddError($"{path}.installedEnhancement", Strings.PackEntityUpgradeNoSlots);
            }
        }
    }
}
