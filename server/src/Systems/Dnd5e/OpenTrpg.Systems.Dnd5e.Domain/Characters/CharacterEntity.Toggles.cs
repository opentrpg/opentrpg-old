using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class CharacterEntity
{
    public string TogglesJson { get; private set; } = "[]";

    public IReadOnlyList<string> TogglesOn => EntityRuleJson.ParseAs<List<string>>(TogglesJson) ?? [];

    public void SetToggle(EntityRule rule, string key, bool on, int occupants, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rule);
        EnsureNotLost();
        var toggle = rule.Toggles.FirstOrDefault(t => t.Key == key)
            ?? throw DomainException.NotFound(string.Format(Strings.SheetEntityToggleUnknown, key));
        if (on && toggle.BlocksEntering && occupants > 0)
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntityToggleOccupied, toggle.Name));
        }

        var current = TogglesOn.Where(k => k != key).ToList();
        if (on)
        {
            current.Add(key);
        }

        TogglesJson = EntityRuleJson.ToJson(current);
        UpdatedAt = now;
    }
}
