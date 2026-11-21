using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Rules;

/// <summary>Phase 38: concentration and ritual come as a boolean or only in the text of the duration and casting time.</summary>
public class SpellFlagsTests
{
    [Theory]
    [InlineData(true, "1 minute", true)]
    [InlineData(false, "Concentration, up to 1 minute", true)]
    [InlineData(false, "  concentration, up to 10 minutes", true)]
    [InlineData(false, "1 hour", false)]
    [InlineData(false, "Instantaneous", false)]
    public void Concentration_comes_from_the_flag_or_the_duration(bool flag, string duration, bool expected) =>
        Assert.Equal(expected, SpellFlags.Concentration(flag, duration));

    [Theory]
    [InlineData(true, "1 action", true)]
    [InlineData(false, "10 minutes (ritual)", true)]
    [InlineData(false, "1 minute, Ritual", true)]
    [InlineData(false, "1 action", false)]
    public void Ritual_comes_from_the_flag_or_the_casting_time(bool flag, string castingTime, bool expected) =>
        Assert.Equal(expected, SpellFlags.Ritual(flag, castingTime));

    [Fact]
    public void The_definition_exposes_the_normalized_flags()
    {
        var spell = new SpellDefinition { Index = "ejemplo", Name = "Ejemplo", Duration = "Concentration, up to 1 minute", CastingTime = "1 minute (ritual)" };
        Assert.False(spell.Concentration);
        Assert.True(spell.IsConcentration);
        Assert.True(spell.IsRitual);
    }
}
