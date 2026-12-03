using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Files;

namespace OpenTrpg.Core.Application.Files;

public sealed record UploadFileCommand(Stream Content, string FileName, string? Kind, Guid? CampaignId, Guid? CharacterId, bool IsAdmin);

public sealed class UploadFileHandler(
    ICampaignAccess access,
    ICharacterRepository characters,
    IFileRepository files,
    IFileStorage storage,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<StoredFileDto> HandleAsync(Guid currentUserId, UploadFileCommand command, CancellationToken cancellationToken = default)
    {
        if (!EnumNames.TryParse<FileKind>(command.Kind, out var kind))
        {
            throw AppException.Validation("kind", string.Format(Strings.FileKindInvalid, EnumNames.Describe<FileKind>()));
        }

        var campaignId = await AuthorizeAsync(currentUserId, kind, command, cancellationToken);

        if (command.Content.Length > storage.MaxUploadBytes)
        {
            throw AppException.PayloadTooLarge(string.Format(Strings.FileTooLarge, FormatMegabytes(storage.MaxUploadBytes)));
        }

        if (command.Content.Length == 0)
        {
            throw AppException.Validation("file", Strings.FileEmpty);
        }

        var detected = FileContent.Detect(command.Content);
        var contentType = FileContent.ContentTypeFor(kind, detected)
            ?? throw AppException.Validation("file", FileContent.NotAllowedMessage(kind));

        ImageSize? size = null;
        if (contentType.StartsWith("image/", StringComparison.Ordinal))
        {
            size = ImageHeaderReader.Read(command.Content, detected!.Value)
                ?? throw AppException.Validation("file", Strings.FileImageInvalid);
        }

        var now = clock.UtcNow;
        var id = Guid.NewGuid();
        var saved = await storage.SaveAsync(id, FileContent.ExtensionFor(contentType), command.Content, now, cancellationToken);
        try
        {
            var file = StoredFile.Create(
                id,
                campaignId,
                currentUserId,
                CleanFileName(command.FileName, FileContent.ExtensionFor(contentType)),
                contentType,
                saved.SizeBytes,
                saved.Sha256,
                kind,
                saved.StoragePath,
                size?.Width,
                size?.Height,
                now);
            files.Add(file);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            return StoredFileDto.From(file);
        }
        catch
        {
            await storage.DeleteAsync(saved.StoragePath, CancellationToken.None);
            throw;
        }
    }

    private async Task<Guid?> AuthorizeAsync(Guid currentUserId, FileKind kind, UploadFileCommand command, CancellationToken cancellationToken)
    {
        switch (kind)
        {
            case FileKind.MapImage:
            case FileKind.LoreAttachment:
                var campaignId = command.CampaignId ?? throw AppException.Validation("campaignId", Strings.FileCampaignRequired);
                await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
                return campaignId;

            case FileKind.Portrait when command.CharacterId is null:
                var portraitCampaignId = command.CampaignId ?? throw AppException.Validation("characterId", Strings.FilePortraitTargetRequired);
                await access.RequireAsync(portraitCampaignId, currentUserId, CampaignRole.DM, cancellationToken);
                return portraitCampaignId;

            case FileKind.Portrait:
                var characterId = command.CharacterId!.Value;
                var character = await characters.GetOwnershipAsync(characterId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
                var role = await access.GetRoleAsync(character.CampaignId, currentUserId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
                if (command.CampaignId is { } declared && declared != character.CampaignId)
                {
                    throw AppException.Validation("campaignId", Strings.FileCharacterNotInCampaign);
                }

                if (!role.IsAtLeast(CampaignRole.DM) && character.OwnerUserId != currentUserId)
                {
                    throw AppException.Forbidden(Strings.CharacterPortraitOwnerOrDmOnly);
                }

                return character.CampaignId;

            default:
                return command.IsAdmin ? null : throw AppException.Forbidden(Strings.FileUploadAdminOnly);
        }
    }

    private static string FormatMegabytes(long bytes) => (bytes / (1024d * 1024d)).ToString("0.##", System.Globalization.CultureInfo.InvariantCulture);

    private static string CleanFileName(string? fileName, string extension)
    {
        var name = (fileName ?? string.Empty).Replace('\\', '/');
        name = name[(name.LastIndexOf('/') + 1)..];
        name = new string(name.Where(c => !char.IsControl(c)).ToArray()).Trim();
        if (name.Length > StoredFile.FileNameMaxLength)
        {
            name = name[^StoredFile.FileNameMaxLength..];
        }

        return name.Length == 0 ? Strings.FileDefaultName + extension : name;
    }
}
