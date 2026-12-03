using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CastSpellRequest(string? ClassIndex = null, int? Level = null, bool Ritual = false);

public sealed class CastSpellRequestValidator : AbstractValidator<CastSpellRequest>
{
    public CastSpellRequestValidator()
    {
        RuleFor(x => x.Level).InclusiveBetween(1, 9).When(x => x.Level is not null)
            .WithMessage(_ => Strings.CharCastLevelRange);
    }
}

public static class SpellCastCosts
{
    public const string Cantrip = "cantrip";

    public const string AtWill = "atWill";

    public const string Ritual = "ritual";

    public const string Use = "use";

    public const string Slot = "slot";

    public const string PactSlot = "pactSlot";

    public const string HitPoints = "hitPoints";
}

public sealed record SpellCastResultDto(CharacterDetailDto Character, string Cost, int? SlotLevel, int? UsesLeft, int? HitPointsLost);

public sealed class CastSpellHandler(CharacterTracker tracker, ICatalogRepository catalog, IDateTimeProvider clock)
{
    public async Task<SpellCastResultDto> HandleAsync(Guid currentUserId, Guid characterId, string spellIndex, CastSpellRequest? request, CancellationToken cancellationToken = default)
    {
        request ??= new CastSpellRequest();
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var entries = character.Spells.Where(s => s.SpellIndex == spellIndex).ToList();
        if (entries.Count == 0)
        {
            throw AppException.Validation("spellIndex", Strings.CharCastSpellNotOwned);
        }

        var definition = await catalog.GetSpellAsync(spellIndex, cancellationToken)
            ?? throw AppException.Validation("spellIndex", string.Format(Strings.CharSpellNotInCatalog, spellIndex));
        string ResourceKey(CharacterSpell s) => $"{s.ClassIndex}.{spellIndex}";
        CharacterResource? UsesOf(CharacterSpell s) =>
            character.Resources.FirstOrDefault(r => r.IsAuto && r.Key == ResourceKey(s));

        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var entry = request.ClassIndex is { } classIndex
            ? entries.FirstOrDefault(s => s.ClassIndex == classIndex)
                ?? throw AppException.Validation("classIndex", Strings.CharCastSpellNotOwnedForClass)
            : entries.FirstOrDefault(s => sheet.IsAtWill(s.ClassIndex, spellIndex))
                ?? entries.FirstOrDefault(s => UsesOf(s) is not null)
                ?? entries.FirstOrDefault(s => s.IsPrepared || s.AlwaysPrepared)
                ?? entries[0];
        var classDefinition = await catalog.GetClassAsync(entry.ClassIndex, cancellationToken);
        var spellName = (await tracker.TextsAsync(cancellationToken)).Name(definition.Source, definition.LocalizedJson, definition.Name);
        var prepared = entry.IsPrepared || entry.AlwaysPrepared || classDefinition?.PreparesSpells != true;
        var casting = sheet.Spellcasting.FirstOrDefault(s => s.ClassIndex == entry.ClassIndex);
        var now = clock.UtcNow;

        if (request.Ritual)
        {
            var ritual = classDefinition?.Spellcasting?.CastsAsRitual(spellIndex, definition.Ritual) ?? definition.Ritual;
            if (!ritual)
            {
                throw AppException.Validation("ritual", string.Format(Strings.CharCastNotRitual, spellName));
            }

            if (!prepared && definition.Level > 0 && classDefinition?.UsesSpellbook != true)
            {
                throw AppException.Validation("spellIndex", string.Format(Strings.CharCastRitualNotPrepared, spellName));
            }

            return await ResultAsync(SpellCastCosts.Ritual, definition.Level == 0 ? null : definition.Level);
        }

        if (definition.Level == 0)
        {
            return await ResultAsync(SpellCastCosts.Cantrip, null);
        }

        if (sheet.IsAtWill(entry.ClassIndex, spellIndex) && (request.Level ?? definition.Level) == definition.Level)
        {
            return await ResultAsync(SpellCastCosts.AtWill, null);
        }

        if (UsesOf(entry) is { } uses)
        {
            if (uses.Used >= uses.Max)
            {
                throw AppException.Validation("spellIndex", string.Format(Strings.CharCastNoUses, spellName));
            }

            character.SpendResource(uses.Id, 1, now);
            return await ResultAsync(SpellCastCosts.Use, definition.Level, usesLeft: uses.Max - uses.Used);
        }

        if (!prepared)
        {
            throw AppException.Validation("spellIndex", string.Format(Strings.CharCastNotPrepared, spellName));
        }

        var level = request.Level
            ?? (classDefinition?.IsPactCaster == true && sheet.PactMagic is { } pactMagic && pactMagic.SlotLevel >= definition.Level
                ? pactMagic.SlotLevel
                : definition.Level);
        if (level < definition.Level)
        {
            throw AppException.Validation("level", string.Format(Strings.CharCastLevelTooLow, spellName, definition.Level, level));
        }

        if (casting?.Progression == ClassSpellcastingInfo.RitualsOnly)
        {
            throw AppException.Validation("ritual", Strings.CharCastRitualOnly);
        }

        if (casting?.Progression == ClassSpellcastingInfo.HitPoints)
        {
            if (level > casting.MaxSpellLevel || level > casting.HitPointCost.Count)
            {
                throw AppException.Validation("level", string.Format(Strings.CharMaxSpellLevel, casting.MaxSpellLevel));
            }

            var resource = character.Resources.FirstOrDefault(r => r.IsAuto && r.Key == casting.UsesResource);
            var lost = character.CastWithHitPoints(casting.UsesResource!, resource?.Name ?? casting.UsesResource!, casting.HitPointCost[level - 1], now);
            return await ResultAsync(SpellCastCosts.HitPoints, level, hitPointsLost: lost);
        }

        if (character.SpellSlotsUsed(level) < sheet.SpellSlotMax(level))
        {
            character.SpendSpellSlot(level, 1, sheet.SpellSlotMax(level), now);
            return await ResultAsync(SpellCastCosts.Slot, level);
        }

        if (sheet.PactMagic is { } pact && pact.SlotLevel == level
            && character.SpellSlotsUsed(SpellSlotState.PactLevel) < pact.Slots)
        {
            character.SpendSpellSlot(SpellSlotState.PactLevel, 1, pact.Slots, now);
            return await ResultAsync(SpellCastCosts.PactSlot, level);
        }

        throw AppException.Validation("level", string.Format(Strings.CharCastNoSlots, level));

        async Task<SpellCastResultDto> ResultAsync(string cost, int? slotLevel, int? usesLeft = null, int? hitPointsLost = null) =>
            new(await tracker.SaveAsync(character, cancellationToken), cost, slotLevel, usesLeft, hitPointsLost);
    }
}
