using FluentValidation;

namespace OpenTrpg.Core.Application.Systems;

public sealed class ValidationContextSink<T>(ValidationContext<T> context) : IValidationSink
{
    public void Add(string field, string message) => context.AddFailure(field, message);
}
