using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void Creature(string path, PackCreatureJson creature, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "creatures", creature.Index);
        var name = RequiredText($"{path}.name", creature.Name, NameMaxLength);
        var size = RequiredText($"{path}.size", creature.Size, ShortTextMaxLength);
        var knownSize = Sizes.FirstOrDefault(s => string.Equals(s, size, StringComparison.OrdinalIgnoreCase));
        if (size.Length > 0 && knownSize is null)
        {
            AddError($"{path}.size", string.Format(Strings.PackSizeUnknown, string.Join(", ", Sizes)));
        }

        var type = RequiredText($"{path}.type", creature.Type, CreatureDefinition.TypeMaxLength).ToLowerInvariant();
        var cr = creature.ChallengeRating;
        if (cr is null)
        {
            AddError($"{path}.challengeRating", Strings.PackRequiredField);
        }
        else if (cr is < 0 or > 30)
        {
            AddError($"{path}.challengeRating", Strings.PackChallengeRatingRange);
        }

        var abilities = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (var ability in Abilities.All)
        {
            abilities[ability] = 10;
        }

        foreach (var (key, value) in creature.Abilities ?? [])
        {
            var ability = key.Trim().ToLowerInvariant();
            if (!Abilities.IsValid(ability))
            {
                AddError($"{path}.abilities.{key}", Strings.PackAbilityUnknownHint);
            }
            else if (RequiredInt($"{path}.abilities.{key}", value, 1, 30) is { } score)
            {
                abilities[ability] = score;
            }
        }

        Dictionary<string, int> Bonuses(string field, Dictionary<string, int?>? values, Func<string, bool> valid, string error)
        {
            var result = new Dictionary<string, int>(StringComparer.Ordinal);
            foreach (var (key, value) in values ?? [])
            {
                var normalized = key.Trim().ToLowerInvariant();
                if (!valid(normalized))
                {
                    AddError($"{path}.{field}.{key}", error);
                }
                else if (RequiredInt($"{path}.{field}.{key}", value, -10, 30) is { } bonus)
                {
                    result[normalized] = bonus;
                }
            }

            return result;
        }

        var speeds = CreatureSpeeds($"{path}.speed", creature.Speed);

        var senses = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var (key, value) in creature.Senses ?? [])
        {
            if (NullableText($"{path}.senses.{key}", value, ShortTextMaxLength) is { } sense)
            {
                senses[key.Trim()] = sense;
            }
        }

        var hitPoints = RequiredInt($"{path}.hitPoints", creature.HitPoints, 1, 10_000) ?? 1;
        var challenge = cr is >= 0 and <= 30 ? cr.Value : 0;
        var dto = new CreatureDto(
            index ?? string.Empty,
            name,
            knownSize ?? size,
            OptionalText($"{path}.alignment", creature.Alignment, ShortTextMaxLength),
            challenge,
            CreatureDto.FormatChallengeRating(challenge),
            OptionalInt($"{path}.xp", creature.Xp, 0, 1_000_000) ?? 0,
            OptionalInt($"{path}.proficiencyBonus", creature.ProficiencyBonus, 2, 9) ?? Math.Max(2, 2 + ((int)Math.Max(1, challenge) - 1) / 4),
            RequiredInt($"{path}.armorClass", creature.ArmorClass, 1, 40) ?? 10,
            NullableText($"{path}.armorClassType", creature.ArmorClassType, ShortTextMaxLength),
            hitPoints,
            OptionalText($"{path}.hitDice", creature.HitDice, ShortTextMaxLength),
            NullableText($"{path}.hitPointsRoll", creature.HitPointsRoll, ShortTextMaxLength),
            speeds,
            abilities,
            Bonuses("savingThrows", creature.SavingThrows, Abilities.IsValid, Strings.PackAbilityUnknownHint),
            Bonuses("skills", creature.Skills, _skills.ContainsKey, Strings.PackSkillUnknownHint),
            senses,
            OptionalInt($"{path}.passivePerception", creature.PassivePerception, 0, 40) ?? 10,
            OptionalText($"{path}.languages", creature.Languages, LongTextMaxLength),
            TextList($"{path}.damageVulnerabilities", creature.DamageVulnerabilities, 30, ShortTextMaxLength),
            TextList($"{path}.damageResistances", creature.DamageResistances, 30, ShortTextMaxLength),
            TextList($"{path}.damageImmunities", creature.DamageImmunities, 30, ShortTextMaxLength),
            TextList($"{path}.conditionImmunities", creature.ConditionImmunities, 30, ShortTextMaxLength),
            CreatureActions($"{path}.traits", creature.Traits).Select(a => new CreatureTraitDto(a.Name, a.Description, a.Save) { Usage = a.Usage, Localized = a.Localized }).ToList(),
            CreatureActions($"{path}.actions", creature.Actions),
            Paragraphs($"{path}.description", creature.Description) is { Count: > 0 } paragraphs ? RichText.Join(paragraphs) : null)
        {
            Type = type,
            Subtype = NullableText($"{path}.subtype", creature.Subtype, NameMaxLength),
            Reactions = CreatureActions($"{path}.reactions", creature.Reactions),
            LegendaryActions = CreatureActions($"{path}.legendaryActions", creature.LegendaryActions),
            CompanionOnly = creature.CompanionOnly ?? false,
            Source = _id,
        };
        var sameAs = CreatureSameAs($"{path}.sameAs", creature.SameAs);

        if (index is not null && type.Length > 0)
        {
            rows.Creatures.Add(CreatureCatalog.ToRow(dto, _id, Provenance(path, creature.Provenance), Localized(path, creature, creature.Localized), sameAs));
        }
    }

    private List<CreatureActionDto> CreatureActions(string path, List<PackCreatureActionJson?>? actions)
    {
        var result = new List<CreatureActionDto>();
        ForEach(path, actions, (actionPath, action) =>
        {
            var damage = new List<CreatureDamageDto>();
            ForEach($"{actionPath}.damage", action.Damage, (damagePath, entry) =>
                damage.Add(new CreatureDamageDto(RequiredText($"{damagePath}.dice", entry.Dice, 40).Replace(" ", string.Empty, StringComparison.Ordinal), NullableText($"{damagePath}.type", entry.Type, 40))));
            CreatureSaveDto? save = null;
            if (action.Save is { } saveJson)
            {
                var ability = saveJson.Ability?.Trim().ToLowerInvariant();
                if (ability is null || !Abilities.IsValid(ability))
                {
                    AddError($"{actionPath}.save.ability", Strings.PackAbilityUnknownHint);
                }

                if (RequiredInt($"{actionPath}.save.dc", saveJson.Dc, 1, 40) is { } dc && ability is not null && Abilities.IsValid(ability))
                {
                    save = new CreatureSaveDto(dc, ability);
                }
            }

            result.Add(new CreatureActionDto(
                RequiredText($"{actionPath}.name", action.Name, NameMaxLength),
                OptionalText($"{actionPath}.description", action.Description, ParagraphMaxLength, TextKind.Rich),
                OptionalInt($"{actionPath}.attackBonus", action.AttackBonus, -10, 30),
                damage,
                save,
                action.Multiattack ?? false)
            {
                Usage = CreatureUsage($"{actionPath}.usage", action.Usage),
                Localized = Nested(actionPath, action, action.Localized),
            });
        });
        return result;
    }
}
