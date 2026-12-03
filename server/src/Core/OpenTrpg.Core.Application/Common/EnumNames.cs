using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Common;

public static class EnumNames
{
    public static bool TryParse<T>(string? value, out T result)
        where T : struct, Enum
    {
        result = default;
        return value is not null
            && Enum.GetNames<T>().Contains(value, StringComparer.Ordinal)
            && Enum.TryParse(value, ignoreCase: false, out result);
    }

    public static bool IsValid<T>(string? value)
        where T : struct, Enum => TryParse<T>(value, out _);

    public static T Parse<T>(string value)
        where T : struct, Enum =>
        TryParse<T>(value, out var result) ? result : throw new ArgumentOutOfRangeException(nameof(value), value, null);

    public static string Describe<T>()
        where T : struct, Enum => Describe(Enum.GetNames<T>());

    public static string Describe(IEnumerable<string> values)
    {
        var names = values.Select(n => $"\"{n}\"").ToList();
        return names.Count == 1 ? names[0] : string.Format(Strings.EnumNamesLastSeparator, string.Join(", ", names.Take(names.Count - 1)), names[^1]);
    }
}
