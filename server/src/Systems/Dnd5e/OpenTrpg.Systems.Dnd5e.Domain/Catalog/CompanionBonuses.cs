using System.Globalization;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record CompanionHitPointsTerm(string Symbol, int Factor)
{
    public const string Constant = "constant";
    public const string Beast = "beast";

    public override string ToString() => Symbol == Constant
        ? Factor.ToString(CultureInfo.InvariantCulture)
        : Factor == 1 ? Symbol : $"{Factor.ToString(CultureInfo.InvariantCulture)}*{Symbol}";
}

public sealed record CompanionBonuses(string? ArmorClass, string? SavingThrows, string? Attack, string? Damage)
{
    public const string ProficiencyBonus = "proficiencyBonus";

    public static CompanionBonuses None { get; } = new(null, null, null, null);

    [System.Text.Json.Serialization.JsonIgnore]
    public bool IsEmpty => ArmorClass is null && SavingThrows is null && Attack is null && Damage is null;

    public static bool IsValid(string? value) =>
        value is null or ProficiencyBonus
        || (int.TryParse(value, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out var number) && number is >= -10 and <= 30);

    public static int Resolve(string? value, int proficiencyBonus) =>
        value == ProficiencyBonus ? proficiencyBonus
        : int.TryParse(value, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out var number) ? number : 0;
}
