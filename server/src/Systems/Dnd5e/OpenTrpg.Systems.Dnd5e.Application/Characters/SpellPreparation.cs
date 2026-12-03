using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record PreparationSpellDto(
    string Index,
    string Name,
    int Level,
    string School,
    string Category,
    bool Concentration,
    bool Ritual,
    string CastingTime,
    string Source)
{
    public static PreparationSpellDto From(SpellDefinition s) =>
        new(s.Index, s.Name, s.Level, s.School, s.Category.ToString(), s.IsConcentration, s.IsRitual, s.CastingTime, s.Source);
}

public sealed record SpellPreparationClassDto(
    string ClassIndex,
    string ClassName,
    int Max,
    int MaxSpellLevel,
    IReadOnlyList<PreparationSpellDto> AlwaysPrepared,
    IReadOnlyList<string> Prepared,
    IReadOnlyList<PreparationSpellDto> Candidates);

public sealed record SpellPreparationDto(
    bool Pending,
    string? Reason,
    bool CanKeep,
    string? KeepProblem,
    IReadOnlyList<SpellPreparationClassDto> Classes);

public sealed record PrepareSpellsRequest(IReadOnlyList<PrepareSpellsClassRequest>? Classes);

public sealed record PrepareSpellsClassRequest(string? ClassIndex, IReadOnlyList<string>? Spells);

public sealed class PrepareSpellsRequestValidator : AbstractValidator<PrepareSpellsRequest>
{
    public const int MaxClasses = 20;
    public const int MaxSpellsPerClass = 200;

    public PrepareSpellsRequestValidator()
    {
        RuleFor(x => x.Classes)
            .NotNull().WithMessage(_ => Strings.CharPrepClassesRequired)
            .Must(c => c is null || c.Count <= MaxClasses).WithMessage(_ => string.Format(Strings.CharPatchClassesTooMany, MaxClasses));
        RuleForEach(x => x.Classes)
            .Must(c => c is not null && !string.IsNullOrWhiteSpace(c.ClassIndex))
            .WithMessage(_ => Strings.CharPrepClassIndexRequired)
            .Must(c => c?.Spells is not null)
            .WithMessage(_ => Strings.CharPrepSpellListRequired)
            .Must(c => c?.Spells is null || (c.Spells.Count <= MaxSpellsPerClass && c.Spells.All(s => !string.IsNullOrWhiteSpace(s))))
            .WithMessage(_ => string.Format(Strings.CharPrepSpellsPerClassRange, MaxSpellsPerClass))
            .When(x => x.Classes is not null);
    }
}

public sealed record PreparationClass(
    SpellcastingValue Casting,
    string ClassName,
    IReadOnlyList<SpellDefinition> AlwaysPrepared,
    IReadOnlyList<string> Prepared,
    IReadOnlyList<SpellDefinition> Candidates)
{
    public string ClassIndex => Casting.ClassIndex;

    public int Max => Casting.PreparedMax ?? 0;

    public bool UsesSpellbook { get; init; }

    public bool IsCandidate(string spellIndex) => Candidates.Any(c => c.Index == spellIndex);

    public SpellPreparationClassDto ToDto() => new(
        ClassIndex,
        ClassName,
        Max,
        Casting.MaxSpellLevel,
        AlwaysPrepared.Select(PreparationSpellDto.From).ToList(),
        Prepared,
        Candidates.Select(PreparationSpellDto.From).ToList());
}

public sealed record PreparationPlan(CharacterSheet Sheet, IReadOnlyDictionary<string, SpellDefinition> Spells, IReadOnlyList<PreparationClass> Classes)
{
    public PreparationClass? Class(string classIndex) => Classes.FirstOrDefault(c => c.ClassIndex == classIndex);

    public string? KeepProblem()
    {
        foreach (var c in Classes)
        {
            if (c.Prepared.Count == 0)
            {
                if (c.Candidates.Count == 0)
                {
                    continue;
                }

                return string.Format(Strings.CharPrepNonePrepared, c.ClassName);
            }

            if (c.Prepared.Count > c.Max)
            {
                return string.Format(Strings.CharPrepOverMax, c.Max, c.ClassName, c.Prepared.Count);
            }

            if (c.Prepared.FirstOrDefault(p => !c.IsCandidate(p)) is { } invalid)
            {
                var name = Spells.GetValueOrDefault(invalid)?.Name ?? invalid;
                return string.Format(Strings.CharPrepNoLongerPreparable, name, c.ClassName);
            }
        }

        return null;
    }
}

public sealed class SpellPreparationPlanner(ICatalogRepository catalog, ICharacterSheetService sheets, IContentTextSource texts)
{
    public async Task<PreparationPlan> BuildAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(character);
        var sheet = await sheets.CalculateAsync(character, cancellationToken);
        var preparing = sheet.PreparingClasses;
        if (preparing.Count == 0)
        {
            return new PreparationPlan(sheet, new Dictionary<string, SpellDefinition>(StringComparer.Ordinal), []);
        }

        var spells = (await catalog.ListAllSpellsAsync(cancellationToken)).ToDictionary(s => s.Index, StringComparer.Ordinal);
        var definitions = (await catalog.ListClassesByIndexAsync(preparing.Select(p => p.ClassIndex).ToList(), cancellationToken))
            .ToDictionary(c => c.Index, StringComparer.Ordinal);
        var subclassIndexes = character.Classes.Select(c => c.SubclassIndex).OfType<string>().ToList();
        var subclasses = await catalog.ListSubclassesByIndexAsync(subclassIndexes, cancellationToken);
        var resolved = await texts.GetAsync(cancellationToken);

        var classes = preparing
            .Select(casting =>
            {
                var classIndex = casting.ClassIndex;
                var own = character.Spells.Where(s => s.ClassIndex == classIndex).ToList();
                var always = own.Where(s => s.AlwaysPrepared).Select(s => s.SpellIndex).ToHashSet(StringComparer.Ordinal);
                var subclassIndex = character.Classes.FirstOrDefault(c => c.ClassIndex == classIndex)?.SubclassIndex;
                var expanding = subclasses.FirstOrDefault(s => s.Index == subclassIndex);
                bool Leveled(string index, int max) => spells.GetValueOrDefault(index) is { Level: >= 1 } s && s.Level <= max;

                var usesSpellbook = definitions.GetValueOrDefault(classIndex)?.UsesSpellbook ?? false;
                var candidates = usesSpellbook
                    ? own.Where(s => !s.AlwaysPrepared && Leveled(s.SpellIndex, casting.MaxSpellLevel)).Select(s => spells[s.SpellIndex])
                    : spells.Values.Where(s => (s.ClassIndexes.Contains(classIndex) || expanding?.Expands(s) == true) && s.Level >= 1 && s.Level <= casting.MaxSpellLevel && !always.Contains(s.Index));

                return new PreparationClass(
                    casting,
                    definitions.GetValueOrDefault(classIndex) is { } definition ? SheetCatalog.NameOf(definition, resolved) : classIndex,
                    Sorted(always.Select(spells.GetValueOrDefault).OfType<SpellDefinition>().Where(s => s.Level >= 1)),
                    own.Where(s => !s.AlwaysPrepared && s.IsPrepared && Leveled(s.SpellIndex, int.MaxValue))
                        .Select(s => s.SpellIndex)
                        .Order(StringComparer.Ordinal)
                        .ToList(),
                    Sorted(candidates))
                {
                    UsesSpellbook = usesSpellbook,
                };
            })
            .ToList();

        return new PreparationPlan(sheet, spells, classes);
    }

    public async Task RequireInitialPreparationAsync(Dnd5eCharacter character, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var plan = await BuildAsync(character, cancellationToken);
        if (plan.Classes.Any(c => c.Prepared.Count == 0 && c.Candidates.Count > 0))
        {
            character.RequireSpellPreparation(SpellPreparationReason.Creation, now);
        }
    }

    private static List<SpellDefinition> Sorted(IEnumerable<SpellDefinition> spells) =>
        [.. spells.DistinctBy(s => s.Index).OrderBy(s => s.Level).ThenBy(s => s.Name, StringComparer.Ordinal).ThenBy(s => s.Index, StringComparer.Ordinal)];
}
