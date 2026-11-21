using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Lore;
using OpenTrpg.Core.Domain.Maps;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace OpenTrpg.Core.Infrastructure.Persistence.Configurations.Content;

internal sealed class MapConfiguration : IEntityTypeConfiguration<Map>
{
    public void Configure(EntityTypeBuilder<Map> builder)
    {
        builder.ToTable("Maps");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Name).HasMaxLength(Map.NameMaxLength).IsRequired();
        builder.Property(x => x.Visibility).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.CreatedAt).IsRequired();
        builder.Property(x => x.UpdatedAt).IsRequired();
        builder.Property(x => x.HasFog).IsRequired().HasDefaultValue(false);
        builder.Property(x => x.FogRevision).IsRequired().HasDefaultValue(0);
        builder.Ignore(x => x.FogVersion);

        builder.HasOne<Campaign>().WithMany().HasForeignKey(x => x.CampaignId).OnDelete(DeleteBehavior.Cascade);
        builder.HasIndex(x => x.CampaignId);

        builder.HasOne<StoredFile>().WithMany().HasForeignKey(x => x.FileId).OnDelete(DeleteBehavior.NoAction);
        builder.HasIndex(x => x.FileId);

        builder.HasMany(x => x.Pins).WithOne().HasForeignKey(x => x.MapId).IsRequired().OnDelete(DeleteBehavior.Cascade);
        var navigation = builder.Metadata.FindNavigation(nameof(Map.Pins))!;
        navigation.SetField("_pins");
        navigation.SetPropertyAccessMode(PropertyAccessMode.Field);
    }
}

internal sealed class MapFogConfiguration : IEntityTypeConfiguration<MapFog>
{
    public void Configure(EntityTypeBuilder<MapFog> builder)
    {
        builder.ToTable("MapFogs");
        builder.HasKey(x => x.MapId);
        builder.Property(x => x.MapId).ValueGeneratedNever();
        builder.Property(x => x.Png).IsRequired();
        builder.Property(x => x.WidthPx).IsRequired();
        builder.Property(x => x.HeightPx).IsRequired();

        // The mask goes with its map.
        builder.HasOne<Map>().WithOne().HasForeignKey<MapFog>(x => x.MapId).OnDelete(DeleteBehavior.Cascade);
    }
}

internal sealed class MapPinConfiguration : IEntityTypeConfiguration<MapPin>
{
    public void Configure(EntityTypeBuilder<MapPin> builder)
    {
        builder.ToTable("MapPins");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Title).HasMaxLength(MapPin.TitleMaxLength).IsRequired();
        builder.Property(x => x.Note).IsRequired();
        builder.Property(x => x.Icon).HasMaxLength(16).IsRequired();
        builder.Property(x => x.Color).HasMaxLength(MapPin.ColorMaxLength);
        builder.Property(x => x.Visibility).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.CreatedAt).IsRequired();

        builder.HasIndex(x => x.MapId);

        // Deleting the lore entry only unlinks the pins.
        builder.HasOne<LoreEntry>().WithMany().HasForeignKey(x => x.LoreEntryId).IsRequired(false).OnDelete(DeleteBehavior.SetNull);
        builder.HasIndex(x => x.LoreEntryId);

        // Deleting the map a pin leads to only unlinks the pin (the pin stays on its own map).
        builder.HasOne<Map>().WithMany().HasForeignKey(x => x.LinkedMapId).IsRequired(false).OnDelete(DeleteBehavior.SetNull);
        builder.HasIndex(x => x.LinkedMapId);
    }
}
