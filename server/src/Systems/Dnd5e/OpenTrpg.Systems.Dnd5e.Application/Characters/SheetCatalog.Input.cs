using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class SheetCatalog
{
    private IEnumerable<ChoiceResourceEffect> TraitResources(Dnd5eCharacter character)
    {
        foreach (var trait in _traitResources.OrderBy(t => t.Index, StringComparer.Ordinal))
        {
            var ofRace = character.RaceIndex is { } race && trait.RaceIndexes.Contains(race, StringComparer.Ordinal);
            var ofSubrace = character.SubraceIndex is { } subrace && trait.SubraceIndexes.Contains(subrace, StringComparer.Ordinal);
            if ((ofRace || ofSubrace) && trait.Resource is { } resource)
            {
                yield return new ChoiceResourceEffect(null, resource)
                {
                    Label = string.Format(Strings.CharTraitLabel, TraitName(trait), (ofSubrace ? Strings.CharWordSubrace : Strings.CharWordRace)),
                    SourceKind = ResourceSourceKinds.Trait,
                    SourceIndex = trait.Index,
                    SourceDescription = ChoiceEffects.Describe(trait.Description),
                };
            }
        }
    }

    private IEnumerable<TraitDefinition> TraitsOf(Dnd5eCharacter character) =>
        _traitResources
            .Where(t => (character.RaceIndex is { } race && t.RaceIndexes.Contains(race, StringComparer.Ordinal))
                || (character.SubraceIndex is { } subrace && t.SubraceIndexes.Contains(subrace, StringComparer.Ordinal)))
            .OrderBy(t => t.Index, StringComparer.Ordinal);

    private IEnumerable<TriggerEffect> TraitTriggers(Dnd5eCharacter character) =>
        TraitsOf(character).SelectMany(t => t.Triggers.Select(rule => new TriggerEffect(TraitName(t), null, rule)));

    public SheetInput InputFor(Dnd5eCharacter character, EquippedGear gear)
    {
        var classes = character.Classes
            .Select(c => (_classInfos.GetValueOrDefault(c.ClassIndex) is { } info ? info with { Name = ClassName(c.ClassIndex) } : new ClassInfo { Index = c.ClassIndex, HitDie = FallbackHitDie })
                .WithSubclassSpellcasting(Subclass(c.SubclassIndex)?.Spellcasting))
            .ToList();
        var race = Race(character.RaceIndex);
        var subrace = Subrace(character.SubraceIndex);

        var features = NamedFeatures();
        var choices = character.Choices.Count == 0 ? null : ChoiceEffects.Build(character, Option, _grantedSpellNames.GetValueOrDefault, o => Texts.Name(o.Source, o.LocalizedJson, o.Name), ChoiceName);
        var featureResources = ChoiceEffects.ClassResources(character, Class, d => NameOf(d, Texts))
            .Concat(ChoiceEffects.FeatureResources(character, features))
            .Concat(CompanionGrants.SharedResources(CompanionGrants.Find(character, features)))
            .Concat(TraitResources(character))
            .Concat(ChoiceEffects.EnhancementResources(character, Option, o => Texts.Name(o.Source, o.LocalizedJson, o.Name)))
            .ToList();
        var featureModifiers = ChoiceEffects.FeatureModifiers(character, features);
        var triggers = ChoiceEffects.FeatureTriggers(character, features).Concat(TraitTriggers(character)).ToList();
        var subclassGrants = ChoiceEffects.SubclassLevelGrants(character, _subclassLevels, SubclassName);
        var (featureCounters, featureCounterSources) = ChoiceEffects.FeatureCounters(character, features);
        var counters = featureCounters.Concat(TraitsOf(character).SelectMany(t => t.Counters.Counters.Select(c => new CounterEffect(TraitName(t), null, c)))).ToList();
        var counterSources = featureCounterSources.Concat(TraitsOf(character).SelectMany(t => t.Counters.Sources.Select(c => new CounterSourceEffect(TraitName(t), c)))).ToList();
        var counterActions = ChoiceEffects.FeatureCounterActions(character, features)
            .Concat(TraitsOf(character).SelectMany(t => t.Counters.Actions.Select(a => new CounterActionEffect(TraitName(t), null, a))))
            .ToList();

        var subclassCasting = new List<GrantedSpellcasting>();
        var atWill = new List<string>();
        foreach (var level in _subclassLevels.Where(l => l.Grants.HasSpells).OrderBy(l => l.Level))
        {
            if (character.Classes.FirstOrDefault(c => c.SubclassIndex == level.SubclassIndex && level.Level <= c.Level) is not { } owner)
            {
                continue;
            }

            var name = SubclassName(level.SubclassIndex) ?? level.SubclassIndex;
            if (level.Grants.SpellcastingAbility is { } ability && subclassCasting.All(g => g.Key != level.SubclassIndex))
            {
                subclassCasting.Add(new GrantedSpellcasting(level.SubclassIndex, name, ability));
            }

            var spellClass = ChoiceEffects.SpellClassIndex(level.Grants, level.SubclassIndex, owner.ClassIndex);
            atWill.AddRange(ChoiceEffects.AtWillKeys(level.Grants, spellClass));
            featureResources.AddRange(ChoiceEffects.SpellUseResources(
                level.Grants,
                spellClass,
                owner.ClassIndex,
                ChoiceEffects.Label(name, level.Level),
                _grantedSpellNames.GetValueOrDefault));
        }

        if (featureResources.Count > 0 || featureModifiers.Count > 0 || subclassGrants.Count > 0 || subclassCasting.Count > 0 || triggers.Count > 0
            || counters.Count > 0 || counterSources.Count > 0 || counterActions.Count > 0 || atWill.Count > 0)
        {
            var current = choices ?? ChoiceEffects.None;
            choices = current with
            {
                Resources = [.. current.Resources, .. featureResources],
                Modifiers = [.. current.Modifiers, .. featureModifiers],
                Grants = [.. current.Grants, .. subclassGrants],
                GrantedSpellcasting = [.. current.GrantedSpellcasting, .. subclassCasting],
                Triggers = [.. current.Triggers, .. triggers],
                Counters = [.. current.Counters, .. counters],
                CounterSources = [.. current.CounterSources, .. counterSources],
                CounterActions = [.. current.CounterActions, .. counterActions],
                AtWillSpells = [.. current.AtWillSpells, .. atWill],
            };
        }

        if (choices is not null)
        {
            choices = choices with { Texts = Texts };
        }

        return new SheetInput(
            character,
            classes,
            race is null ? null : RaceInfo.From(race, RaceExtensions(race.Index)) with { Name = RaceName(race.Index)!, SpellNames = _grantedSpellNames },
            subrace is null ? null : SubraceInfo.From(subrace) with { Name = SubraceName(subrace.Index)!, SpellNames = _grantedSpellNames },
            [.. _skills.Select(k => _skillTexts.GetValueOrDefault(k.Index) is { } skill ? k with { Name = Texts.Name(Dnd5eCatalogSources.Srd, skill.LocalizedJson, k.Name) } : k)],
            gear,
            choices);
    }
}
