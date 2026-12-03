using OpenTrpg.Core.Domain.Catalog;
using FluentValidation;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CounterResetDto(int? IdleRounds, IReadOnlyList<string> On);

public sealed record CounterThresholdDto(int At, int? Until, string? Label, bool Active);

public sealed record CounterDto(
    string Key,
    string Name,
    int Value,
    int? Max,
    IReadOnlyList<string> Sources,
    CounterResetDto Reset,
    IReadOnlyList<CounterThresholdDto> Thresholds)
{
    public string? OriginalName { get; init; }

    public static CounterDto From(SheetCounter counter, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(counter);
        ArgumentNullException.ThrowIfNull(texts);
        var source = counter.Rule?.TextSource;
        var name = texts.Name(source, counter.Rule?.Localized, counter.Name);
        var rows = counter.Rule?.Thresholds ?? [];
        return new CounterDto(
            counter.Key,
            name.Name,
            counter.Value,
            counter.Max,
            [.. counter.Sources.Select(s => s.ToString())],
            new CounterResetDto(counter.Reset.IdleRounds, [.. counter.Reset.On.Select(o => o.ToString())]),
            [.. counter.Thresholds.Select((t, i) => new CounterThresholdDto(
                t.At,
                t.Until,
                t.Label is null ? null : texts.For(source, i < rows.Count ? rows[i].Localized : null).Text("label", t.Label),
                t.Active))])
        {
            OriginalName = name.OriginalName,
        };
    }
}

public sealed record CounterValueRequest(int Value);

public sealed record CounterEventRequest(string On, int Amount);

public sealed class CounterEventRequestValidator : AbstractValidator<CounterEventRequest>
{
    public static IReadOnlyList<string> Events { get; } = [nameof(CounterEventKind.DamageDealt), nameof(CounterEventKind.DamagePrevented)];

    public CounterEventRequestValidator()
    {
        RuleFor(x => x.On).Must(o => Events.Contains(o, StringComparer.Ordinal))
            .WithMessage(_ => string.Format(Strings.CharCounterEventUnknown, string.Join(", ", Events)));
        RuleFor(x => x.Amount).InclusiveBetween(1, CounterRule.MaxValue)
            .WithMessage(_ => string.Format(Strings.CharCounterAmountRange, CounterRule.MaxValue));
    }
}
