using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using FluentValidation;

namespace OpenTrpg.Core.Application.Campaigns;

public sealed record CreateCampaignRequest(string Name, string? Description, string? SystemId = null);

public sealed class CreateCampaignRequestValidator : AbstractValidator<CreateCampaignRequest>
{
    public CreateCampaignRequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage(_ => Strings.CampaignNameRequired)
            .MaximumLength(Campaign.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.NameTooLong, Campaign.NameMaxLength));
        RuleFor(x => x.Description)
            .MaximumLength(Campaign.DescriptionMaxLength)
            .WithMessage(_ => string.Format(Strings.DescriptionTooLong, Campaign.DescriptionMaxLength));
        RuleFor(x => x.SystemId)
            .MaximumLength(Campaign.SystemIdMaxLength)
            .WithMessage(_ => string.Format(Strings.CampaignSystemIdTooLong, Campaign.SystemIdMaxLength));
    }
}

public sealed class CreateCampaignHandler(
    ICampaignRepository campaigns,
    IUserRepository users,
    ICampaignDefaults defaults,
    IGameSystemRegistry systems,
    IContentPackRepository packs,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<CampaignDto> HandleAsync(Guid currentUserId, CreateCampaignRequest request, CancellationToken cancellationToken = default)
    {
        var user = await users.GetByIdAsync(currentUserId, cancellationToken)
            ?? throw AppException.Unauthorized(Strings.AuthSessionInvalid);
        if (!user.IsActive)
        {
            throw AppException.Forbidden(Strings.AccountDisabled);
        }

        var system = request.SystemId is null
            ? systems.Default
            : systems.Find(request.SystemId) ?? throw UnknownSystem(request.SystemId);

        var campaign = Campaign.Create(request.Name, request.Description, user.Id, clock.UtcNow, defaults.TimeZoneId, system.Id);
        campaigns.Add(campaign);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        var installed = (await packs.ListBySystemAsync(system.Id, cancellationToken)).Select(p => p.Id).ToHashSet(StringComparer.Ordinal);
        var bundled = system.Info.BundledPacks.Where(installed.Contains).ToList();
        if (bundled.Count > 0)
        {
            await packs.ReplaceEnabledAsync(campaign.Id, bundled, user.Id, clock.UtcNow, cancellationToken);
            await unitOfWork.SaveChangesAsync(cancellationToken);
        }

        var owner = campaign.FindMember(user.Id)!;
        MemberDto[] members = [new(user.Id, user.DisplayName, user.Email, owner.Role.ToString(), owner.JoinedAt)];
        return CampaignDto.From(campaign, members, user.Id);
    }

    private static AppException UnknownSystem(string systemId) =>
        AppException.Validation("systemId", string.Format(Strings.CampaignUnknownSystem, systemId), "unknown-system");
}
