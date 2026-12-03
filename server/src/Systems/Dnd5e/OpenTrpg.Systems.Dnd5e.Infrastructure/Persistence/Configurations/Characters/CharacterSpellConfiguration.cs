using OpenTrpg.Core.Domain.Users;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Configurations.Characters;

internal sealed class CharacterSpellConfiguration : IEntityTypeConfiguration<CharacterSpell>
{
    public void Configure(EntityTypeBuilder<CharacterSpell> builder)
    {
        builder.ToTable("CharacterSpells");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.SpellIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength).IsRequired();
        builder.Property(x => x.ClassIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength).IsRequired();
        builder.HasIndex(x => new { x.CharacterId, x.SpellIndex, x.ClassIndex }).IsUnique();
    }
}

internal sealed class SpellSlotStateConfiguration : IEntityTypeConfiguration<SpellSlotState>
{
    public void Configure(EntityTypeBuilder<SpellSlotState> builder)
    {
        builder.ToTable("CharacterSpellSlots");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.HasIndex(x => new { x.CharacterId, x.Level }).IsUnique();
    }
}

internal sealed class CharacterResourceConfiguration : IEntityTypeConfiguration<CharacterResource>
{
    public void Configure(EntityTypeBuilder<CharacterResource> builder)
    {
        builder.ToTable("CharacterResources");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Key).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.Property(x => x.Name).HasMaxLength(CharacterResource.NameMaxLength).IsRequired();
        builder.Property(x => x.Recharge).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.Regain).HasMaxLength(ResourceRegain.TextMaxLength);
        builder.Ignore(x => x.Remaining);
        builder.Ignore(x => x.RollOnRest);
        builder.Ignore(x => x.Rolls);
        builder.Property(x => x.RollRest).HasConversion<string>().HasMaxLength(16);
        builder.Property(x => x.RollsJson).IsRequired().HasDefaultValue("[]");
        builder.HasIndex(x => x.CharacterId);
    }
}

internal sealed class CharacterOverrideConfiguration : IEntityTypeConfiguration<CharacterOverride>
{
    public void Configure(EntityTypeBuilder<CharacterOverride> builder)
    {
        builder.ToTable("CharacterOverrides");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Field).HasMaxLength(Dnd5eCharacter.IndexMaxLength + 32).IsRequired();
        builder.Property(x => x.Note).HasMaxLength(CharacterOverride.NoteMaxLength);
        builder.HasIndex(x => new { x.CharacterId, x.Field }).IsUnique();
    }
}
