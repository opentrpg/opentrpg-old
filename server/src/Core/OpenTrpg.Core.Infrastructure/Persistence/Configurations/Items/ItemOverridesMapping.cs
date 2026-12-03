using OpenTrpg.Core.Domain.Items;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace OpenTrpg.Core.Infrastructure.Persistence.Configurations.Items;

internal static class ItemOverridesMapping
{
    public const string ColumnPrefix = "Override";

    public static void OwnsItemOverrides<TOwner>(this EntityTypeBuilder<TOwner> builder)
        where TOwner : class
    {
        builder.OwnsOne<ItemOverrides>("Overrides", o =>
        {
            o.Property(x => x.Name).HasColumnName(ColumnPrefix + nameof(ItemOverrides.Name)).HasMaxLength(ItemLimits.NameMaxLength);
            o.Property(x => x.Description).HasColumnName(ColumnPrefix + nameof(ItemOverrides.Description)).HasNullableJsonListConversion();
            o.Property(x => x.Category).HasColumnName(ColumnPrefix + nameof(ItemOverrides.Category)).HasConversion<string>().HasMaxLength(32);
            o.Property(x => x.WeightLb).HasColumnName(ColumnPrefix + nameof(ItemOverrides.WeightLb)).HasPrecision(10, 2);
            o.Property(x => x.SystemJson).HasColumnName(ColumnPrefix + nameof(ItemOverrides.SystemJson));
            o.Ignore(x => x.IsEmpty);
        });
        builder.Navigation("Overrides").IsRequired();
    }
}
