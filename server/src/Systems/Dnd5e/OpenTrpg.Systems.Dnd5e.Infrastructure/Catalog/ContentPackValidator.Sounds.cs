using System.Security.Cryptography;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string Index)> _soundReferences = [];

    private readonly HashSet<string> _packSounds = new(StringComparer.Ordinal);

    private string? SoundReference(string path, string? value)
    {
        if (Reference(path, value) is not { } index)
        {
            return null;
        }

        _soundReferences.Add((path, index));
        return index;
    }

    private void Sounds(PackJson pack, ContentPackRows rows)
    {
        if (pack.Sounds is { Count: > SoundLimits.MaxSounds })
        {
            AddError("sounds", string.Format(Strings.PackSoundsTooMany, SoundLimits.MaxSounds));
            return;
        }

        var packAttribution = !string.IsNullOrWhiteSpace(pack.Attribution);
        ForEach("sounds", pack.Sounds, (path, sound) => Sound(path, sound, packAttribution, rows));
        var total = rows.Sounds.Sum(s => (long)s.Data.Length);
        if (total > SoundLimits.MaxTotalBytes)
        {
            AddError("sounds", string.Format(Strings.PackSoundsTotalTooBig, total, SoundLimits.MaxTotalBytes));
        }

        foreach (var (key, value) in pack.EventSounds ?? [])
        {
            var path = $"eventSounds.{key}";
            if (!EventSoundDefinition.Events.Contains(key))
            {
                AddError(path, string.Format(Strings.PackEventSoundUnknown, key, string.Join(", ", EventSoundDefinition.Events)));
            }
            else if (string.IsNullOrWhiteSpace(value))
            {
                AddError(path, Strings.PackRequiredField);
            }
            else if (SoundReference(path, value) is { } index)
            {
                rows.EventSounds.Add(new EventSoundDefinition { Source = _id, Event = key, SoundIndex = index });
            }
        }
    }

    private void Sound(string path, PackSoundJson sound, bool packAttribution, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "sounds", sound.Index);
        if (index is not null)
        {
            _packSounds.Add(index);
        }

        var name = RequiredText($"{path}.name", sound.Name, NameMaxLength);
        var format = RequiredText($"{path}.format", sound.Format, SoundDefinition.FormatMaxLength);
        if (format.Length > 0 && format != SoundDefinition.OpusFormat)
        {
            AddError($"{path}.format", Strings.PackSoundFormatUnsupported);
        }

        var attribution = NullableText($"{path}.attribution", sound.Attribution, LongTextMaxLength);
        if (attribution is null && !packAttribution)
        {
            AddError($"{path}.attribution", Strings.PackSoundAttributionRequired);
        }

        var declared = RequiredInt($"{path}.durationMs", sound.DurationMs, 1, SoundLimits.MaxDurationMs);
        var data = SoundData($"{path}.data", sound.Data);
        if (data is null)
        {
            return;
        }

        var info = OggOpus.Read(data);
        if (info.Problem != OggOpusProblem.None)
        {
            AddError($"{path}.data", info.Problem == OggOpusProblem.NotOgg ? Strings.PackSoundNotOgg : Strings.PackSoundNotOpus);
            return;
        }

        if (info.DurationMs > SoundLimits.MaxDurationMs)
        {
            AddError($"{path}.data", string.Format(Strings.PackSoundTooLong, info.DurationMs, SoundLimits.MaxDurationMs));
        }
        else if (declared is { } ms && Math.Abs(ms - info.DurationMs) > SoundLimits.DurationToleranceMs)
        {
            AddError($"{path}.durationMs", string.Format(Strings.PackSoundDurationMismatch, info.DurationMs));
        }

        if (index is not null)
        {
            rows.Sounds.Add(new SoundDefinition
            {
                Index = index,
                Name = name,
                LocalizedJson = Localized(path, sound, sound.Localized),
                Format = SoundDefinition.OpusFormat,
                DurationMs = info.DurationMs,
                Data = data,
                Sha256 = Convert.ToHexStringLower(SHA256.HashData(data)),
                Attribution = attribution,
                ProvenanceJson = Provenance(path, sound.Provenance),
                Source = _id,
            });
        }
    }

    private byte[]? SoundData(string path, string? base64)
    {
        if (string.IsNullOrWhiteSpace(base64))
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        var text = base64.Trim();
        if (text.Length / 4 * 3 > SoundLimits.MaxBytes + 3)
        {
            AddError(path, string.Format(Strings.PackSoundTooBig, text.Length / 4 * 3, SoundLimits.MaxBytes));
            return null;
        }

        var buffer = new byte[text.Length / 4 * 3 + 3];
        if (!Convert.TryFromBase64String(text, buffer, out var written))
        {
            AddError(path, Strings.PackSoundDataInvalid);
            return null;
        }

        if (written > SoundLimits.MaxBytes)
        {
            AddError(path, string.Format(Strings.PackSoundTooBig, written, SoundLimits.MaxBytes));
            return null;
        }

        return buffer[..written];
    }

    private void CheckSoundReferences()
    {
        if (_soundReferences.Count == 0)
        {
            return;
        }

        var known = _packSounds.Concat(_context.Sounds ?? new HashSet<string>()).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index) in _soundReferences.Where(r => !known.Contains(r.Index)))
        {
            AddError(path, string.Format(Strings.PackSoundUnknown, index));
        }
    }
}
