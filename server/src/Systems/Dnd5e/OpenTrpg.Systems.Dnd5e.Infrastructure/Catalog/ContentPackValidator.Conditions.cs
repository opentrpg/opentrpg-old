using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal enum ConditionUse
{
    Sheet,
    Attack,
    Spell,
    Trigger,
}

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, ConditionReference Reference)> _conditionReferences = [];

    private bool ConditionOf(string path, JsonElement? element, ConditionUse? use, out Condition? condition)
    {
        condition = null;
        if (element is not { ValueKind: not (JsonValueKind.Null or JsonValueKind.Undefined) } value)
        {
            return true;
        }

        if (use is not { } allowed)
        {
            AddError(path, Strings.PackModifierNoCondition);
            return false;
        }

        var parsed = ConditionParser.Parse(value, out var issues);
        foreach (var issue in issues)
        {
            AddError(path + issue.Path, IssueText(issue));
        }

        if (parsed is null)
        {
            return false;
        }

        var atoms = parsed.Atoms().Select(a => ConditionAtoms.TryGet(a.Atom!, out var atom) ? (Node: a, Atom: atom) : default).Where(a => a.Atom is not null).ToList();
        if (atoms.Any(a => !Allows(allowed, a.Atom.Scope)))
        {
            AddError(path, string.Format(Strings.PackConditionNotAllowedForKind, string.Join(", ", AllowedKeys(allowed))));
            return false;
        }

        foreach (var (node, atom) in atoms)
        {
            foreach (var reference in atom.References?.Invoke(node.Value) ?? [])
            {
                _conditionReferences.Add((path, reference));
            }
        }

        condition = parsed;
        return true;
    }

    private static bool Allows(ConditionUse use, ConditionScope scope) => scope switch
    {
        ConditionScope.Sheet => true,
        ConditionScope.Attack => use == ConditionUse.Attack,
        ConditionScope.Spell => use == ConditionUse.Spell,
        ConditionScope.TargetRoll or ConditionScope.SlotSpent => use == ConditionUse.Trigger,
        _ => false,
    };

    private static IEnumerable<string> AllowedKeys(ConditionUse use) =>
        Domain.Catalog.Condition.Combinators.Concat(ConditionAtoms.All.Where(a => Allows(use, a.Scope)).Select(a => a.Key));

    private static string IssueText(ConditionIssue issue) => issue.Kind switch
    {
        ConditionIssueKind.OneKey => Strings.PackConditionOneKey,
        ConditionIssueKind.Entries => string.Format(Strings.PackConditionEntries, Domain.Catalog.Condition.MinEntries, Domain.Catalog.Condition.MaxEntries),
        ConditionIssueKind.Depth => string.Format(Strings.PackConditionDepth, Domain.Catalog.Condition.MaxDepth),
        ConditionIssueKind.Size => string.Format(Strings.PackConditionSize, Domain.Catalog.Condition.MaxAtoms),
        ConditionIssueKind.Value when issue.Detail is { } detail => detail,
        _ => string.Format(Strings.PackConditionUnknown, string.Join(", ", Domain.Catalog.Condition.Combinators.Concat(ConditionAtoms.All.Select(a => a.Key)))),
    };

    private void CheckConditionReferences(ContentPackRows rows)
    {
        if (_conditionReferences.Count == 0)
        {
            return;
        }

        var states = PanelStates(rows.Classes.Select(c => c.PanelJson).Concat(rows.Subclasses.Select(s => s.PanelJson)))
            .Concat(_context.PanelStates ?? new HashSet<string>())
            .ToHashSet(StringComparer.Ordinal);
        var resources = rows.Options.Select(o => o.Resource?.Key)
            .Concat(rows.Features.Select(f => f.Resource?.Key))
            .Concat(rows.Traits.Select(t => t.Resource?.Key))
            .Concat(rows.Classes.SelectMany(c => c.Resources.Select(r => (string?)r.Key)))
            .OfType<string>()
            .Concat((_context.ResourceKeys ?? []).Where(r => IsOtherSource(r.Source)).Select(r => r.Key))
            .ToHashSet(StringComparer.Ordinal);
        var modes = ItemModeKeys(rows.Items.Select(i => i.Data.SystemJson)).Concat(_context.ItemModes ?? new HashSet<string>()).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, reference) in _conditionReferences)
        {
            var error = reference.Kind switch
            {
                ConditionReferenceKinds.State when !states.Contains(reference.Key) => string.Format(Strings.PackConditionStateUnknown, reference.Key),
                ConditionReferenceKinds.Condition when !Domain.Catalog.DamageTypes.Conditions.Contains(reference.Key, StringComparer.Ordinal)
                    && !_packConditions.Contains(reference.Key) && _context.Conditions?.Contains(reference.Key) != true
                    => string.Format(Strings.PackStateUnknown, string.Join(", ", Domain.Catalog.DamageTypes.Conditions)),
                ConditionReferenceKinds.Resource when !resources.Contains(reference.Key) =>
                    string.Format(Strings.PackResourceUnknown, reference.Key, string.Join(", ", resources.Order(StringComparer.Ordinal))),
                ConditionReferenceKinds.ItemMode when !modes.Contains(reference.Key) => string.Format(Strings.PackConditionItemModeUnknown, reference.Key),
                _ => null,
            };
            if (error is not null)
            {
                AddError(path, error);
            }
        }
    }

    internal static IEnumerable<string> ItemModeKeys(IEnumerable<string?> systems) =>
        systems
            .Where(json => json?.Contains($"\"{ItemModeSet.ModesKey}\"", StringComparison.Ordinal) == true)
            .Select(json => ItemModeSet.Of(JsonNode.Parse(json!) as JsonObject))
            .SelectMany(set => set?.Modes.Select(m => m.Key) ?? []);

    internal static IEnumerable<string> PanelStates(IEnumerable<string?> panels) =>
        panels
            .SelectMany(PanelRow.ParseAll)
            .SelectMany(r => r.Effects ?? [])
            .Where(e => e.Kind == PanelEffectKinds.State && e.Key is not null)
            .Select(e => e.Key!);
}
