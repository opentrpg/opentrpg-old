using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class RaceExtensionPackTests
{
    [Fact]
    public async Task Invalid_race_extensions_and_racial_grants_are_reported()
    {
        var admin = await factory.CreateAdminClientAsync();
        var invalid = new
        {
            formatVersion = 1,
            id = "folk-erroneo",
            name = "Pueblos erróneos",
            version = "1.0.0",
            races = new object[]
            {
                new { extends = "no-such-race", subraces = Array.Empty<object>() },
                new { extends = "elf", speed = 35, size = "Small", abilityBonuses = new[] { new { ability = "dex", bonus = 2 } }, languages = new[] { "Elvish" } },
                new
                {
                    index = "folk-erroneo-shadow-folk",
                    name = "Shadow Folk",
                    speed = 30,
                    size = "Medium",
                    grants = new { cantrips = new[] { "dancing-lights" } },
                    subraces = new[]
                    {
                        new
                        {
                            index = "folk-erroneo-dusk-folk",
                            name = "Dusk Folk",
                            speed = 250,
                            grants = new { spells = new[] { new { index = "darkness", minLevel = 5, uses = new { max = 0, recharge = "LongRest" } } }, spellcastingAbility = "luck" },
                        },
                    },
                },
            },
        };

        var errors = await ReadErrorsAsync(await admin.PostAsync(PacksUrl, Json(invalid)));

        Assert.Contains(errors, e => e.StartsWith("races[0].extends: The race 'no-such-race' does not exist", StringComparison.Ordinal));
        foreach (var field in new[] { "speed", "size", "abilityBonuses", "languages" })
        {
            Assert.Contains($"races[1].{field}: Not allowed in a race with extends (the base race already defines it).", errors);
        }

        Assert.Contains(errors, e => e.StartsWith("races[2].grants.spellcastingAbility: Required field", StringComparison.Ordinal));
        Assert.Contains("races[2].subraces[0].speed: Must be between 0 and 200.", errors);
        Assert.Contains("races[2].subraces[0].grants.spells[0].uses.max: Must be between 1 and 20.", errors);
        Assert.Contains(errors, e => e.StartsWith("races[2].subraces[0].grants.spellcastingAbility: Unknown ability", StringComparison.Ordinal));

        var option = new
        {
            formatVersion = 1,
            id = "folk-opcion",
            name = "Opción",
            version = "1.0.0",
            optionSets = new[]
            {
                new
                {
                    setId = "feats",
                    options = new[]
                    {
                        new
                        {
                            index = "folk-opcion-dote",
                            name = "Dote de ejemplo",
                            grants = new
                            {
                                spells = new object[]
                                {
                                    new { index = "darkness", uses = new { max = 0, recharge = "Custom" } },
                                    new { index = "light", uses = new { max = 1, recharge = "LongRest" }, atWill = true },
                                },
                                spellcastingAbility = "suerte",
                            },
                        },
                    },
                },
            },
        };
        var optionErrors = await ReadErrorsAsync(await admin.PostAsync(PacksUrl, Json(option)));
        Assert.Contains(optionErrors, e => e.StartsWith("optionSets[0].options[0].grants.spells[0].uses.max:", StringComparison.Ordinal));
        Assert.Contains("optionSets[0].options[0].grants.spells[0].uses.rechargeText: Required when a recharge value is \"Custom\".", optionErrors);
        Assert.Contains(optionErrors, e => e.StartsWith("optionSets[0].options[0].grants.spellcastingAbility: Unknown ability", StringComparison.Ordinal));
        Assert.Contains("optionSets[0].options[0].grants.spells[1].atWill: An at-will spell is cast without spending anything: use \"atWill\" or \"uses\", not both.", optionErrors);
    }
}
