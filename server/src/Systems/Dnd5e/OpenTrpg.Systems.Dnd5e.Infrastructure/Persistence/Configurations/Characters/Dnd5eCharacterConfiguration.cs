using OpenTrpg.Core.Domain.Users;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Configurations.Characters;

internal sealed class Dnd5eCharacterConfiguration : IEntityTypeConfiguration<Dnd5eCharacter>
{
    public const string TableName = "Dnd5eCharacters";

    public void Configure(EntityTypeBuilder<Dnd5eCharacter> builder)
    {
        builder.ToTable(TableName);
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).HasColumnName("CharacterId").ValueGeneratedNever();
        builder.HasOne(x => x.Character).WithOne().HasForeignKey<Dnd5eCharacter>(x => x.Id).IsRequired().OnDelete(DeleteBehavior.Cascade);

        builder.Property(x => x.RaceIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.Property(x => x.SubraceIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.Property(x => x.BackgroundIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.Property(x => x.Alignment).HasMaxLength(Dnd5eCharacter.AlignmentMaxLength);
        builder.Property(x => x.HpMode).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.SpellPreparationReason).HasConversion<string>().HasMaxLength(16);
        builder.Property(x => x.ConditionsJson).IsRequired();
        builder.Property(x => x.StatesJson).IsRequired();
        builder.Ignore(x => x.States);
        builder.Property(x => x.CountersJson).IsRequired().HasDefaultValue("[]");
        builder.Ignore(x => x.Counters);
        builder.Ignore(x => x.ResourceLabels);
        builder.Property(x => x.ConcentratingOnSpellIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.Property(x => x.HitDiceUsedJson).IsRequired();
        builder.Property(x => x.ItemEnhancementsJson).IsRequired().HasDefaultValue("{}");
        builder.Property(x => x.ContentSnapshotsJson).IsRequired();
        builder.Property(x => x.BackgroundDetail).HasMaxLength(Dnd5eCharacter.BackgroundDetailMaxLength).IsRequired();
        builder.Property(x => x.PersonalityTraits).HasMaxLength(Dnd5eCharacter.PersonalityMaxLength).IsRequired();
        builder.Property(x => x.Ideals).HasMaxLength(Dnd5eCharacter.PersonalityMaxLength).IsRequired();
        builder.Property(x => x.Bonds).HasMaxLength(Dnd5eCharacter.PersonalityMaxLength).IsRequired();
        builder.Property(x => x.Flaws).HasMaxLength(Dnd5eCharacter.PersonalityMaxLength).IsRequired();

        builder.Ignore(x => x.CampaignId);
        builder.Ignore(x => x.OwnerUserId);
        builder.Ignore(x => x.Name);
        builder.Ignore(x => x.Status);
        builder.Ignore(x => x.Items);
        builder.Ignore(x => x.CreatedAt);

        builder.Ignore(x => x.OrderedClasses);
        builder.Ignore(x => x.BaseAbilities);
        builder.Ignore(x => x.TotalLevel);
        builder.Ignore(x => x.Conditions);
        builder.Ignore(x => x.HitDiceUsed);
        builder.Ignore(x => x.RestRollsPending);
        builder.Ignore(x => x.OriginChoices);
        builder.Ignore(x => x.ContentSnapshots);

        builder.HasOne<User>().WithMany().HasForeignKey(x => x.LevelGrantedByUserId).IsRequired(false).OnDelete(DeleteBehavior.Restrict);
        builder.HasIndex(x => x.LevelGrantedByUserId);

        ConfigureChildren<CharacterClassLevel>(builder, nameof(Dnd5eCharacter.Classes), "_classes");
        ConfigureChildren<CharacterProficiency>(builder, nameof(Dnd5eCharacter.Proficiencies), "_proficiencies");
        ConfigureChildren<CharacterSpell>(builder, nameof(Dnd5eCharacter.Spells), "_spells");
        ConfigureChildren<SpellSlotState>(builder, nameof(Dnd5eCharacter.SpellSlots), "_spellSlots");
        ConfigureChildren<CharacterResource>(builder, nameof(Dnd5eCharacter.Resources), "_resources");
        ConfigureChildren<CharacterOverride>(builder, nameof(Dnd5eCharacter.Overrides), "_overrides");
        ConfigureChildren<CharacterChoice>(builder, nameof(Dnd5eCharacter.Choices), "_choices");
    }

    private static void ConfigureChildren<TChild>(EntityTypeBuilder<Dnd5eCharacter> builder, string navigationName, string fieldName)
        where TChild : class
    {
        builder.HasMany<TChild>(navigationName)
            .WithOne()
            .HasForeignKey("CharacterId")
            .IsRequired()
            .OnDelete(DeleteBehavior.Cascade);

        var navigation = builder.Metadata.FindNavigation(navigationName)!;
        navigation.SetField(fieldName);
        navigation.SetPropertyAccessMode(PropertyAccessMode.Field);
    }
}

internal sealed class CharacterClassLevelConfiguration : IEntityTypeConfiguration<CharacterClassLevel>
{
    public void Configure(EntityTypeBuilder<CharacterClassLevel> builder)
    {
        builder.ToTable("CharacterClassLevels");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.ClassIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength).IsRequired();
        builder.Property(x => x.SubclassIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.HasIndex(x => new { x.CharacterId, x.ClassIndex }).IsUnique();
    }
}

internal sealed class CharacterChoiceConfiguration : IEntityTypeConfiguration<CharacterChoice>
{
    public void Configure(EntityTypeBuilder<CharacterChoice> builder)
    {
        builder.ToTable("CharacterChoices");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.ClassIndex).HasMaxLength(Dnd5eCharacter.IndexMaxLength);
        builder.Property(x => x.Key).HasMaxLength(Dnd5eCharacter.IndexMaxLength).IsRequired();
        builder.Property(x => x.SelectedJson).IsRequired();
        builder.Ignore(x => x.IsOrigin);
        builder.Property(x => x.CreatedAt).IsRequired();
        builder.Ignore(x => x.Selection);
        builder.HasIndex(x => new { x.CharacterId, x.ClassIndex, x.Key });
    }
}

internal sealed class CharacterProficiencyConfiguration : IEntityTypeConfiguration<CharacterProficiency>
{
    public void Configure(EntityTypeBuilder<CharacterProficiency> builder)
    {
        builder.ToTable("CharacterProficiencies");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Type).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.Property(x => x.Key).HasMaxLength(Dnd5eCharacter.IndexMaxLength).IsRequired();
        builder.Property(x => x.Source).HasConversion<string>().HasMaxLength(16).IsRequired();
        builder.HasIndex(x => new { x.CharacterId, x.Type, x.Key }).IsUnique();
    }
}

internal sealed class CharacterCompanionConfiguration : IEntityTypeConfiguration<CharacterCompanion>
{
    public void Configure(EntityTypeBuilder<CharacterCompanion> builder)
    {
        builder.ToTable("CharacterCompanions");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.BeastIndex).HasMaxLength(CharacterCompanion.BeastIndexMaxLength).IsRequired();
        builder.Property(x => x.Name).HasMaxLength(CharacterCompanion.NameMaxLength).IsRequired();
        builder.Property(x => x.Ability).HasMaxLength(CharacterCompanion.AbilityMaxLength);
        builder.Property(x => x.Archetype).HasMaxLength(CharacterCompanion.ArchetypeMaxLength);
        builder.Property(x => x.CreatedAt).IsRequired();
        builder.Property(x => x.UpdatedAt).IsRequired();

        builder.HasOne<Dnd5eCharacter>().WithMany().HasForeignKey(x => x.CharacterId).OnDelete(DeleteBehavior.Cascade);
        builder.HasIndex(x => x.CharacterId);
    }
}
