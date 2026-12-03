using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Auth;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Users;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Users;

public sealed record UpdateUserRequest(string? DisplayName, string? Role, bool? IsActive);

public sealed class UpdateUserRequestValidator : AbstractValidator<UpdateUserRequest>
{
    public UpdateUserRequestValidator()
    {
        RuleFor(x => x.DisplayName)
            .NotEmpty().WithMessage(_ => Strings.UserNameEmpty)
            .MaximumLength(User.DisplayNameMaxLength)
            .WithMessage(_ => string.Format(Strings.UserNameTooLong, User.DisplayNameMaxLength))
            .When(x => x.DisplayName is not null);
        RuleFor(x => x.Role)
            .Must(UserRoles.IsValid).WithMessage(_ => Strings.UserRoleInvalid)
            .When(x => x.Role is not null);
    }
}

public sealed class UpdateUserHandler(IUserRepository users, AuthSessionIssuer sessions, IUnitOfWork unitOfWork, IRealtimeConnections realtime)
{
    public async Task<UserDto> HandleAsync(Guid currentUserId, Guid userId, UpdateUserRequest request, CancellationToken cancellationToken = default)
    {
        var user = await users.GetByIdAsync(userId, cancellationToken)
            ?? throw AppException.NotFound(Strings.UserNotFound);

        UserRole? newRole = UserRoles.TryParse(request.Role, out var parsed) ? parsed : null;

        if (user.Id == currentUserId)
        {
            if (newRole is not null && newRole != UserRole.Admin)
            {
                throw AppException.Validation("role", Strings.UserCannotRemoveOwnAdmin);
            }

            if (request.IsActive == false)
            {
                throw AppException.Validation("isActive", Strings.UserCannotDeactivateSelf);
            }
        }

        if (request.DisplayName is not null)
        {
            user.Rename(request.DisplayName);
        }

        if (newRole is not null)
        {
            user.ChangeRole(newRole.Value);
        }

        var deactivated = false;
        if (request.IsActive is { } isActive && isActive != user.IsActive)
        {
            user.SetActive(isActive);
            if (!isActive)
            {
                await sessions.RevokeAllAsync(user.Id, cancellationToken);
                deactivated = true;
            }
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        if (deactivated)
        {
            await realtime.AbortAllAsync(user.Id, cancellationToken);
        }

        return UserDto.From(user);
    }
}
