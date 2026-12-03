using System.Collections.Concurrent;
using System.Reflection;
using System.Text.Json;

namespace OpenTrpg.Core.Domain.Catalog;

public enum TextFieldKind
{
    Line,
    Text,
    Paragraphs,
    Labels,
    Map,
}

[AttributeUsage(AttributeTargets.Property)]
public sealed class TextFieldAttribute(TextFieldKind kind, int maxLength) : Attribute
{
    public TextFieldKind Kind { get; } = kind;

    public int MaxLength { get; } = maxLength;
}

public sealed record ContentText(string Path, string Language, string Field, TextFieldKind Kind, int MaxLength, string Value);

public interface IContentTextWalker<in TElement>
{
    IEnumerable<ContentText> Walk(TElement element, string path, string language);
}

public sealed record TextFieldSpec(PropertyInfo Property, string Name, TextFieldKind Kind, int MaxLength)
{
    private static readonly ConcurrentDictionary<Type, IReadOnlyList<TextFieldSpec>> Cache = new();

    public static IReadOnlyList<TextFieldSpec> Of(Type texts) => Cache.GetOrAdd(texts, t => t.GetProperties()
        .Select(p => (Property: p, Field: p.GetCustomAttribute<TextFieldAttribute>()))
        .Where(x => x.Field is not null)
        .Select(x => new TextFieldSpec(x.Property, JsonNamingPolicy.CamelCase.ConvertName(x.Property.Name), x.Field!.Kind, x.Field.MaxLength))
        .ToList());
}
