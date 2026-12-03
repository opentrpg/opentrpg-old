using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using OpenTrpg.Core.Infrastructure.Persistence.Configurations.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Configurations.Catalog;

internal sealed class SoundDefinitionConfiguration : IEntityTypeConfiguration<SoundDefinition>
{
    public void Configure(EntityTypeBuilder<SoundDefinition> builder)
    {
        builder.ToTable("CatalogSounds");
        builder.HasKey(x => x.Index);
        builder.Property(x => x.Index).HasMaxLength(CatalogColumns.IndexMaxLength);
        builder.Property(x => x.Name).HasMaxLength(CatalogColumns.NameMaxLength).IsRequired();
        builder.Property(x => x.LocalizedJson).IsRequired().HasDefaultValue(LocalizedText.Empty);
        builder.Property(x => x.Format).HasMaxLength(SoundDefinition.FormatMaxLength).IsRequired();
        builder.Property(x => x.Data).IsRequired();
        builder.Property(x => x.Sha256).HasMaxLength(SoundDefinition.Sha256Length).IsRequired();
        builder.Property(x => x.Source).HasMaxLength(CatalogSources.MaxLength).IsRequired();
        builder.HasIndex(x => x.Source);
    }
}

internal sealed class EventSoundDefinitionConfiguration : IEntityTypeConfiguration<EventSoundDefinition>
{
    public void Configure(EntityTypeBuilder<EventSoundDefinition> builder)
    {
        builder.ToTable("CatalogEventSounds");
        builder.HasKey(x => new { x.Source, x.Event });
        builder.Property(x => x.Source).HasMaxLength(CatalogSources.MaxLength);
        builder.Property(x => x.Event).HasMaxLength(EventSoundDefinition.EventMaxLength);
        builder.Property(x => x.SoundIndex).HasMaxLength(CatalogColumns.IndexMaxLength).IsRequired();
    }
}
