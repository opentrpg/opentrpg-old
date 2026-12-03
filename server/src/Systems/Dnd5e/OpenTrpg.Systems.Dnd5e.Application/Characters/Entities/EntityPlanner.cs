using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntityView(CharacterEntity Entity, EntityRule? Rule, int HitPointsMax, int? ArmorClass, int OwnerLevel, EntityVariables Variables);

public sealed class EntityPlanner(
    ICatalogRepository catalog,
    ICharacterEntityRepository entities,
    IDnd5eCharacterRepository characters,
    IServiceProvider services)
{
    public static AppException NoEntity() => AppException.NotFound(Strings.CharEntityNotFound);

    public async Task<IReadOnlyList<EntityGrant>> GrantsAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var classes = character.Classes.Select(c => c.ClassIndex).Distinct(StringComparer.Ordinal).ToList();
        var subclasses = character.Classes.Select(c => c.SubclassIndex).OfType<string>().Distinct(StringComparer.Ordinal).ToList();
        var features = await catalog.ListFeatureEffectsAsync(classes, subclasses, cancellationToken);
        var optionIndexes = ChoiceEffects.OptionIndexes(character).Distinct(StringComparer.Ordinal).ToList();
        var options = await catalog.ListOptionsByIndexAsync(optionIndexes, cancellationToken);
        var name = await OptionNameAsync(cancellationToken);
        return [.. EntityGrants.Find(character, features, options)
            .Select(g => g with { Rule = EntityUpgrades.Apply(g.Rule, EntityUpgrades.Collect(character, options, g.Rule.Key, name), []) })];
    }

    private async Task<Func<OptionDefinition, string>> OptionNameAsync(CancellationToken cancellationToken)
    {
        var texts = await services.GetRequiredService<IContentTextSource>().GetAsync(cancellationToken);
        return o => texts.Name(o.Source, o.LocalizedJson, o.Name);
    }

    public async Task<string> ShownNameAsync(CharacterEntity entity, EntityRule? rule, CancellationToken cancellationToken) =>
        rule is not null && entity.Name == rule.Name
            ? (await services.GetRequiredService<IContentTextSource>().GetAsync(cancellationToken)).Name(rule.TextSource, rule.Localized, rule.Name).Name
            : entity.Name;

    public async Task<string> ClassNameAsync(string classIndex, CancellationToken cancellationToken) =>
        await catalog.GetClassAsync(classIndex, cancellationToken) is { } definition
            ? SheetCatalog.NameOf(definition, await services.GetRequiredService<IContentTextSource>().GetAsync(cancellationToken))
            : classIndex;

    public async Task<EntityRule?> RuleAsync(CharacterEntity entity, CancellationToken cancellationToken, Dnd5eCharacter? owner = null)
    {
        var feature = (await catalog.ListFeaturesByIndexAsync([entity.SourceIndex], cancellationToken)).FirstOrDefault();
        var rule = feature?.Entity ?? (await catalog.ListOptionsByIndexAsync([entity.SourceIndex], cancellationToken)).FirstOrDefault()?.Entity;
        if (rule is null || rule.Key != entity.EntityKey)
        {
            return null;
        }

        owner ??= await characters.GetWithDetailsAsync(entity.CharacterId, cancellationToken);
        var options = owner is null ? [] : await catalog.ListOptionsByIndexAsync([.. ChoiceEffects.OptionIndexes(owner).Distinct(StringComparer.Ordinal)], cancellationToken);
        return EntityUpgrades.Apply(rule, owner is null ? [] : EntityUpgrades.Collect(owner, options, rule.Key, await OptionNameAsync(cancellationToken)), entity.TogglesOn);
    }

    public async Task<Dnd5eCharacter> OwnerAsync(CharacterEntity entity, CancellationToken cancellationToken) =>
        await characters.GetWithDetailsAsync(entity.CharacterId, cancellationToken) ?? throw NoEntity();

    public async Task<CharacterEntity> RequireOwnedAsync(Guid ownerId, Guid entityId, CancellationToken cancellationToken)
    {
        var entity = await entities.GetAsync(entityId, cancellationToken);
        return entity is not null && entity.CharacterId == ownerId ? entity : throw NoEntity();
    }

    public async Task<EntityView> ViewAsync(CharacterEntity entity, Dnd5eCharacter owner, CancellationToken cancellationToken, CharacterSheet? sheet = null)
    {
        var rule = await RuleAsync(entity, cancellationToken, owner);
        var level = await OwnerLevelAsync(entity, owner, cancellationToken);
        var sheets = services.GetRequiredService<ICharacterSheetService>();
        sheet ??= await sheets.CalculateAsync(owner, cancellationToken);
        var pilot = await PilotAsync(entity, owner, cancellationToken);
        var variables = Variables(owner, sheet, level, rule) with
        {
            Pilot = pilot is null ? null : Variables(pilot, pilot.Id == owner.Id ? sheet : await sheets.CalculateAsync(pilot, cancellationToken), pilot.TotalLevel, rule),
        };
        var max = entity.IsForm
            ? entity.FormHitPointsMax ?? entity.HitPointsCurrent
            : Math.Clamp(EntityFormulas.Evaluate(rule?.StatBlock.HitPoints, EntityFormulas.Vocabulary, variables) ?? entity.HitPointsCurrent, 0, CharacterEntity.MaxHitPoints);
        var armorClass = EntityFormulas.Evaluate(rule?.StatBlock.ArmorClass, EntityFormulas.Vocabulary, variables) + (rule?.ArmorClassParts.Sum(p => p.Value) ?? 0);
        return new EntityView(entity, rule, max, armorClass, level, variables);
    }

    public async Task<int> OwnerLevelAsync(CharacterEntity entity, Dnd5eCharacter owner, CancellationToken cancellationToken) =>
        (await GrantsAsync(owner, cancellationToken)).FirstOrDefault(g => g.SourceIndex == entity.SourceIndex)?.OwnerLevel ?? owner.TotalLevel;

    public async Task<Dnd5eCharacter?> PilotAsync(CharacterEntity entity, Dnd5eCharacter owner, CancellationToken cancellationToken)
    {
        var seat = (await entities.ListOccupantsAsync([entity.Id], cancellationToken)).FirstOrDefault(o => o.Role == SeatRole.Pilot);
        return seat is null ? null
            : seat.CharacterId == owner.Id ? owner
            : await characters.GetWithDetailsAsync(seat.CharacterId, cancellationToken);
    }

    public int MaxHitPoints(EntityRule rule, Dnd5eCharacter owner, CharacterSheet sheet, int level) =>
        Math.Clamp(EntityFormulas.Evaluate(rule.StatBlock.HitPoints, EntityFormulas.Vocabulary, Variables(owner, sheet, level, rule)) ?? 0, 0, CharacterEntity.MaxHitPoints);

    public static EntityVariables Variables(Dnd5eCharacter owner, CharacterSheet sheet, int level, EntityRule? rule) =>
        new(sheet.ProficiencyBonus, level, owner.TotalLevel, sheet.AbilityModifiers, sheet.Abilities.ToDictionary(a => a.Key, a => a.Value.Score))
        {
            ArmorClass = sheet.ArmorClass,
            HitPointsMax = sheet.HitPointsMax,
            Speeds = rule?.StatBlock.Speed ?? new Dictionary<string, int>(),
            SelfScores = rule?.StatBlock.Abilities ?? new Dictionary<string, int>(),
            AttacksPerAction = sheet.AttacksPerAction,
        };
}
