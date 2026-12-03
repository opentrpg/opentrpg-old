using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record InstalledItem(string SlotKey, Guid ItemId)
{
    public string? EnhancementIndex { get; init; }
}

public sealed record InstallCandidate(Guid ItemId, string Name, string? Kind, string? Category, bool Ranged);

public sealed partial class CharacterEntity
{
    public string InstalledJson { get; private set; } = "[]";

    public bool SlotWindowOpen { get; private set; }

    public IReadOnlyList<InstalledItem> Installed => EntityRuleJson.ParseAs<List<InstalledItem>>(InstalledJson) ?? [];

    public bool WindowOpen(EntityRule rule) => rule?.ChangeWindow == EntitySlotValues.Any || SlotWindowOpen;

    public void Install(EntityRule rule, string slotKey, InstallCandidate item, Func<Guid, bool> ranged, bool dm, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(item);
        ArgumentNullException.ThrowIfNull(ranged);
        EnsureNotLost();
        var slot = SlotOf(rule, slotKey);
        EnsureWindow(rule, dm);
        var installed = Installed.ToList();
        if (installed.Any(i => i.ItemId == item.ItemId))
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntityItemAlreadyInstalled, item.Name));
        }

        var allowed = slot.Allowed;
        if (item.Kind is not { } kind || !allowed.Kinds.Contains(kind, StringComparer.Ordinal)
            || (allowed.Categories.Count > 0 && !allowed.Categories.Contains(item.Category ?? string.Empty, StringComparer.Ordinal))
            || (allowed.Range is { } range && range != (item.Ranged ? EntitySlotValues.Ranged : EntitySlotValues.Melee)))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetEntitySlotNotAllowed, item.Name, slot.Label));
        }

        if (installed.Count(i => i.SlotKey == slot.Key) >= slot.Count)
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntitySlotFull, slot.Label, slot.Count));
        }

        var rangeName = item.Ranged ? EntitySlotValues.Ranged : EntitySlotValues.Melee;
        foreach (var limit in rule.SlotLimits.Where(l => l.Range == rangeName))
        {
            if (installed.Count(i => (ranged(i.ItemId) ? EntitySlotValues.Ranged : EntitySlotValues.Melee) == limit.Range) >= limit.Max)
            {
                throw DomainException.Conflict(string.Format(Strings.SheetEntitySlotLimit, limit.Max, limit.Range));
            }
        }

        installed.Add(new InstalledItem(slot.Key, item.ItemId));
        Store(installed, now);
    }

    public void Uninstall(EntityRule rule, string slotKey, Guid itemId, bool dm, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rule);
        EnsureWindow(rule, dm);
        var installed = Installed.ToList();
        if (installed.RemoveAll(i => i.SlotKey == slotKey && i.ItemId == itemId) == 0)
        {
            throw DomainException.NotFound(Strings.SheetEntityItemNotInstalled);
        }

        Store(installed, now);
    }

    public void Enhance(EntityRule rule, string slotKey, Guid itemId, string upgradeIndex, bool dm, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rule);
        EnsureWindow(rule, dm);
        if (rule.Upgrades.FirstOrDefault(u => u.Index == upgradeIndex) is not { Rule.InstalledEnhancement: not null })
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetEntityEnhancementUnknown, upgradeIndex));
        }

        var installed = Installed.ToList();
        var index = installed.FindIndex(i => i.SlotKey == slotKey && i.ItemId == itemId);
        if (index < 0)
        {
            throw DomainException.NotFound(Strings.SheetEntityItemNotInstalled);
        }

        installed = [.. installed.Select((item, i) => i == index
            ? item with { EnhancementIndex = upgradeIndex }
            : item.EnhancementIndex == upgradeIndex ? item with { EnhancementIndex = null } : item)];
        Store(installed, now);
    }

    public IReadOnlyList<InstalledItem> ClearInstalled(DateTimeOffset now)
    {
        var removed = Installed;
        Store([], now);
        return removed;
    }

    public void OpenSlotWindow(DateTimeOffset now)
    {
        SlotWindowOpen = true;
        UpdatedAt = now;
    }

    public void CloseSlotWindow(DateTimeOffset now)
    {
        SlotWindowOpen = false;
        UpdatedAt = now;
    }

    private EntitySlotRule SlotOf(EntityRule rule, string slotKey) =>
        rule.Slot(slotKey) ?? throw DomainException.NotFound(string.Format(Strings.SheetEntitySlotUnknown, slotKey));

    private void EnsureWindow(EntityRule rule, bool dm)
    {
        if (!dm && !WindowOpen(rule))
        {
            throw DomainException.Conflict(string.Format(Strings.SheetEntitySlotWindowClosed, Name));
        }
    }

    private void Store(List<InstalledItem> installed, DateTimeOffset now)
    {
        InstalledJson = EntityRuleJson.ToJson(installed);
        UpdatedAt = now;
    }
}
