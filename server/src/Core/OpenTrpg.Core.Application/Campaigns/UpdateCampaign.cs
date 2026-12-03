using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;
using FluentValidation;

namespace OpenTrpg.Core.Application.Campaigns;

public sealed record UpdateCampaignRequest(string? Name, string? Description);

public sealed class UpdateCampaignRequestValidator : AbstractValidator<UpdateCampaignRequest>
{
    public UpdateCampaignRequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage(_ => Strings.NameCannotBeEmpty)
            .MaximumLength(Campaign.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.NameTooLong, Campaign.NameMaxLength))
            .When(x => x.Name is not null);
        RuleFor(x => x.Description)
            .MaximumLength(Campaign.DescriptionMaxLength)
            .WithMessage(_ => string.Format(Strings.DescriptionTooLong, Campaign.DescriptionMaxLength));
    }
}

public sealed class UpdateCampaignHandler(
    ICampaignAccess access,
    ICampaignRepository campaigns,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<CampaignDto> HandleAsync(Guid currentUserId, Guid campaignId, UpdateCampaignRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);

        var campaign = await campaigns.GetWithMembersAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        campaign.UpdateDetails(currentUserId, request.Name, request.Description, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);

        var members = await campaigns.ListMembersAsync(campaignId, cancellationToken);
        return CampaignDto.From(campaign, members, currentUserId);
    }
}
