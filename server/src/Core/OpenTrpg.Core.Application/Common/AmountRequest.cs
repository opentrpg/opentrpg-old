using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Domain.Rules;

namespace OpenTrpg.Core.Application.Common;

public sealed record AmountRequest(int Amount = 1);

public sealed class AmountRequestValidator : AbstractValidator<AmountRequest>
{
    public const int MaxAmount = 999;

    public AmountRequestValidator()
    {
        RuleFor(x => x.Amount).InclusiveBetween(1, MaxAmount).WithMessage(_ => string.Format(Strings.AmountOutOfRange, MaxAmount));
    }
}
