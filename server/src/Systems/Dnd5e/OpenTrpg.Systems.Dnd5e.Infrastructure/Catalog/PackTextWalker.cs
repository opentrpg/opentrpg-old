using System.Collections;
using System.Collections.Concurrent;
using System.Reflection;
using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackTextWalker : IContentTextWalker<object>
{
    private const string LocalizedProperty = "Localized";

    private static readonly ConcurrentDictionary<Type, Shape> Shapes = new();

    public IEnumerable<ContentText> Walk(object element, string path, string language)
    {
        foreach (var (objectPath, node, localized, fields) in Objects(element, path))
        {
            foreach (var field in fields)
            {
                var original = node.GetType().GetProperty(field.Property.Name)?.GetValue(node);
                foreach (var text in Texts(Join(objectPath, field.Name), language, field, original))
                {
                    yield return text;
                }
            }

            foreach (var (code, texts) in localized)
            {
                foreach (var field in fields)
                {
                    foreach (var text in Texts(Join(objectPath, $"localized.{code}.{field.Name}"), code, field, field.Property.GetValue(texts)))
                    {
                        yield return text;
                    }
                }
            }
        }
    }

    public static IEnumerable<(string Path, object Node, IReadOnlyList<(string Language, object Texts)> Localized, IReadOnlyList<TextFieldSpec> Fields)> Objects(object node, string path)
    {
        var shape = Shapes.GetOrAdd(node.GetType(), ShapeOf);
        if (shape.Localized is { } property)
        {
            IReadOnlyList<(string, object)> localized = property.GetValue(node) is IDictionary dictionary
                ? dictionary.Keys.Cast<string>().Where(k => dictionary[k] is not null).Select(k => (k, dictionary[k]!)).ToList()
                : [];
            yield return (path, node, localized, shape.Fields);
        }

        foreach (var child in shape.Children)
        {
            var value = child.GetValue(node);
            var childPath = Join(path, JsonNamingPolicy.CamelCase.ConvertName(child.Name));
            var items = value is IList list ? list.Cast<object?>().Select((v, i) => (v, $"{childPath}[{i}]")) : [(value, childPath)];
            foreach (var (item, itemPath) in items)
            {
                if (item is null)
                {
                    continue;
                }

                foreach (var found in Objects(item, itemPath))
                {
                    yield return found;
                }
            }
        }
    }

    private static IEnumerable<ContentText> Texts(string path, string language, TextFieldSpec field, object? value)
    {
        if (value is string text)
        {
            yield return new ContentText(path, language, field.Name, field.Kind, field.MaxLength, text);
        }
        else if (value is IDictionary<string, string?> map)
        {
            foreach (var (key, entry) in map.Where(e => e.Value is not null))
            {
                yield return new ContentText($"{path}.{key}", language, field.Name, field.Kind, field.MaxLength, entry!);
            }
        }
        else if (value is IEnumerable<string?> list)
        {
            var i = 0;
            foreach (var entry in list)
            {
                if (entry is not null)
                {
                    yield return new ContentText($"{path}[{i}]", language, field.Name, field.Kind, field.MaxLength, entry);
                }

                i++;
            }
        }
    }

    private static string Join(string path, string name) => path.Length == 0 ? name : $"{path}.{name}";

    private static Shape ShapeOf(Type type)
    {
        var localized = type.GetProperty(LocalizedProperty);
        var textsType = localized?.PropertyType.GetGenericArguments() is [_, var t] ? t : null;
        var children = type.GetProperties()
            .Where(p => p.Name != LocalizedProperty && IsPackType(ElementType(p.PropertyType)))
            .ToList();
        return new Shape(localized, textsType is null ? [] : TextFieldSpec.Of(textsType), children);
    }

    private static Type ElementType(Type type) =>
        type.IsGenericType && type.GetGenericTypeDefinition() == typeof(List<>) ? type.GetGenericArguments()[0] : type;

    private static bool IsPackType(Type type) =>
        type.IsClass && type.Name.StartsWith("Pack", StringComparison.Ordinal) && type.Name.EndsWith("Json", StringComparison.Ordinal);

    private sealed record Shape(PropertyInfo? Localized, IReadOnlyList<TextFieldSpec> Fields, IReadOnlyList<PropertyInfo> Children);
}
