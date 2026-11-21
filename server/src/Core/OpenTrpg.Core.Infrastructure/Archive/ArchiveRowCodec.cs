using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using OpenTrpg.Core.Application.Archive;

namespace OpenTrpg.Core.Infrastructure.Archive;

/// <summary>
/// Writes an entity as a JSON row and reads it back, from the database model: every mapped property (owned types
/// as nested objects), in camelCase, with the value the model stores (after its configured conversions, so enums and
/// JSON lists travel as text). Shadow properties are skipped. Reading checks what the database would: required values,
/// maximum lengths, valid enum values and text without NUL characters; a failure is an invalid archive.
/// The values are set through the backing fields, without running domain logic: the caller rewrites ids and
/// references, and the archive tables decide which columns may travel.
/// </summary>
public sealed class ArchiveRowCodec(IModel model)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public IEntityType EntityType(Type clrType) =>
        model.FindEntityType(clrType) ?? throw new InvalidOperationException($"{clrType.Name} is not part of the database model.");

    /// <summary>The row of <paramref name="entity"/> without the properties in <paramref name="skip"/>.</summary>
    public JsonObject Write(object entity, IReadOnlySet<string>? skip = null) => Write(entity, EntityType(entity.GetType()), skip);

    /// <summary>Creates an entity of type <typeparamref name="T"/> (through its private constructor) from <paramref name="row"/>.</summary>
    public T Create<T>(JsonObject row, IReadOnlySet<string> skip, string table)
        where T : class
    {
        var entity = (T)Activator.CreateInstance(typeof(T), nonPublic: true)!;
        Read(entity, EntityType(typeof(T)), row, skip, table);
        return entity;
    }

    /// <summary>Sets a mapped property (by its CLR name) of <paramref name="entity"/>, bypassing the domain.</summary>
    public void Set(object entity, string propertyName, object? value) => Set(EntityType(entity.GetType()), entity, propertyName, value);

    /// <summary>Sets a property of an owned object (for example the overrides of an inventory entry).</summary>
    public void SetOwned(object owner, string navigationName, string propertyName, object? value)
    {
        var navigation = EntityType(owner.GetType()).FindNavigation(navigationName)
            ?? throw new InvalidOperationException($"{owner.GetType().Name} has no navigation {navigationName}.");
        var owned = navigation.GetGetter().GetClrValue(owner) ?? throw new InvalidOperationException($"{navigationName} is null.");
        Set(navigation.TargetEntityType, owned, propertyName, value);
    }

    public object? Get(object entity, string propertyName) =>
        (EntityType(entity.GetType()).FindProperty(propertyName) ?? throw new InvalidOperationException($"{entity.GetType().Name}.{propertyName} is not mapped."))
            .GetGetter().GetClrValue(entity);

    public object? GetOwned(object owner, string navigationName, string propertyName)
    {
        var navigation = EntityType(owner.GetType()).FindNavigation(navigationName)!;
        var owned = navigation.GetGetter().GetClrValue(owner);
        return owned is null ? null : navigation.TargetEntityType.FindProperty(propertyName)!.GetGetter().GetClrValue(owned);
    }

    /// <summary>Every CLR property of the type that the model maps (owned ones excluded): what a table must account for.</summary>
    public IEnumerable<IProperty> MappedProperties(Type clrType) => EntityType(clrType).GetProperties().Where(p => !p.IsShadowProperty());

    public static string JsonName(string propertyName) => JsonNamingPolicy.CamelCase.ConvertName(propertyName);

    private static JsonObject Write(object entity, IEntityType type, IReadOnlySet<string>? skip)
    {
        var row = new JsonObject();
        foreach (var property in type.GetProperties())
        {
            if (property.IsShadowProperty() || (skip?.Contains(property.Name) ?? false))
            {
                continue;
            }

            var value = property.GetGetter().GetClrValue(entity);
            var converter = ConverterOf(property);
            var stored = value is null || converter is null ? value : converter.ConvertToProvider(value);
            row[JsonName(property.Name)] = stored is null ? null : JsonSerializer.SerializeToNode(stored, converter?.ProviderClrType ?? property.ClrType, Json);
        }

        foreach (var navigation in type.GetNavigations().Where(n => n.TargetEntityType.IsOwned() && !n.IsCollection))
        {
            if (skip?.Contains(navigation.Name) ?? false)
            {
                continue;
            }

            var owned = navigation.GetGetter().GetClrValue(entity);
            row[JsonName(navigation.Name)] = owned is null ? null : Write(owned, navigation.TargetEntityType, null);
        }

        return row;
    }

    private static void Read(object entity, IEntityType type, JsonObject row, IReadOnlySet<string> skip, string table)
    {
        foreach (var property in type.GetProperties())
        {
            if (property.IsShadowProperty() || skip.Contains(property.Name) || !row.TryGetPropertyValue(JsonName(property.Name), out var node))
            {
                continue;
            }

            Set(type, entity, property.Name, Convert(property, node, table));
        }

        foreach (var navigation in type.GetNavigations().Where(n => n.TargetEntityType.IsOwned() && !n.IsCollection))
        {
            if (skip.Contains(navigation.Name) || row[JsonName(navigation.Name)] is not JsonObject ownedRow)
            {
                continue;
            }

            var owned = Activator.CreateInstance(navigation.TargetEntityType.ClrType, nonPublic: true)!;
            Read(owned, navigation.TargetEntityType, ownedRow, new HashSet<string>(), table);
            SetMember(navigation, entity, owned);
        }
    }

    /// <summary>The model value of a JSON value, with the checks the database would make.</summary>
    private static object? Convert(IProperty property, JsonNode? node, string table)
    {
        var converter = ConverterOf(property);
        var storedType = converter?.ProviderClrType ?? property.ClrType;
        object? stored;
        try
        {
            stored = node?.Deserialize(storedType, Json);
        }
        catch (Exception exception) when (exception is JsonException or FormatException or InvalidOperationException or NotSupportedException)
        {
            throw Invalid(table, property);
        }

        switch (stored)
        {
            case null when !property.IsNullable:
                throw Invalid(table, property);
            case string text when text.Contains('\0', StringComparison.Ordinal) || (property.GetMaxLength() is { } max && text.Length > max):
                throw Invalid(table, property);
            case DateTimeOffset date:
                // PostgreSQL stores instants: always in UTC.
                stored = date.ToUniversalTime();
                break;
        }

        if (stored is null || converter is null)
        {
            return stored;
        }

        object? value;
        try
        {
            value = converter.ConvertFromProvider(stored);
        }
        catch (Exception exception) when (exception is ArgumentException or FormatException or JsonException or InvalidOperationException or OverflowException)
        {
            throw Invalid(table, property);
        }

        return value is Enum && !Enum.IsDefined(value.GetType(), value) ? throw Invalid(table, property) : value;
    }

    /// <summary>
    /// The conversion the model configures for the property (<c>HasConversion</c>, with a converter or only a provider
    /// type such as <c>HasConversion&lt;string&gt;()</c> for enums), never the ones a database provider adds on its own:
    /// the archive must be the same whatever the database of the server.
    /// </summary>
    private static Microsoft.EntityFrameworkCore.Storage.ValueConversion.ValueConverter? ConverterOf(IProperty property) =>
        property.GetValueConverter() ?? (property.GetProviderClrType() is null ? null : property.GetTypeMapping().Converter);

    private static void Set(IEntityType type, object entity, string propertyName, object? value)
    {
        var property = type.FindProperty(propertyName) ?? throw new InvalidOperationException($"{type.ClrType.Name}.{propertyName} is not mapped.");
        SetMember(property, entity, value);
    }

    private static void SetMember(IPropertyBase member, object entity, object? value)
    {
        if (member.FieldInfo is { } field)
        {
            field.SetValue(entity, value);
        }
        else if (member.PropertyInfo is { } info)
        {
            info.SetValue(entity, value);
        }
        else
        {
            throw new InvalidOperationException($"{member.DeclaringType.ClrType.Name}.{member.Name} cannot be set.");
        }
    }

    private static Exception Invalid(string table, IPropertyBase property) =>
        CampaignArchiveErrors.Invalid($"El valor de «{JsonName(property.Name)}» en «{table}» no es válido.");
}
