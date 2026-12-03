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
    public static readonly JsonSerializerOptions Indented = new() { WriteIndented = true, Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping };

    private static readonly JsonSerializerOptions ValueOptions = new() { Converters = { new JsonStringEnumConverter() } };

    private static readonly HashSet<string> ItemColumnsLeftOut = ["Id", "CreatedAt", "UpdatedAt", "CampaignId", "SystemTags"];

    private static readonly HashSet<string> ColumnsLeftOut = [nameof(ClassDefinition.ProvenanceJson), nameof(FeatureDefinition.EntityJson), nameof(OptionDefinition.EntityUpgradeJson)];

    private static readonly Dictionary<string, Func<JsonObject, bool>> Samples = new(StringComparer.Ordinal)
    {
        [nameof(ClassDefinition)] = r => Is(r, "Index", "wizard"),
        [nameof(ClassLevel)] = r => Is(r, "ClassIndex", "wizard"),
        [nameof(FeatureDefinition)] = r => Is(r, "ClassIndex", "wizard"),
        [nameof(LevelChoiceRule)] = r => Is(r, "ClassIndex", "wizard"),
        [nameof(SubclassDefinition)] = r => Is(r, "Index", "evocation"),
        [nameof(SubclassLevel)] = r => Is(r, "SubclassIndex", "evocation"),
        [nameof(RaceDefinition)] = r => Is(r, "Index", "dwarf"),
        [nameof(SubraceDefinition)] = r => Is(r, "Index", "hill-dwarf"),
        [nameof(TraitDefinition)] = r => Contains(r, "RaceIndexes", "dwarf") || Contains(r, "SubraceIndexes", "hill-dwarf"),
        [nameof(SpellDefinition)] = r => Is(r, "Index", "fireball") || Is(r, "Index", "cure-wounds"),
        [nameof(ItemTemplate)] = r => Is(r, "Index", "cloak-of-protection") || Is(r, "Index", "longsword") || Is(r, "Index", "explorers-pack") || Is(r, "Index", "arrow"),
        [nameof(BackgroundDefinition)] = r => Is(r, "Index", "acolyte"),
        [nameof(CreatureDefinition)] = r => Is(r, "Index", "wolf"),
        [nameof(ConditionDefinition)] = r => Is(r, "Index", "poisoned"),
        [nameof(ReferenceEntry)] = r => Is(r, "Kind", ReferenceEntry.WeaponProperties) || Is(r, "Index", "dwarvish"),
        [nameof(OptionSetDefinition)] = r => Is(r, "SetId", "fighting-styles"),
        [nameof(OptionDefinition)] = r => Is(r, "SetId", "fighting-styles"),
        [nameof(EquipmentCategory)] = r => Is(r, "Index", "holy-symbols"),
        [nameof(SkillDefinition)] = r => Is(r, "Index", "perception"),
    };

    public static JsonObject Capture(AppDbContext db)
    {
        var counts = new JsonObject();
        var samples = new JsonObject();
        var digests = new JsonObject();
        var dump = new JsonObject();
        foreach (var entityType in db.Model.GetEntityTypes()
                     .Where(t => t.ClrType.Namespace == typeof(ClassDefinition).Namespace || t.ClrType == typeof(ItemTemplate))
                     .OrderBy(t => t.ClrType.Name, StringComparer.Ordinal))
        {
            var table = entityType.ClrType.Name;
            var rows = Rows(db, entityType);
            counts[table] = rows.Count;
            if (Samples.TryGetValue(table, out var sample))
            {
                samples[table] = new JsonArray(rows.Where(r => sample(r.Row)).Select(r => (JsonNode)r.Row.DeepClone()).ToArray());
            }

            var tableDigests = new JsonObject();
            foreach (var (key, row) in rows)
            {
                tableDigests[key] = Digest(row);
            }

            digests[table] = tableDigests;
            dump[table] = new JsonObject(rows.Select(r => KeyValuePair.Create(r.Key, Canonical(r.Row))));
        }

        if (Environment.GetEnvironmentVariable("SRD_SNAPSHOT_DUMP") is { Length: > 0 } dumpPath)
        {
            File.WriteAllText(dumpPath, dump.ToJsonString(Indented));
        }

        return new JsonObject { ["counts"] = counts, ["samples"] = samples, ["rows"] = digests };
    }

    public static List<string> Compare(JsonObject expected, JsonObject actual)
    {
        var differences = new List<string>();
        var expectedCounts = expected["counts"]!.AsObject();
        var actualCounts = actual["counts"]!.AsObject();
        foreach (var table in expectedCounts.Select(p => p.Key).Union(actualCounts.Select(p => p.Key)).Order(StringComparer.Ordinal))
        {
            var before = expectedCounts[table]?.GetValue<int>() + AcceptedAdditions.Count(k => k.StartsWith($"{table}/", StringComparison.Ordinal));
            var after = actualCounts[table]?.GetValue<int>();

            if (before is null && after == 0)
            {
                continue;
            }

            if (before != after)
            {
                differences.Add($"count {table}: {before?.ToString() ?? "-"} before, {after?.ToString() ?? "-"} now");
            }
        }

        var expectedSamples = expected["samples"]!.AsObject();
        var actualSamples = actual["samples"]!.AsObject();
        foreach (var (table, rows) in expectedSamples)
        {
            var before = rows!.AsArray().Select(r => Canonical(WithoutAccepted(table, r))?.ToJsonString()).ToList();
            var after = (actualSamples[table]?.AsArray() ?? []).Select(r => Canonical(WithoutAccepted(table, r))?.ToJsonString()).ToList();
            for (var i = 0; i < Math.Max(before.Count, after.Count); i++)
            {
                var b = i < before.Count ? before[i] : null;
                var a = i < after.Count ? after[i] : null;
                if (b != a)
                {
                    differences.Add($"sample {table}[{i}]:\n  before {b}\n  now    {a}");
                }
            }
        }

        var expectedRows = expected["rows"]!.AsObject();
        var actualRows = actual["rows"]!.AsObject();
        foreach (var (table, rows) in expectedRows)
        {
            var before = rows!.AsObject();
            var after = actualRows[table]?.AsObject() ?? [];
            foreach (var key in before.Select(p => p.Key).Union(after.Select(p => p.Key)).Order(StringComparer.Ordinal))
            {
                var b = before[key]?.GetValue<string>();
                var a = after[key]?.GetValue<string>();
                if (b != a
                    && !(AcceptedDifferences.TryGetValue($"{table}/{key}", out var accepted) && accepted.Before == b && accepted.Now == a)
                    && !(b is null && AcceptedAdditions.Contains($"{table}/{key}")))
                {
                    differences.Add($"row {table}/{key}: {(b is null ? "new" : a is null ? "missing" : "changed")}");
                }
            }
        }

        return differences;
    }
}
