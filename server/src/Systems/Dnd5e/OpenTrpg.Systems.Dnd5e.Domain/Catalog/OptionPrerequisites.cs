using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record OptionPrerequisites(int? MinLevel, string? PactBoon, string? Cantrip, IReadOnlyDictionary<string, int> Abilities)
{
    public static OptionPrerequisites None { get; } = new(null, null, null, new Dictionary<string, int>());

    public IReadOnlyList<string> Races { get; init; } = [];

    public IReadOnlyList<string> ArmorProficiencies { get; init; } = [];

    public IReadOnlyList<string> WeaponProficiencies { get; init; } = [];

    public bool Spellcasting { get; init; }

    public IReadOnlyList<string> Subclasses { get; init; } = [];

    public IReadOnlyList<string> Options { get; init; } = [];

    public IReadOnlyList<OptionPrerequisites> AnyOf { get; init; } = [];

    public string? ClassFeature { get; init; }

    public IReadOnlyList<string> Classes { get; init; } = [];

    public int? CharacterLevel { get; init; }

    public int? SpellcastingAbilityMin { get; init; }

    public IReadOnlyList<string> Sizes { get; init; } = [];

    public bool IsEmpty =>
        MinLevel is null && PactBoon is null && Cantrip is null && Abilities.Count == 0
        && Races.Count == 0 && ArmorProficiencies.Count == 0 && WeaponProficiencies.Count == 0 && !Spellcasting
        && Subclasses.Count == 0 && Options.Count == 0 && AnyOf.Count == 0 && ClassFeature is null && Classes.Count == 0
        && CharacterLevel is null && SpellcastingAbilityMin is null && Sizes.Count == 0;

    public IEnumerable<string> ReferencedOptions =>
        (PactBoon is null ? Options : Options.Append(PactBoon)).Concat(AnyOf.SelectMany(a => a.ReferencedOptions));

    public IEnumerable<string> ReferencedSubclasses => Subclasses.Concat(AnyOf.SelectMany(a => a.ReferencedSubclasses));

    public IEnumerable<string> ReferencedSpells =>
        (Cantrip is null ? [] : new[] { Cantrip }).Concat(AnyOf.SelectMany(a => a.ReferencedSpells));

    public IEnumerable<string> ReferencedRaces => Races.Concat(AnyOf.SelectMany(a => a.ReferencedRaces));
}
