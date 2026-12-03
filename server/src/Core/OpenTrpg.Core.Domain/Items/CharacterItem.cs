using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed class CharacterItem
{
    private CharacterItem()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid CharacterId { get; private set; }

    public Guid CampaignId { get; private set; }

    public Guid? TemplateId { get; private set; }

    public int Quantity { get; private set; }

    public bool Equipped { get; private set; }

    public string SystemStateJson { get; private set; } = "{}";

    public int? Charges { get; private set; }

    public int? ChargesMax { get; private set; }

    public int SortOrder { get; private set; }

    public string? Notes { get; private set; }

    public ItemOverrides Overrides { get; private set; } = ItemOverrides.None();

    public DateTimeOffset CreatedAt { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    public bool HasCharges => ChargesMax is not null;

    public bool CanStackWith(Guid? templateId, ItemOverrides overrides) =>
        templateId is not null && TemplateId == templateId && Overrides.IsEmpty && overrides.IsEmpty && !HasCharges;

    internal static CharacterItem Create(Guid characterId, Guid campaignId, Guid? templateId, ItemOverrides overrides, int quantity, int sortOrder, DateTimeOffset now) => new()
    {
        CharacterId = characterId,
        CampaignId = campaignId,
        TemplateId = templateId,
        Overrides = overrides,
        Quantity = quantity,
        SortOrder = sortOrder,
        CreatedAt = now,
        UpdatedAt = now,
    };

    internal void AddQuantity(int amount, DateTimeOffset now)
    {
        if ((long)Quantity + amount > ItemLimits.MaxQuantity)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ItemStackTooLarge, ItemLimits.MaxQuantity));
        }

        Quantity += amount;
        UpdatedAt = now;
    }

    internal void RemoveQuantity(int amount, DateTimeOffset now)
    {
        if (amount > Quantity)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ItemOnlyUnitsAvailable, Quantity));
        }

        Quantity -= amount;
        UpdatedAt = now;
    }

    internal void SpendCharges(int amount, DateTimeOffset now)
    {
        if (Charges is not { } charges || charges < amount)
        {
            throw DomainException.RuleViolation(Strings.ItemNotEnoughCharges);
        }

        Charges = charges - amount;
        UpdatedAt = now;
    }

    internal void SetCharges(int? charges, DateTimeOffset now)
    {
        if (charges is null)
        {
            Charges = null;
            ChargesMax = null;
        }
        else
        {
            if (charges < 0 || charges > (ChargesMax ?? ItemLimits.MaxCharges))
            {
                throw DomainException.RuleViolation(string.Format(Strings.ChargesRange, ChargesMax ?? ItemLimits.MaxCharges));
            }

            ChargesMax ??= charges;
            Charges = charges;
        }

        UpdatedAt = now;
    }

    internal void RestoreCharges(int charges, int chargesMax, DateTimeOffset now)
    {
        if (chargesMax is < 0 or > ItemLimits.MaxCharges || charges < 0 || charges > chargesMax)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ChargesRange, ItemLimits.MaxCharges));
        }

        ChargesMax = chargesMax;
        Charges = charges;
        UpdatedAt = now;
    }

    internal void SetEquipped(bool equipped, DateTimeOffset now)
    {
        Equipped = equipped;
        UpdatedAt = now;
    }

    internal void SetSystemState(string systemStateJson, DateTimeOffset now)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(systemStateJson);
        SystemStateJson = systemStateJson;
        UpdatedAt = now;
    }

    internal void SetNotes(string? notes, DateTimeOffset now)
    {
        var trimmed = notes?.Trim();
        if (trimmed is { Length: > ItemLimits.NotesMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.ReleaseNotesTooLong, ItemLimits.NotesMaxLength));
        }

        Notes = string.IsNullOrEmpty(trimmed) ? null : trimmed;
        UpdatedAt = now;
    }

    internal void SetSortOrder(int sortOrder, DateTimeOffset now)
    {
        SortOrder = sortOrder;
        UpdatedAt = now;
    }
}
