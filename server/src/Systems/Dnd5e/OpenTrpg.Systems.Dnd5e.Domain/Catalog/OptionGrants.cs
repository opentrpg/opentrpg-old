using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record OptionGrants(
    IReadOnlyList<string> Skills,
    IReadOnlyList<string> Cantrips,
    IReadOnlyList<GrantedSpell> Spells,
    IReadOnlyList<string> Armor,
    IReadOnlyList<string> Weapons,
    IReadOnlyList<string> Tools,
    IReadOnlyList<string> Languages,
    IReadOnlyList<string> SavingThrows)
{
    public static OptionGrants None { get; } = new([], [], [], [], [], [], [], []);

    public string? SpellcastingAbility { get; init; }

    public IReadOnlyList<string> Options { get; init; } = [];

    public IReadOnlyList<string> Resistances { get; init; } = [];

    public IReadOnlyList<string> Immunities { get; init; } = [];

    public IReadOnlyList<string> ConditionImmunities { get; init; } = [];

    public string? Size { get; init; }

    public RemovedSavingThrows? RemoveSavingThrows { get; init; }

    public int SkillChoicesDelta { get; init; }

    public IReadOnlyList<string> RemoveSkills { get; init; } = [];

    public IReadOnlyList<NaturalWeapon> NaturalWeapons { get; init; } = [];

    public bool IgnoreArmorStrength { get; init; }

    public bool IsEmpty =>
        Skills.Count + Cantrips.Count + Spells.Count + Armor.Count + Weapons.Count + Tools.Count + Languages.Count + SavingThrows.Count + Options.Count == 0;

    public bool HasSheetEffects =>
        Resistances.Count + Immunities.Count + ConditionImmunities.Count + NaturalWeapons.Count > 0 || Size is not null || RemoveSavingThrows is not null || RemoveSkills.Count > 0 || IgnoreArmorStrength;

    public bool HasSpells => Spells.Count + Cantrips.Count > 0;

    public OptionGrants Merge(OptionGrants other)
    {
        ArgumentNullException.ThrowIfNull(other);
        if (other.IsEmpty && other.SpellcastingAbility is null && !other.HasSheetEffects)
        {
            return this;
        }

        static IReadOnlyList<string> Union(IReadOnlyList<string> a, IReadOnlyList<string> b) => [.. a.Concat(b).Distinct(StringComparer.Ordinal)];

        return new OptionGrants(
            Union(Skills, other.Skills),
            Union(Cantrips, other.Cantrips),
            [.. Spells.Concat(other.Spells).GroupBy(s => s.Index, StringComparer.Ordinal).Select(g => g.First())],
            Union(Armor, other.Armor),
            Union(Weapons, other.Weapons),
            Union(Tools, other.Tools),
            Union(Languages, other.Languages),
            Union(SavingThrows, other.SavingThrows))
        {
            SpellcastingAbility = SpellcastingAbility ?? other.SpellcastingAbility,
            Options = Union(Options, other.Options),
            Resistances = Union(Resistances, other.Resistances),
            Immunities = Union(Immunities, other.Immunities),
            ConditionImmunities = Union(ConditionImmunities, other.ConditionImmunities),
            Size = Size ?? other.Size,
            RemoveSavingThrows = RemoveSavingThrows ?? other.RemoveSavingThrows,
            SkillChoicesDelta = SkillChoicesDelta + other.SkillChoicesDelta,
            RemoveSkills = Union(RemoveSkills, other.RemoveSkills),
            NaturalWeapons = [.. NaturalWeapons, .. other.NaturalWeapons.Where(w => NaturalWeapons.All(n => n.Name != w.Name))],
            IgnoreArmorStrength = IgnoreArmorStrength || other.IgnoreArmorStrength,
        };
    }
}
