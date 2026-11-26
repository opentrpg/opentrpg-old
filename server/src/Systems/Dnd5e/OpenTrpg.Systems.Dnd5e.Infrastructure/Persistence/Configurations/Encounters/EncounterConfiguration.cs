using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Configurations.Encounters;

internal sealed class EncounterConfiguration : IEntityTypeConfiguration<Dnd5eEncounter>
{
    public void Configure(EntityTypeBuilder<Dnd5eEncounter> builder)
    {
        builder.ToTable("Dnd5eEncounters");
        builder.HasKey(x => x.CampaignId);
        builder.Property(x => x.CampaignId).ValueGeneratedNever();
        builder.Property(x => x.UpdatedAt).IsRequired();
        builder.HasOne<Campaign>().WithOne().HasForeignKey<Dnd5eEncounter>(x => x.CampaignId).OnDelete(DeleteBehavior.Cascade);

        builder.HasMany(x => x.Combatants)
            .WithOne()
            .HasForeignKey(x => x.CampaignId)
            .IsRequired()
            .OnDelete(DeleteBehavior.Cascade);
        var navigation = builder.Metadata.FindNavigation(nameof(Dnd5eEncounter.Combatants))!;
        navigation.SetField("_combatants");
        navigation.SetPropertyAccessMode(PropertyAccessMode.Field);
    }
}

internal sealed class EncounterCombatantConfiguration : IEntityTypeConfiguration<EncounterCombatant>
{
    public void Configure(EntityTypeBuilder<EncounterCombatant> builder)
    {
        builder.ToTable("Dnd5eEncounterCombatants");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Kind).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(x => x.Attitude).HasConversion<string>().HasMaxLength(20).IsRequired();
        builder.Property(x => x.Name).HasMaxLength(EncounterCombatant.NameMaxLength).IsRequired();
        builder.Property(x => x.CreatureIndex).HasMaxLength(EncounterCombatant.CreatureIndexMaxLength);
        builder.Ignore(x => x.IsDown);
        builder.HasIndex(x => x.CampaignId);

        // A character or a picture that disappears takes its combatant or its picture with it.
        builder.HasOne<Character>().WithMany().HasForeignKey(x => x.CharacterId).IsRequired(false).OnDelete(DeleteBehavior.Cascade);
        builder.HasIndex(x => x.CharacterId);
        builder.HasOne<StoredFile>().WithMany().HasForeignKey(x => x.PortraitFileId).IsRequired(false).OnDelete(DeleteBehavior.SetNull);
        builder.HasIndex(x => x.PortraitFileId);
    }
}
