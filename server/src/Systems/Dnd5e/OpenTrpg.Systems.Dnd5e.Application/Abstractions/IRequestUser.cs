namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions;

public interface IRequestUser
{
    Guid? UserId { get; }
}

public sealed class NoRequestUser : IRequestUser
{
    public Guid? UserId => null;
}
