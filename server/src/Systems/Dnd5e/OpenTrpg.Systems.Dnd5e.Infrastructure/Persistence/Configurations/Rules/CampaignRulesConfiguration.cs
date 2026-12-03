using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Persistence.Configurations.Catalog;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Configurations.Rules;

internal sealed class CampaignRulesConfiguration : IEntityTypeConfiguration<Dnd5eCampaignRules>
{
    public void Configure(EntityTypeBuilder<Dnd5eCampaignRules> builder)
    {
        builder.ToTable("Dnd5eCampaignRules");
        builder.HasKey(x => x.CampaignId);
        builder.Property(x => x.CampaignId).ValueGeneratedNever();
        builder.Property(x => x.UpdatedAt).IsRequired();
        builder.Property(x => x.OptionalRulesJson).IsRequired();
        builder.Ignore(x => x.OptionalRules);
        builder.Ignore(x => x.HitPointModes);
        builder.HasOne<Campaign>().WithOne().HasForeignKey<Dnd5eCampaignRules>(x => x.CampaignId).OnDelete(DeleteBehavior.Cascade);
    }
}

internal sealed class OptionalRuleDefinitionConfiguration : IEntityTypeConfiguration<OptionalRuleDefinition>
{
    public void Configure(EntityTypeBuilder<OptionalRuleDefinition> builder)
    {
        builder.ToTable("CatalogOptionalRules");
        builder.Property(x => x.LocalizedJson).IsRequired().HasDefaultValue(LocalizedText.Empty);
        builder.HasKey(x => x.Index);
        builder.Property(x => x.Index).HasMaxLength(CatalogColumns.IndexMaxLength);
        builder.Property(x => x.Kind).HasMaxLength(CatalogColumns.IndexMaxLength).IsRequired();
        builder.Property(x => x.Name).HasMaxLength(CatalogColumns.NameMaxLength).IsRequired();
        builder.Property(x => x.Description).HasJsonListConversion();
        builder.Property(x => x.ParametersJson).IsRequired();
        builder.Property(x => x.Source).HasMaxLength(CatalogSources.MaxLength).IsRequired();
        builder.HasIndex(x => x.Source);
        builder.Ignore(x => x.Parameters);
    }
}
