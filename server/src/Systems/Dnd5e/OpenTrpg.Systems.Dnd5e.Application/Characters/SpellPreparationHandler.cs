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

public sealed class SpellPreparationHandler(
    Dnd5eCharacterLoader loader,
    SpellPreparationPlanner planner,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock,
    IContentTextSource texts)
{
    public static string NotNowMessage => Strings.CharPrepNotNow;

    public async Task<SpellPreparationDto> GetAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        EnsureCanView(loaded, currentUserId);
        var character = loaded.Character;
        var plan = await planner.BuildAsync(character, cancellationToken);
        var keepProblem = plan.Classes.Count == 0 ? Strings.CharPrepNoPreparation : plan.KeepProblem();
        return new SpellPreparationDto(
            character.SpellPreparationPending,
            character.SpellPreparationReason?.ToString(),
            keepProblem is null,
            keepProblem,
            plan.Classes.Select(c => c.ToDto()).ToList());
    }

    public async Task<CharacterDetailDto> PrepareAsync(Guid currentUserId, Guid characterId, PrepareSpellsRequest request, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        var character = await LoadForChangeAsync(currentUserId, characterId, cancellationToken);
        var resolved = await texts.GetAsync(cancellationToken);
        string Shown(SpellDefinition spell) => resolved.Name(spell.Source, spell.LocalizedJson, spell.Name);
        var plan = await planner.BuildAsync(character, cancellationToken);

        var selections = new List<(PreparationClass Class, List<string> Spells)>();
        foreach (var entry in request.Classes ?? [])
        {
            var classIndex = entry.ClassIndex!.Trim();
            var prepClass = plan.Class(classIndex)
                ?? throw AppException.Validation("classes", string.Format(Strings.CharPrepClassNotPreparing, classIndex));
            if (selections.Any(s => s.Class.ClassIndex == classIndex))
            {
                throw AppException.Validation("classes", string.Format(Strings.CharPrepClassRepeated, classIndex));
            }

            var chosen = new List<string>();
            foreach (var raw in entry.Spells ?? [])
            {
                var index = raw.Trim();
                if (chosen.Contains(index, StringComparer.Ordinal))
                {
                    throw AppException.Validation("classes", string.Format(Strings.CharPrepSpellRepeated, plan.Spells.GetValueOrDefault(index) is { } repeated ? Shown(repeated) : index));
                }

                var spell = plan.Spells.GetValueOrDefault(index)
                    ?? throw AppException.Validation("classes", string.Format(Strings.CharSpellNotInCatalog, index));
                if (spell.Level == 0)
                {
                    throw AppException.Validation("classes", string.Format(Strings.CharPrepCantripsNotPrepared, Shown(spell)));
                }

                if (prepClass.AlwaysPrepared.Any(a => a.Index == index))
                {
                    throw AppException.Validation("classes", string.Format(Strings.CharPrepAlwaysPrepared, Shown(spell)));
                }

                if (!prepClass.IsCandidate(index))
                {
                    throw AppException.Validation("classes", UsesSpellbookMessage(prepClass, spell, Shown(spell)));
                }

                chosen.Add(index);
            }

            if (chosen.Count > prepClass.Max)
            {
                throw AppException.Validation("classes", string.Format(Strings.CharPrepMaxForClass, prepClass.Max, prepClass.ClassName));
            }

            selections.Add((prepClass, chosen));
        }

        var now = clock.UtcNow;
        foreach (var (prepClass, spells) in selections)
        {
            character.SetPreparedSpells(
                prepClass.ClassIndex,
                spells,
                index => plan.Spells.GetValueOrDefault(index) is { Level: >= 1 },
                keepUnprepared: prepClass.UsesSpellbook,
                now);
        }

        character.CompleteSpellPreparation(now);
        return await SaveAsync(character, now, cancellationToken);
    }

    public async Task<CharacterDetailDto> KeepAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var character = await LoadForChangeAsync(currentUserId, characterId, cancellationToken);
        var plan = await planner.BuildAsync(character, cancellationToken);
        if (plan.KeepProblem() is { } problem)
        {
            throw AppException.Validation("classes", problem);
        }

        var now = clock.UtcNow;
        character.CompleteSpellPreparation(now);
        return await SaveAsync(character, now, cancellationToken);
    }

    private static string UsesSpellbookMessage(PreparationClass prepClass, SpellDefinition spell, string name) =>
        prepClass.UsesSpellbook
            ? string.Format(Strings.CharPrepNotInSpellbook, name)
            : spell.Level > prepClass.Casting.MaxSpellLevel
                ? string.Format(Strings.CharPrepNoSlotsYet, name, spell.Level, prepClass.ClassName)
                : string.Format(Strings.CharPrepNotOnClassList, name, prepClass.ClassName);

    private static void EnsureCanView(LoadedDnd5eCharacter loaded, Guid currentUserId)
    {
        if (!loaded.Character.CanViewSheet(currentUserId, loaded.IsDm))
        {
            throw AppException.Forbidden(Strings.CharPrepForbidden);
        }
    }

    private async Task<Dnd5eCharacter> LoadForChangeAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        EnsureCanView(loaded, currentUserId);
        var character = loaded.Character;
        if (!loaded.IsDm && character.Status == CharacterStatus.Active && !character.SpellPreparationPending)
        {
            throw AppException.Conflict(NotNowMessage);
        }

        return character;
    }

    private async Task<CharacterDetailDto> SaveAsync(Dnd5eCharacter character, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
        return await sheets.BuildDetailAsync(character, cancellationToken);
    }
}
