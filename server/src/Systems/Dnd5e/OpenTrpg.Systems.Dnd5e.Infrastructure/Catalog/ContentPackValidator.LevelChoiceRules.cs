using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private sealed record ParsedLevelChoice(int? Level, string Key, string Name, LevelChoiceKind? Kind, string? SetId, int? Choose, string? FromJson, string? Filter, string Note, string? After, string? AlsoFromJson, ChoiceReplace? Replace, bool Cumulative);

    private ParsedLevelChoice ParseLevelChoice(string path, PackLevelChoiceJson rule, bool levelRequired, SubclassSpellcasting? spellcasting = null, IReadOnlyCollection<LevelChoiceKind>? allowedKinds = null)
    {
        int? level = null;
        if (levelRequired)
        {
            level = RequiredInt($"{path}.level", rule.Level, 1, 20);
        }
        else if (rule.Level is not null)
        {
            AddError($"{path}.level", Strings.PackOptionChoicesNoLevel);
        }

        var key = RequiredText($"{path}.key", rule.Key, LevelChoiceRule.KeyMaxLength);
        if (key.Length > 0 && !IndexPattern().IsMatch(key))
        {
            AddError($"{path}.key", Strings.PackKeyLowercaseChars);
            key = string.Empty;
        }

        var name = RequiredText($"{path}.name", rule.Name, NameMaxLength);
        LevelChoiceKind? kind = null;
        if (string.IsNullOrWhiteSpace(rule.Kind))
        {
            AddError($"{path}.kind", Strings.PackRequiredField);
        }
        else if (EnumNames.TryParse<LevelChoiceKind>(rule.Kind.Trim(), out var parsed)
                 && (parsed is not (LevelChoiceKind.SavingThrow or LevelChoiceKind.Weapon or LevelChoiceKind.Resistance) || allowedKinds is not null))
        {
            kind = parsed;
            if (allowedKinds is not null && !allowedKinds.Contains(parsed))
            {
                AddError($"{path}.kind", string.Format(Strings.PackAllowedHere, string.Join(", ", allowedKinds)));
                kind = null;
            }
        }
        else
        {
            var names = Enum.GetNames<LevelChoiceKind>().Where(n => allowedKinds is not null || n is not (nameof(LevelChoiceKind.SavingThrow) or nameof(LevelChoiceKind.Weapon) or nameof(LevelChoiceKind.Resistance)));
            AddError($"{path}.kind", string.Format(Strings.PackChoiceKindUnknown, string.Join(", ", names)));
        }

        var setId = NullableText($"{path}.setId", rule.SetId, IndexMaxLength);
        if (kind == LevelChoiceKind.OptionSet && setId is null)
        {
            AddError($"{path}.setId", Strings.PackRequiredInOptionSetChoices);
        }

        if (setId is not null && kind is not LevelChoiceKind.AsiOrFeat)
        {
            _setReferences.Add(($"{path}.setId", setId));
        }

        var from = new List<string>();
        ForEachText($"{path}.from", rule.From, (fromPath, value) =>
        {
            from.Add(value);

            if (setId is not null && kind is LevelChoiceKind.OptionSet or LevelChoiceKind.Custom)
            {
                _optionReferences.Add((fromPath, null, value));
            }
            else if (kind == LevelChoiceKind.SavingThrow && !Abilities.IsValid(value.ToLowerInvariant()))
            {
                AddError(fromPath, Strings.PackAbilityUnknownHint);
            }
            else if (kind == LevelChoiceKind.Resistance && !KnownDamageType(value.ToLowerInvariant()))
            {
                AddError(fromPath, string.Format(Strings.PackDamageTypeUnknown, string.Join(", ", DamageTypeIndexes)));
            }
            else if (kind == LevelChoiceKind.Tool)
            {
                ToolReference(fromPath, value);
            }
        });

        var alsoFrom = new List<string>();
        if (rule.AlsoFrom is not null && kind is not (LevelChoiceKind.AsiOrFeat or LevelChoiceKind.OptionSet))
        {
            AddError($"{path}.alsoFrom", Strings.PackOnlyAsiOrOptionSet);
        }
        else
        {
            ForEachText($"{path}.alsoFrom", rule.AlsoFrom, (alsoPath, value) =>
            {
                if (value == setId || (kind == LevelChoiceKind.AsiOrFeat && value == OptionSets.Feats))
                {
                    AddError(alsoPath, Strings.PackAlreadyChoiceSet);
                }
                else if (!alsoFrom.Contains(value))
                {
                    alsoFrom.Add(value);
                    _setReferences.Add((alsoPath, value));
                }
            });
        }

        var knownTable = kind switch
        {
            LevelChoiceKind.SpellsKnown => spellcasting?.SpellsKnown,
            LevelChoiceKind.CantripsKnown => spellcasting?.CantripsKnown,
            _ => null,
        };
        var choose = rule.Choose is null && knownTable is { Count: > 0 }
            ? 0
            : RequiredInt($"{path}.choose", rule.Choose, 0, 20);
        var filter = Filter($"{path}.filter", rule.Filter);
        var note = OptionalText($"{path}.note", rule.Note, LevelChoiceRule.NoteMaxLength, TextKind.Rich);
        string? after = null;
        if (rule.After is not null)
        {
            after = rule.After.Trim();
            if (after.Length == 0 || after.Length > LevelChoiceRule.KeyMaxLength || !IndexPattern().IsMatch(after))
            {
                AddError($"{path}.after", Strings.PackAfterMustBeSiblingKey);
                after = null;
            }
        }

        return new ParsedLevelChoice(
            level,
            key,
            name,
            kind,
            kind == LevelChoiceKind.AsiOrFeat ? null : setId,
            choose,
            rule.From is null ? null : LevelChoiceJson.Serialize(from),
            filter,
            note,
            after,
            alsoFrom.Count == 0 ? null : LevelChoiceJson.Serialize(alsoFrom),
            Replace($"{path}.replace", rule.Replace),
            rule.Cumulative ?? false);
    }
}
