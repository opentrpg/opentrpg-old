using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public sealed record Dnd5eEntryChange(bool? Attuned, Guid? ReplaceAttunedItemId)
{
    public const string AttunedKey = "attuned";
    public const string ReplaceAttunedItemIdKey = "replaceAttunedItemId";

    public bool ChangesAttunement => Attuned is not null || ReplaceAttunedItemId is not null;

    public static Dnd5eEntryChange Read(JsonObject system, IValidationSink errors)
    {
        bool? attuned = null;
        if (Find(system, AttunedKey) is { } attunedNode)
        {
            if (attunedNode is JsonValue value && value.GetValueKind() is JsonValueKind.True or JsonValueKind.False)
            {
                attuned = value.GetValue<bool>();
            }
            else
            {
                errors.Add("system." + AttunedKey, Strings.Dnd5eEntryAttunedInvalid);
            }
        }

        Guid? replace = null;
        if (Find(system, ReplaceAttunedItemIdKey) is { } replaceNode)
        {
            if (replaceNode is JsonValue value && value.TryGetValue<string>(out var text) && Guid.TryParse(text, out var id))
            {
                replace = id;
            }
            else
            {
                errors.Add("system." + ReplaceAttunedItemIdKey, Strings.Dnd5eEntryReplaceInvalid);
            }
        }

        return new Dnd5eEntryChange(attuned, replace);
    }

    public static Dnd5eEntryChange ReadChecked(JsonObject system)
    {
        var errors = new ErrorList();
        var change = Read(system, errors);
        return errors.Count == 0
            ? change
            : throw AppException.Validation(errors.GroupBy(e => e.Field).ToDictionary(g => g.Key, g => g.Select(e => e.Message).ToArray()));
    }

    private static JsonNode? Find(JsonObject system, string key) =>
        system.FirstOrDefault(p => string.Equals(p.Key, key, StringComparison.OrdinalIgnoreCase)).Value;

    private sealed class ErrorList : List<(string Field, string Message)>, IValidationSink
    {
        void IValidationSink.Add(string field, string message) => Add((field, message));
    }
}
