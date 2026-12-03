using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record NaturalWeapon(string Name, string? Damage, string DamageType)
{
    public const int NameMaxLength = 100;

    public ScaledTable<string>? DamageByLevel { get; init; }

    public bool Finesse { get; init; }

    public int Reach { get; init; } = 5;

    public GrantUses? Uses { get; init; }

    public Condition? Condition { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public string? DamageAt(Formulas.IFormulaVariables variables) =>
        DamageByLevel?.At(variables, ScaleVariables.CharacterLevel)?.Value ?? Damage;
}

public sealed record RemovedSavingThrows(int Choose, IReadOnlyList<string> From)
{
    public IReadOnlyList<string> Fixed => From.Count == Choose ? From : [];
}

public sealed record AbilityIncrease(int Amount, IReadOnlyList<string> From);

public sealed record GrantedSpell(string Index, int? MinLevel)
{
    public GrantUses? Uses { get; init; }

    public bool AtWill { get; init; }
}
