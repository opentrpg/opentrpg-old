using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Auth;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Domain.Users;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Setup;

public sealed record CreateInitialAdminRequest(string Email, string DisplayName, string Password);

public sealed class CreateInitialAdminRequestValidator : AbstractValidator<CreateInitialAdminRequest>
{
    public CreateInitialAdminRequestValidator()
    {
        RuleFor(x => x.Email)
            .NotEmpty().WithMessage(_ => Strings.SetupEmailRequired)
            .MaximumLength(User.EmailMaxLength).WithMessage(_ => Strings.SetupEmailTooLong)
            .EmailAddress().WithMessage(_ => Strings.SetupEmailInvalid);
        RuleFor(x => x.DisplayName)
            .NotEmpty().WithMessage(_ => Strings.SetupNameRequired)
            .MaximumLength(User.DisplayNameMaxLength)
            .WithMessage(_ => string.Format(Strings.SetupNameTooLong, User.DisplayNameMaxLength));
        RuleFor(x => x.Password)
            .NotEmpty().WithMessage(_ => Strings.SetupPasswordRequired)
            .MinimumLength(PasswordPolicy.MinLength)
            .WithMessage(_ => string.Format(Strings.SetupPasswordTooShort, PasswordPolicy.MinLength))
            .MaximumLength(PasswordPolicy.MaxLength)
            .WithMessage(_ => string.Format(Strings.SetupPasswordTooLong, PasswordPolicy.MaxLength));
    }
}

public sealed class CreateInitialAdminHandler(
    IUserRepository users,
    IPasswordHasher passwordHasher,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    IRequestLanguage language)
{
    private static readonly SemaphoreSlim Gate = new(1, 1);

    public async Task<UserDto> HandleAsync(CreateInitialAdminRequest request, CancellationToken cancellationToken = default)
    {
        await Gate.WaitAsync(cancellationToken);
        try
        {
            if (await users.AnyAsync(cancellationToken))
            {
                throw AppException.Conflict(Strings.SetupAlreadyConfigured);
            }

            var admin = User.Create(request.Email, request.DisplayName, UserRole.Admin, clock.UtcNow);
            admin.SetPasswordHash(passwordHasher.Hash(admin, request.Password));
            admin.SetPreferredLanguage(language.Current);
            users.Add(admin);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            return UserDto.From(admin);
        }
        finally
        {
            Gate.Release();
        }
    }
}
