using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed class PartyStashItem : EntityBase
{
    private PartyStashItem()
    {
    }

    public Guid CampaignId { get; private set; }

    public Guid? TemplateId { get; private set; }

    public ItemOverrides Overrides { get; private set; } = ItemOverrides.None();

    public int Quantity { get; private set; }

    public int? Charges { get; private set; }

    public int? ChargesMax { get; private set; }

    public string? Notes { get; private set; }

    public DateTimeOffset AddedAt { get; private set; }

    public Guid AddedByUserId { get; private set; }

    public int Version { get; private set; }

    public bool HasCharges => ChargesMax is not null;

    public static PartyStashItem Create(
        Guid campaignId,
        Guid? templateId,
        ItemOverrides overrides,
        int quantity,
        string? notes,
        Guid addedByUserId,
        DateTimeOffset now,
        int? charges = null,
        int? chargesMax = null)
    {
        ArgumentNullException.ThrowIfNull(overrides);
        ValidateQuantity(quantity);
        var normalized = overrides.Normalize();
        if (templateId is null && normalized.Name is null)
        {
            throw DomainException.RuleViolation(Strings.ItemWithoutTemplateNeedsName);
        }

        if (chargesMax is not null && (chargesMax is < 0 or > ItemLimits.MaxCharges || charges is null || charges < 0 || charges > chargesMax))
        {
            throw DomainException.RuleViolation(string.Format(Strings.ChargesRange, ItemLimits.MaxCharges));
        }

        return new PartyStashItem
        {
            CampaignId = campaignId,
            TemplateId = templateId,
            Overrides = normalized,
            Quantity = quantity,
            Charges = chargesMax is null ? null : charges,
            ChargesMax = chargesMax,
            Notes = NormalizeNotes(notes),
            AddedAt = now,
            AddedByUserId = addedByUserId,
            CreatedAt = now,
        };
    }

    public bool CanStackWith(Guid? templateId, ItemOverrides overrides, bool hasCharges) =>
        templateId is not null && TemplateId == templateId && Overrides.IsEmpty && overrides.IsEmpty && !HasCharges && !hasCharges;

    public void AddQuantity(int amount)
    {
        ValidateQuantity(amount);
        if ((long)Quantity + amount > ItemLimits.MaxQuantity)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ItemStackTooLarge, ItemLimits.MaxQuantity));
        }

        Quantity += amount;
        Version++;
    }

    public void RemoveQuantity(int amount)
    {
        ValidateQuantity(amount);
        if (amount > Quantity)
        {
            throw DomainException.RuleViolation(string.Format(Strings.StashItemOnlyUnitsAvailable, Quantity));
        }

        Quantity -= amount;
        Version++;
    }

    public void Update(int? quantity, bool setNotes, string? notes)
    {
        if (quantity is { } q)
        {
            ValidateQuantity(q);
        }

        var normalizedNotes = setNotes ? NormalizeNotes(notes) : Notes;
        Quantity = quantity ?? Quantity;
        Notes = normalizedNotes;
        Version++;
    }

    private static void ValidateQuantity(int quantity)
    {
        if (quantity is < 1 or > ItemLimits.MaxQuantity)
        {
            throw DomainException.RuleViolation(string.Format(Strings.QuantityRange, ItemLimits.MaxQuantity));
        }
    }

    private static string? NormalizeNotes(string? notes)
    {
        var trimmed = notes?.Trim();
        if (trimmed is { Length: > ItemLimits.NotesMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.ReleaseNotesTooLong, ItemLimits.NotesMaxLength));
        }

        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }
}
