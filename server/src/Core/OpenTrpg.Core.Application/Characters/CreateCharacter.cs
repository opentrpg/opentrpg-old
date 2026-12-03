using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;

namespace OpenTrpg.Core.Application.Characters;

public sealed record CreateCharacterRequest
{
    public string Name { get; init; } = string.Empty;

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]
    public Optional<Guid?> OwnerUserId { get; init; }

    public int? HeightInches { get; init; }

    public int? WeightPounds { get; init; }
}

public sealed class CreateCharacterRequestValidator : AbstractValidator<CreateCharacterRequest>
{
    public CreateCharacterRequestValidator()
    {
        RuleFor(x => x.Name)
            .Must(n => !string.IsNullOrWhiteSpace(n)).WithMessage(_ => Strings.CharacterNameRequired)
            .Must(n => n is null || n.Trim().Length <= Character.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNameTooLong, Character.NameMaxLength));
        RuleFor(x => x.HeightInches).InclusiveBetween(Character.MinHeightInches, Character.MaxHeightInches)
            .WithMessage(_ => string.Format(Strings.CharacterHeightOutOfRange, Character.MinHeightInches, Character.MaxHeightInches))
            .When(x => x.HeightInches is not null);
        RuleFor(x => x.WeightPounds).InclusiveBetween(Character.MinWeightPounds, Character.MaxWeightPounds)
            .WithMessage(_ => string.Format(Strings.CharacterWeightOutOfRange, Character.MinWeightPounds, Character.MaxWeightPounds))
            .When(x => x.WeightPounds is not null);
    }
}

public sealed class CreateCharacterHandler(
    ICampaignAccess access,
    CharacterOwnerRules ownerRules,
    ICharacterRepository characters,
    CampaignSystems systems,
    CharacterViews views,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid campaignId, CreateCharacterRequest request, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);

        Guid? owner;
        if (!role.IsAtLeast(CampaignRole.DM))
        {
            if (request.OwnerUserId.IsSet && request.OwnerUserId.Value != currentUserId)
            {
                throw AppException.Forbidden(Strings.CharacterCreateForOthersDmOnly);
            }

            owner = currentUserId;
        }
        else
        {
            if (!request.OwnerUserId.IsSet || request.OwnerUserId.Value == currentUserId)
            {
                throw AppException.Validation("ownerUserId", Strings.CharacterDmHasNoOwnCharacters);
            }

            owner = request.OwnerUserId.Value;
            if (owner is { } ownerId)
            {
                await ownerRules.EnsurePlayerAsync(campaignId, ownerId, cancellationToken);
            }
        }

        var character = Character.Create(campaignId, owner, request.Name, clock.UtcNow);
        if (request.HeightInches is not null || request.WeightPounds is not null)
        {
            character.SetHeightAndWeight(request.HeightInches, request.WeightPounds, clock.UtcNow);
        }

        characters.Add(character);
        var reference = new CharacterRef(character);
        var system = await systems.ForCampaignAsync(campaignId, cancellationToken);
        await system.Creation.InitializeAsync(reference, null, cancellationToken);
        await unitOfWork.SaveChangesAsync(cancellationToken);

        return await views.BuildDetailAsync(reference, cancellationToken);
    }
}
