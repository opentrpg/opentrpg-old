using System.Globalization;
using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int PanelLabelMaxLength = 100;
    private const int PanelTextMaxLength = 500;
    private const int PanelMaxValues = 10;
    private const int PanelMaxEffects = 5;

    private string? Panel(string path, List<PackPanelRowJson?>? rows)
    {
        if (rows is null)
        {
            return null;
        }

        if (rows.Count > PanelRow.MaxRows)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, PanelRow.MaxRows));
            return null;
        }

        var result = new List<PanelRow>();
        var ids = new HashSet<string>(StringComparer.Ordinal);
        ForEach(path, rows, (rowPath, row) =>
        {
            if (PanelRowOf(rowPath, row) is not { } parsed)
            {
                return;
            }

            if (!ids.Add(parsed.Id))
            {
                AddError($"{rowPath}.id", string.Format(Strings.PackPanelIdDuplicate, parsed.Id));
                return;
            }

            result.Add(parsed);
        });

        return result.Count == 0 ? null : PanelRow.Serialize(result);
    }

    private PanelRow? PanelRowOf(string path, PackPanelRowJson row)
    {
        var id = Reference($"{path}.id", row.Id);
        if (id is null)
        {
            AddError($"{path}.id", Strings.PackRequiredField);
        }

        var kind = Closed($"{path}.kind", row.Kind, PanelKinds.All, required: true);
        var actionKind = Closed($"{path}.actionKind", row.ActionKind, PanelKinds.ActionKinds, required: false);
        var icon = Closed($"{path}.icon", row.Icon, PanelKinds.Icons, required: false);
        var minLevel = OptionalInt($"{path}.minLevel", row.MinLevel, 1, MaxLevels);
        var maxLevel = OptionalInt($"{path}.maxLevel", row.MaxLevel, minLevel ?? 1, MaxLevels);
        if (id is null || kind is null)
        {
            return null;
        }

        string[] allowed = kind switch
        {
            PanelKinds.Counter => ["resource"],
            PanelKinds.Pool => ["resource", "spend", "targets"],
            PanelKinds.Die => ["resource", "byLevel", "scale", "bonus", "crit"],
            PanelKinds.Action => ["label", "localizedLabel", "cost", "effects"],
            PanelKinds.Note => ["text", "localizedText", "values", "labels", "localizedLabels"],
            _ => ["source", "filter", "values", "labels", "localizedLabels"],
        };
        foreach (var (field, present) in PanelFields(row))
        {
            if (present && !allowed.Contains(field))
            {
                AddError($"{path}.{field}", string.Format(Strings.PackPanelFieldNotForKind, field, kind));
            }
        }

        var parsed = new PanelRow
        {
            Id = id,
            Kind = kind,
            Feature = Reference($"{path}.feature", row.Feature),
            MinLevel = minLevel,
            MaxLevel = maxLevel,
            ActionKind = actionKind,
            Icon = icon,
        };
        return kind switch
        {
            PanelKinds.Counter => parsed with { Resource = RequiredReference($"{path}.resource", row.Resource) },
            PanelKinds.Pool => parsed with
            {
                Resource = RequiredReference($"{path}.resource", row.Resource),
                Spend = PoolSpend($"{path}.spend", row.Spend),
                Targets = PanelTargets($"{path}.targets", row.Targets),
            },
            PanelKinds.Die => DieRow(path, row, parsed),
            PanelKinds.Action => parsed with
            {
                Label = RequiredText($"{path}.label", row.Label, PanelLabelMaxLength),
                LocalizedLabel = Localized($"{path}.localizedLabel", row.LocalizedLabel, PanelLabelMaxLength),
                Cost = PanelCostOf($"{path}.cost", row.Cost),
                Effects = row.Effects is null && row.Cost is not null ? null : PanelEffects($"{path}.effects", row.Effects),
            },
            PanelKinds.Note => WithLabels(path, row, parsed with
            {
                Text = RequiredText($"{path}.text", row.Text, PanelTextMaxLength),
                LocalizedText = Localized($"{path}.localizedText", row.LocalizedText, PanelTextMaxLength),
                Values = PanelValues($"{path}.values", row.Values),
            }),
            _ => ListRow(path, row, parsed),
        };
    }

    private PanelRow ListRow(string path, PackPanelRowJson row, PanelRow parsed)
    {
        var source = Closed($"{path}.source", row.Source, PanelKinds.ListSources, required: true);
        var values = PanelValues($"{path}.values", row.Values);
        if (source == PanelKinds.Beasts)
        {
            foreach (var name in PanelKinds.BeastValues.Where(n => values?.ContainsKey(n) != true))
            {
                AddError($"{path}.values.{name}", Strings.PackRequiredField);
            }
        }

        return WithLabels(path, row, parsed with { Source = source, Filter = Reference($"{path}.filter", row.Filter), Values = values });
    }

    private static IEnumerable<(string Field, bool Present)> PanelFields(PackPanelRowJson row) =>
    [
        ("resource", row.Resource is not null), ("spend", row.Spend is not null), ("targets", row.Targets is not null),
        ("byLevel", row.ByLevel is not null), ("scale", row.Scale is not null), ("bonus", row.Bonus is not null), ("crit", row.Crit is not null),
        ("label", row.Label is not null), ("localizedLabel", row.LocalizedLabel is not null), ("cost", row.Cost is not null),
        ("effects", row.Effects is not null), ("text", row.Text is not null), ("localizedText", row.LocalizedText is not null),
        ("values", row.Values is not null), ("source", row.Source is not null), ("filter", row.Filter is not null),
        ("labels", row.Labels is not null), ("localizedLabels", row.LocalizedLabels is not null),
    ];

    private PanelRow DieRow(string path, PackPanelRowJson row, PanelRow parsed)
    {
        if ((row.ByLevel is null) == (row.Resource is null))
        {
            AddError(path, string.Format(Strings.PackPanelOneOf, "byLevel, resource"));
        }

        var scale = Scale($"{path}.scale", row.Scale);
        if (row.Scale is not null && row.ByLevel is null)
        {
            AddError($"{path}.scale", Strings.PackScaleNeedsTable);
        }

        var dice = row.ByLevel is { } table
            ? LevelTable($"{path}.byLevel", table, (entryPath, value) => DieText(entryPath, value), scale)
            : null;
        return parsed with
        {
            Resource = Reference($"{path}.resource", row.Resource),
            ByLevel = dice?.ToDictionary(e => int.Parse(e.Key, CultureInfo.InvariantCulture), e => e.Value),
            Scale = dice is null ? null : scale,
            Bonus = Expression($"{path}.bonus", row.Bonus),
            Crit = row.Crit ?? false,
        };
    }
}
