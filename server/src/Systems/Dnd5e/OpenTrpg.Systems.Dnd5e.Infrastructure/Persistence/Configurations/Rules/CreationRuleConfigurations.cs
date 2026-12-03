using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Persistence.Configurations.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Configurations.Rules;

internal sealed class AbilityScoreMethodConfiguration : IEntityTypeConfiguration<AbilityScoreMethodDefinition>
{
    public void Configure(EntityTypeBuilder<AbilityScoreMethodDefinition> builder)
    {
        builder.ToTable("CatalogAbilityScoreMethods");
        builder.Property(x => x.LocalizedJson).IsRequired().HasDefaultValue(LocalizedText.Empty);
        builder.HasKey(x => x.Index);
        builder.Property(x => x.Index).HasMaxLength(CatalogColumns.IndexMaxLength);
        builder.Property(x => x.Kind).HasMaxLength(CatalogColumns.IndexMaxLength).IsRequired();
        builder.Property(x => x.Name).HasMaxLength(CatalogColumns.NameMaxLength).IsRequired();
        builder.Property(x => x.Description).HasJsonListConversion();
        builder.Property(x => x.DataJson).IsRequired();
        builder.Property(x => x.Source).HasMaxLength(CatalogSources.MaxLength).IsRequired();
        builder.HasIndex(x => x.Source);
        builder.Ignore(x => x.Data);
    }
}

internal sealed class HitPointModeConfiguration : IEntityTypeConfiguration<HitPointModeDefinition>
{
    public void Configure(EntityTypeBuilder<HitPointModeDefinition> builder)
    {
        builder.ToTable("CatalogHitPointModes");
        builder.Property(x => x.LocalizedJson).IsRequired().HasDefaultValue(LocalizedText.Empty);
        builder.HasKey(x => x.Index);
        builder.Property(x => x.Index).HasMaxLength(CatalogColumns.IndexMaxLength);
        builder.Property(x => x.Kind).HasMaxLength(CatalogColumns.IndexMaxLength).IsRequired();
        builder.Property(x => x.Name).HasMaxLength(CatalogColumns.NameMaxLength).IsRequired();
        builder.Property(x => x.Source).HasMaxLength(CatalogSources.MaxLength).IsRequired();
        builder.HasIndex(x => x.Source);
    }
}

internal sealed class NpcNameTableConfiguration : IEntityTypeConfiguration<NpcNameTable>
{
    public void Configure(EntityTypeBuilder<NpcNameTable> builder)
    {
        builder.ToTable("CatalogNpcNameTables");
        builder.HasKey(x => x.Index);
        builder.Property(x => x.Index).HasMaxLength(CatalogColumns.IndexMaxLength);
        builder.Property(x => x.Races).HasJsonListConversion();
        builder.Property(x => x.Starts).HasJsonListConversion();
        builder.Property(x => x.Middles).HasJsonListConversion();
        builder.Property(x => x.Ends).HasJsonListConversion();
        builder.Property(x => x.Families).HasJsonListConversion();
        builder.Property(x => x.Source).HasMaxLength(CatalogSources.MaxLength).IsRequired();
        builder.HasIndex(x => x.Source);
    }
}
