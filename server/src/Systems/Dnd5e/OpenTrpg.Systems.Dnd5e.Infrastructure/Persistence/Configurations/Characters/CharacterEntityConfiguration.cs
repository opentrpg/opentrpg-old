using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Configurations.Characters;

internal sealed class CharacterEntityConfiguration : IEntityTypeConfiguration<CharacterEntity>
{
    public void Configure(EntityTypeBuilder<CharacterEntity> builder)
    {
        builder.ToTable("CharacterEntities");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Kind).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.EntityKey).HasMaxLength(CharacterEntity.KeyMaxLength).IsRequired();
        builder.Property(x => x.SourceIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength).IsRequired();
        builder.Property(x => x.FormIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.Property(x => x.Name).HasMaxLength(CharacterEntity.NameMaxLength).IsRequired();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.Order).HasMaxLength(CharacterEntity.OrderMaxLength);
        builder.Property(x => x.CreatedAt).IsRequired();
        builder.Property(x => x.UpdatedAt).IsRequired();
        builder.Ignore(x => x.IsForm);
        builder.Property(x => x.InstalledJson).IsRequired();
        builder.Property(x => x.TogglesJson).IsRequired();
        builder.Ignore(x => x.Installed);
        builder.Ignore(x => x.TogglesOn);

        builder.HasOne<Dnd5eCharacter>().WithMany().HasForeignKey(x => x.CharacterId).OnDelete(DeleteBehavior.Cascade);
        builder.HasOne<Campaign>().WithMany().HasForeignKey(x => x.CampaignId).OnDelete(DeleteBehavior.Cascade);
        builder.HasIndex(x => x.CharacterId);
        builder.HasIndex(x => x.CampaignId);
    }
}

internal sealed class CharacterEntityOccupantConfiguration : IEntityTypeConfiguration<CharacterEntityOccupant>
{
    public void Configure(EntityTypeBuilder<CharacterEntityOccupant> builder)
    {
        builder.ToTable("CharacterEntityOccupants");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.SeatKey).HasMaxLength(CharacterEntity.KeyMaxLength).IsRequired();
        builder.Property(x => x.Role).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.AttackAbility).HasMaxLength(8);
        builder.Property(x => x.EnteredAt).IsRequired();
        builder.Property(x => x.CreatedAt).IsRequired();

        builder.HasOne<CharacterEntity>().WithMany().HasForeignKey(x => x.EntityId).OnDelete(DeleteBehavior.Cascade);
        builder.HasOne<Dnd5eCharacter>().WithMany().HasForeignKey(x => x.CharacterId).OnDelete(DeleteBehavior.Cascade);
        builder.HasIndex(x => x.CharacterId).IsUnique();
        builder.HasIndex(x => new { x.EntityId, x.SeatKey, x.SeatIndex }).IsUnique();
    }
}
