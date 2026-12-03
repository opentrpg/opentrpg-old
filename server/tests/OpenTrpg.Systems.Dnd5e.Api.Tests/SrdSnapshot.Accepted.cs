using System.Runtime.CompilerServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

internal static partial class SrdSnapshot
{
    private const string Conditions = "Modifier conditions are condition objects (armor, shield, attackWith, attackRange, grip, "
        + "otherWeapon, attackAbility combined with all/not) instead of the closed list of strings.";

    private const string AtWill = "The SRD invocations that cast a spell at will mark it atWill, so casting it spends no slot.";

    private static readonly Dictionary<string, string> AcceptedSampleFields = new(StringComparer.Ordinal)
    {
        ["ClassDefinition.MulticlassJson"] = Multiclassing,
        ["FeatureDefinition.ResourceJson"] = ClassResource,
        ["ClassDefinition.SpellPreparation"] = Spellcasting,
        ["ClassDefinition.SpellbookStartingSpells"] = Spellcasting,
        ["LevelChoiceRule.FilterJson"] = Spellcasting,
        ["ClassDefinition.PanelJson"] = Panel,
        ["SubclassDefinition.PanelJson"] = Panel,
        ["ClassDefinition.Color"] = ClassColor,
        ["OptionDefinition.ModifiersJson"] = Conditions,
        ["RaceDefinition.GrantsJson"] = ArmorStrength,
    };

    private static JsonNode? WithoutAccepted(string table, JsonNode? row)
    {
        if (row is not JsonObject o)
        {
            return row;
        }

        var copy = o.DeepClone().AsObject();
        foreach (var field in AcceptedSampleFields.Keys.Where(k => k.StartsWith($"{table}.", StringComparison.Ordinal)))
        {
            copy.Remove(field[(table.Length + 1)..]);
        }

        return copy;
    }

    private const string Monsters = "The base pack carries every SRD 5.1 monster (the 2014 monsters file of 5e-database) "
        + "instead of its 87 beasts: the 247 other monsters are new rows, and the 87 beasts stay identical.";

    private const string CreatureUsage = "The SRD creatures carry the usage of their traits and actions (recharge on a roll, uses per "
        + "day or per rest, B3.creature-usage); the capture predates the field, so only the added usage keys are left out.";

    private static readonly string[] CreatureActionLists = ["traits", "actions", "reactions", "legendaryActions"];

    private static readonly Dictionary<string, string> AcceptedCreatureEntryFields = new(StringComparer.Ordinal)
    {
        ["usage"] = CreatureUsage,
    };

    private static void WithoutAcceptedCreatureFields(JsonObject creature)
    {
        foreach (var entry in CreatureActionLists.SelectMany(list => creature[list] as JsonArray ?? []).OfType<JsonObject>())
        {
            foreach (var field in AcceptedCreatureEntryFields.Keys)
            {
                entry.Remove(field);
            }
        }
    }

    private static readonly HashSet<string> AcceptedAdditions = new(StringComparer.Ordinal)
    {
        "ConditionDefinition/concentration",
    };

    private static readonly Dictionary<string, (int Count, string Why)> AcceptedTableAdditions = new(StringComparer.Ordinal)
    {
        [nameof(CreatureDefinition)] = (247, Monsters),
    };

    private static int AcceptedAdditionCount(string table) =>
        AcceptedAdditions.Count(k => k.StartsWith($"{table}/", StringComparison.Ordinal))
        + (AcceptedTableAdditions.TryGetValue(table, out var accepted) ? accepted.Count : 0);

    private static bool IsAcceptedAddition(string table, string key) =>
        AcceptedAdditions.Contains($"{table}/{key}") || AcceptedTableAdditions.ContainsKey(table);
}
