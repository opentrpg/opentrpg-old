namespace OpenTrpg.Core.Domain.Common;

public abstract class EntityBase
{
    public Guid Id { get; init; } = Guid.NewGuid();

    public DateTimeOffset CreatedAt { get; init; } = DateTimeOffset.UtcNow;
}
