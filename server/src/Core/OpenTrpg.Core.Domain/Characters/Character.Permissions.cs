using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed partial class Character : EntityBase
{
    public bool IsPlayerCharacter => OwnerUserId is not null;

    public bool IsListedFor(Guid viewerUserId, bool viewerIsDm) =>
        viewerIsDm || IsOwnedBy(viewerUserId) || (IsPlayerCharacter && Status == CharacterStatus.Active);

    public SheetEditMode ResolveSheetEdit(Guid actorUserId, bool actorIsDm)
    {
        if (actorIsDm)
        {
            return SheetEditMode.Direct;
        }

        if (!IsOwnedBy(actorUserId))
        {
            throw DomainException.Forbidden(Strings.CharacterOnlyOwnerOrDmCanEditSheet);
        }

        return Status == CharacterStatus.Draft ? SheetEditMode.Direct : SheetEditMode.RequiresApproval;
    }

    public void EnsureCanTrack(Guid actorUserId, bool actorIsDm)
    {
        if (!CanViewSheet(actorUserId, actorIsDm))
        {
            throw DomainException.Forbidden(Strings.CharacterOnlyOwnerOrDmCanChangeState);
        }
    }

    public void EnsureCanDelete(Guid actorUserId, bool actorIsDm)
    {
        if (actorIsDm)
        {
            return;
        }

        if (!IsOwnedBy(actorUserId))
        {
            throw DomainException.Forbidden(Strings.CharacterOnlyOwnerOrDmCanDelete);
        }

        if (Status != CharacterStatus.Draft)
        {
            throw DomainException.Forbidden(Strings.CharacterActiveOnlyDmCanDelete);
        }
    }

    public void EnsureCanSubmit(Guid actorUserId)
    {
        if (!IsOwnedBy(actorUserId))
        {
            throw DomainException.Forbidden(Strings.CharacterOnlyOwnerCanSubmit);
        }

        if (Status != CharacterStatus.Draft)
        {
            throw DomainException.Conflict(Strings.CharacterAlreadyActive);
        }
    }

    public void Activate(DateTimeOffset now)
    {
        if (Status != CharacterStatus.Draft)
        {
            throw DomainException.Conflict(Strings.CharacterAlreadyActive);
        }

        Status = CharacterStatus.Active;
        Touch(now);
    }
}
