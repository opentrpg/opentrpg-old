using FluentValidation;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntitySlotAllowedDto(IReadOnlyList<string> Kinds, IReadOnlyList<string> Categories, string? Range);

public sealed record EntityInstalledItemDto(Guid ItemId, string Name, string? Enhancement, string? EnhancementName);

public sealed record EntitySlotDto(
    string Key,
    string Name,
    int Count,
    EntitySlotAllowedDto Allowed,
    string? WieldAs,
    bool Proficient,
    IReadOnlyList<string> ReloadLabels,
    IReadOnlyList<EntityInstalledItemDto> Items);

public sealed record EntitySlotLimitDto(string Range, int Max);

public sealed record EntityToggleDto(string Key, string Name, bool On, string? Size, bool BlocksEntering);

public sealed record EntityUpgradeResourceDto(string Key, string Name, int Used, int Max, string Recharge);

public sealed record EntityUpgradeDto(string Index, string Name, int Level, bool InstalledEnhancement, string? EnhancementText)
{
    public EntityUpgradeResourceDto? Resource { get; init; }
}

public sealed record EntityInstallRequest(Guid ItemId);

public sealed record EntityToggleRequest(bool On);

public sealed record EntityEnhancementRequest(string UpgradeIndex);

public sealed class EntityInstallRequestValidator : AbstractValidator<EntityInstallRequest>
{
    public EntityInstallRequestValidator() =>
        RuleFor(x => x.ItemId).NotEmpty().WithMessage(_ => Strings.CharEntityItemRequired);
}

public sealed class EntityEnhancementRequestValidator : AbstractValidator<EntityEnhancementRequest>
{
    public EntityEnhancementRequestValidator() =>
        RuleFor(x => x.UpgradeIndex).NotEmpty().MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => Strings.CharEntityUpgradeRequired);
}
