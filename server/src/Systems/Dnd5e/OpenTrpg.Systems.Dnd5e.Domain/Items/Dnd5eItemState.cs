using System.Runtime.CompilerServices;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public static class Dnd5eItemState
{
    public const string AttunedKey = "attuned";

    public const string ActiveModeKey = ItemModes.ActiveKey;

    public const string InstalledInKey = "installedIn";

    private static readonly ConditionalWeakTable<CharacterItem, Parsed> Entries = [];

    extension(CharacterItem entry)
    {
        public bool Attuned
        {
            get
            {
                if (Entries.TryGetValue(entry, out var parsed) && ReferenceEquals(parsed.Json, entry.SystemStateJson))
                {
                    return parsed.Attuned;
                }

                var attuned = Parse(entry.SystemStateJson)[AttunedKey] is JsonValue value
                    && value.GetValueKind() == JsonValueKind.True;
                Entries.AddOrUpdate(entry, new Parsed(entry.SystemStateJson, attuned));
                return attuned;
            }
        }

        public string WithAttuned(bool attuned)
        {
            var state = Parse(entry.SystemStateJson);
            if (attuned)
            {
                state[AttunedKey] = true;
            }
            else
            {
                state.Remove(AttunedKey);
            }

            return state.ToJsonString();
        }

        public string? ActiveMode => ItemJson.Text(Parse(entry.SystemStateJson), ActiveModeKey);

        public string? InstalledIn => ItemJson.Text(Parse(entry.SystemStateJson), InstalledInKey);

        public string WithInstalledIn(string? entityName)
        {
            var state = Parse(entry.SystemStateJson);
            if (entityName is null)
            {
                state.Remove(InstalledInKey);
            }
            else
            {
                state[InstalledInKey] = entityName;
            }

            return state.ToJsonString();
        }

        public string WithActiveMode(string mode)
        {
            var state = Parse(entry.SystemStateJson);
            state[ActiveModeKey] = mode;
            return state.ToJsonString();
        }
    }

    private static JsonObject Parse(string json) => JsonNode.Parse(json) as JsonObject ?? [];

    private sealed record Parsed(string Json, bool Attuned);
}
