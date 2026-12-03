using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private JsonObject TranslationNode(string path, Type model, JsonObject entry, TranslatedEntity entity, JsonNode? node)
    {
        var textsType = model.GetProperty(nameof(PackJson.Localized))?.PropertyType is { IsGenericType: true } localized ? localized.GetGenericArguments()[1] : null;
        var specs = textsType is null ? [] : TextFieldSpec.Of(textsType);
        var texts = new JsonObject();
        var children = new JsonObject();
        foreach (var (name, value) in entry)
        {
            var fieldPath = $"{path}.{name}";
            var child = model.GetProperty(char.ToUpperInvariant(name[0]) + name[1..]);
            if (specs.FirstOrDefault(s => s.Name == name) is { } spec)
            {
                if (TranslationText(fieldPath, spec, value, entity.Original(node, name)))
                {
                    texts[name] = value!.DeepClone();
                }
            }
            else if (child is not null && child.Name != nameof(PackJson.Localized) && IsPackModel(ItemType(child.PropertyType)))
            {
                if (TranslationChild(fieldPath, child.PropertyType, value, entity, entity.Child(node, name)) is { } patch)
                {
                    children[name] = patch;
                }
            }
            else
            {
                AddError(fieldPath, Strings.PackTranslationNotText);
            }
        }

        var result = new JsonObject();
        if (texts.Count > 0)
        {
            result[TranslatedEntity.Texts] = texts;
        }

        if (children.Count > 0)
        {
            result[TranslatedEntity.Children] = children;
        }

        return result;
    }

    private JsonObject? TranslationChild(string path, Type type, JsonNode? value, TranslatedEntity entity, JsonNode? stored)
    {
        if (value is not JsonObject entry)
        {
            AddError(path, Strings.PackTranslationExpectsObject);
            return null;
        }

        if (ItemType(type) == type)
        {
            return stored is JsonObject ? TranslationNode(path, type, entry, entity, stored) : Unknown(path);
        }

        if (stored is not JsonArray)
        {
            return Unknown(path);
        }

        var entries = new JsonObject();
        foreach (var (key, sub) in entry)
        {
            var keyPath = $"{path}.{key}";
            if (TranslatedEntity.Entry(stored, key) is not { } item)
            {
                Unknown(keyPath);
            }
            else if (sub is not JsonObject subEntry)
            {
                AddError(keyPath, Strings.PackTranslationExpectsObject);
            }
            else
            {
                entries[key] = TranslationNode(keyPath, ItemType(type), subEntry, entity, item);
            }
        }

        return new JsonObject { [TranslatedEntity.Entries] = entries };
    }

    private JsonObject? Unknown(string path)
    {
        AddError(path, Strings.PackTranslationUnknownKey);
        return null;
    }

    private static Type ItemType(Type type) =>
        type.IsGenericType && type.GetGenericTypeDefinition() == typeof(List<>) ? type.GetGenericArguments()[0] : type;

    private static bool IsPackModel(Type type) =>
        type.IsClass && type.Name.StartsWith("Pack", StringComparison.Ordinal) && type.Name.EndsWith("Json", StringComparison.Ordinal);
}
