using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private static readonly LevelChoiceKind[] FixedChoiceKinds =
        [LevelChoiceKind.Skill, LevelChoiceKind.Tool, LevelChoiceKind.Language, LevelChoiceKind.SavingThrow, LevelChoiceKind.Weapon, LevelChoiceKind.Resistance];

    private void OnlyInOptionChoices(string path, PackLevelChoiceJson rule)
    {
        if (rule.Fixed is not null)
        {
            AddError($"{path}.fixed", Strings.PackOnlyInOptionChoices);
        }

        if (rule.Label is not null)
        {
            AddError($"{path}.label", Strings.PackOnlyInOptionChoices);
        }

        if (rule.LinkedTo is not null)
        {
            AddError($"{path}.linkedTo", Strings.PackOnlyInOptionChoices);
        }
    }

    private List<string> OptionChoiceFixed(string path, List<string?>? values, LevelChoiceKind kind)
    {
        var result = new List<string>();
        if (values is null)
        {
            return result;
        }

        if (!FixedChoiceKinds.Contains(kind))
        {
            AddError(path, string.Format(Strings.PackFixedKinds, string.Join(", ", FixedChoiceKinds)));
            return result;
        }

        ForEachText(path, values, (itemPath, value) =>
        {
            var index = kind == LevelChoiceKind.Language ? value : value.ToLowerInvariant();
            var valid = kind switch
            {
                LevelChoiceKind.Skill => _skills.ContainsKey(index),
                LevelChoiceKind.SavingThrow => Abilities.IsValid(index),
                LevelChoiceKind.Resistance => KnownDamageType(index),
                _ => true,
            };
            if (!valid)
            {
                AddError(itemPath, kind switch
                {
                    LevelChoiceKind.Skill => string.Format(Strings.PackSkillUnknown, value),
                    LevelChoiceKind.SavingThrow => Strings.PackAbilityUnknownHint,
                    _ => string.Format(Strings.PackDamageTypeUnknown, string.Join(", ", DamageTypeIndexes)),
                });
                return;
            }

            if (kind == LevelChoiceKind.Tool)
            {
                ToolReference(itemPath, index);
            }

            if (result.Contains(index, StringComparer.Ordinal))
            {
                AddError(itemPath, Strings.PackAllowsDuplicate);
                return;
            }

            result.Add(index);
        });
        return result;
    }
}
