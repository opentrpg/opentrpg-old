using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, TriggerEffectKind Kind, string Key)> _triggerReferences = [];

    private string? Triggers(string path, List<PackTriggerJson?>? triggers)
    {
        if (triggers is null)
        {
            return null;
        }

        if (triggers.Count > TriggerRule.MaxTriggers)
        {
            AddError(path, string.Format(Strings.PackTriggersTooMany, TriggerRule.MaxTriggers));
            return null;
        }

        var rules = new List<TriggerRule>();
        ForEach(path, triggers, (triggerPath, trigger) =>
        {
            if (trigger.When is null)
            {
                AddError($"{triggerPath}.when", Strings.PackRequiredField);
            }
            else if (ConditionOf($"{triggerPath}.when", trigger.When, ConditionUse.Trigger, out var when) && when is not null)
            {
                if (new TriggerRule(when, []).Split() is null)
                {
                    AddError($"{triggerPath}.when", string.Format(Strings.PackTriggerNeedsEvent, string.Join(", ", ConditionAtoms.EventKeys)));
                }
                else if (TriggerEffects($"{triggerPath}.effects", trigger.Effects) is { } effects)
                {
                    rules.Add(new TriggerRule(when, effects));
                }
            }
        });
        return rules.Count == 0 ? null : TriggerRule.ToJson(rules);
    }

    private List<TriggerEffectRule>? TriggerEffects(string path, List<PackTriggerEffectJson?>? effects)
    {
        if (effects is not { Count: >= TriggerRule.MinEffects and <= TriggerRule.MaxEffects })
        {
            AddError(path, string.Format(Strings.PackTriggerEffectsCount, TriggerRule.MinEffects, TriggerRule.MaxEffects));
            return null;
        }

        var result = new List<TriggerEffectRule>();
        var valid = true;
        ForEach(path, effects, (effectPath, effect) =>
        {
            if (!EnumNames.TryParse<TriggerEffectKind>(effect.Kind?.Trim() ?? string.Empty, out var kind))
            {
                AddError($"{effectPath}.kind", string.Format(Strings.PackTriggerEffectKindUnknown, string.Join(", ", Enum.GetNames<TriggerEffectKind>())));
                valid = false;
                return;
            }

            var errors = Errors.Count;
            OnlyFor(effectPath, kind, TriggerEffectKind.ExtraDamage, "dice", effect.Dice);
            OnlyFor(effectPath, kind, TriggerEffectKind.RollTable, "table", effect.Table);
            OnlyFor(effectPath, kind, TriggerEffectKind.RollTable, "expr", effect.Expr);
            OnlyFor(effectPath, kind, TriggerEffectKind.RollTable, "compare", effect.Compare);
            OnlyFor(effectPath, kind, TriggerEffectKind.RestoreResource, "resource", effect.Resource);
            OnlyFor(effectPath, kind, TriggerEffectKind.RestoreResource, "amount", effect.Amount);
            var rule = kind switch
            {
                TriggerEffectKind.ExtraDamage => new TriggerEffectRule(kind, RequiredResourceExpression($"{effectPath}.dice", effect.Dice)),
                TriggerEffectKind.RollTable => RollTableEffect(effectPath, effect),
                TriggerEffectKind.RestoreResource => RestoreResourceEffect(effectPath, effect),
                _ => new TriggerEffectRule(kind),
            };
            valid &= Errors.Count == errors;
            result.Add(rule);
        });
        return valid && result.Count == effects.Count ? result : null;
    }

    private void OnlyFor(string path, TriggerEffectKind kind, TriggerEffectKind owner, string field, object? value)
    {
        if (kind != owner && value is not null)
        {
            AddError($"{path}.{field}", string.Format(Strings.PackTriggerFieldOnlyKind, owner, field));
        }
    }

    private string? RequiredResourceExpression(string path, string? value)
    {
        if (value is null)
        {
            AddError(path, Strings.PackRequiredField);
        }

        return ResourceExpression(path, value);
    }

    private TriggerEffectRule RollTableEffect(string path, PackTriggerEffectJson effect)
    {
        var table = RequiredReference($"{path}.table", effect.Table);
        if (table is not null)
        {
            _triggerReferences.Add(($"{path}.table", TriggerEffectKind.RollTable, table));
        }

        if (effect.Compare is not null && effect.Expr is null)
        {
            AddError($"{path}.compare", Strings.PackTriggerCompareNeedsExpr);
        }

        return new TriggerEffectRule(TriggerEffectKind.RollTable)
        {
            Table = table,
            Expr = ResourceExpression($"{path}.expr", effect.Expr),
            Compare = effect.Compare is { } compare
                ? new PanelCompare(
                    Closed($"{path}.compare.op", compare.Op, PanelEffectKinds.CompareOps, required: true) ?? "<=",
                    RequiredResourceExpression($"{path}.compare.value", compare.Value) ?? "0")
                : null,
        };
    }

    private TriggerEffectRule RestoreResourceEffect(string path, PackTriggerEffectJson effect)
    {
        var resource = RequiredReference($"{path}.resource", effect.Resource);
        if (resource is not null)
        {
            _triggerReferences.Add(($"{path}.resource", TriggerEffectKind.RestoreResource, resource));
        }

        return new TriggerEffectRule(TriggerEffectKind.RestoreResource)
        {
            Resource = resource,
            Amount = effect.Amount is null ? null : RequiredInt($"{path}.amount", effect.Amount, TriggerEffectRule.MinAmount, TriggerEffectRule.MaxAmount),
        };
    }

    private void CheckTriggerReferences(ContentPackRows rows)
    {
        if (_triggerReferences.Count == 0)
        {
            return;
        }

        var tables = rows.RollTables.Select(t => t.Key).Concat(_context.RollTableKeys ?? new HashSet<string>()).ToHashSet(StringComparer.Ordinal);
        var resources = rows.Options.Select(o => o.Resource)
            .Concat(rows.Features.Select(f => f.Resource))
            .Concat(rows.Traits.Select(t => t.Resource))
            .Concat(rows.Classes.SelectMany(c => c.Resources))
            .OfType<OptionResource>()
            .ToList();
        var known = resources.Select(r => r.Key).Concat((_context.ResourceKeys ?? []).Where(r => IsOtherSource(r.Source)).Select(r => r.Key)).ToHashSet(StringComparer.Ordinal);
        var restorable = resources.Where(r => r.PlayerRestore).Select(r => r.Key).Concat(_context.PlayerRestoreKeys ?? new HashSet<string>()).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, kind, key) in _triggerReferences)
        {
            var error = kind switch
            {
                TriggerEffectKind.RollTable when !tables.Contains(key) => string.Format(Strings.PackTriggerTableUnknown, key),
                TriggerEffectKind.RestoreResource when !known.Contains(key) =>
                    string.Format(Strings.PackResourceUnknown, key, string.Join(", ", known.Order(StringComparer.Ordinal))),
                TriggerEffectKind.RestoreResource when !restorable.Contains(key) => string.Format(Strings.PackTriggerResourceNotPlayerRestore, key),
                _ => null,
            };
            if (error is not null)
            {
                AddError(path, error);
            }
        }
    }
}
