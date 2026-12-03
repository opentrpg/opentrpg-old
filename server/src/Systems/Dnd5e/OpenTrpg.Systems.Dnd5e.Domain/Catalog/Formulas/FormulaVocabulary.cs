using System.Collections.Immutable;
using System.Text.RegularExpressions;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public sealed partial class FormulaVocabulary
{
    private readonly ImmutableDictionary<FormulaScope, ImmutableDictionary<string, Func<string, bool>?>> _scopes;
    private readonly ImmutableHashSet<string> _choiceKeys;

    private FormulaVocabulary(ImmutableDictionary<FormulaScope, ImmutableDictionary<string, Func<string, bool>?>> scopes, ImmutableHashSet<string> choiceKeys)
    {
        _scopes = scopes;
        _choiceKeys = choiceKeys;
    }

    public static FormulaVocabulary Empty { get; } = new(
        ImmutableDictionary<FormulaScope, ImmutableDictionary<string, Func<string, bool>?>>.Empty,
        ImmutableHashSet.Create<string>(StringComparer.Ordinal));

    public IEnumerable<FormulaScope> Scopes => _scopes.Keys;

    public FormulaVocabulary WithNames(FormulaScope scope, params string[] names) =>
        names.Aggregate(this, (vocabulary, name) => vocabulary.With(scope, name, null));

    public FormulaVocabulary WithKeyed(FormulaScope scope, string prefix, Func<string, bool>? isKey = null) =>
        With(scope, prefix, isKey ?? (key => KeyPattern().IsMatch(key)));

    public FormulaVocabulary WithChoiceKeys(IEnumerable<string> keys) => new(_scopes, _choiceKeys.Union(keys));

    public bool HasScope(FormulaScope scope) => _scopes.ContainsKey(scope);

    public bool Has(FormulaScope scope, string name) =>
        _scopes.TryGetValue(scope, out var names) && names.TryGetValue(name, out var key) && key is null;

    public bool HasPrefix(FormulaScope scope, string prefix) =>
        _scopes.TryGetValue(scope, out var names) && names.TryGetValue(prefix, out var key) && key is not null;

    public bool IsKey(FormulaScope scope, string prefix, string key) =>
        _scopes.TryGetValue(scope, out var names) && names.TryGetValue(prefix, out var isKey) && isKey is not null && isKey(key);

    public bool Knows(string name) => _scopes.Values.Any(names => names.ContainsKey(name));

    public bool IsChoice(string key) => _choiceKeys.Contains(key);

    private FormulaVocabulary With(FormulaScope scope, string name, Func<string, bool>? isKey)
    {
        var names = _scopes.GetValueOrDefault(scope) ?? ImmutableDictionary.Create<string, Func<string, bool>?>(StringComparer.Ordinal);
        return new(_scopes.SetItem(scope, names.SetItem(name, isKey)), _choiceKeys);
    }

    [GeneratedRegex("^[a-z0-9-]{1,40}$")]
    private static partial Regex KeyPattern();
}
