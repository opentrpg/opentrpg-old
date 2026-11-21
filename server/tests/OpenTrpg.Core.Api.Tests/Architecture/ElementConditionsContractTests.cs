using System.Reflection;
using OpenTrpg.Core.Application.Requirements;

namespace OpenTrpg.Core.Api.Tests.Architecture;

/// <summary>
/// The requirements, trigger and uses contract (phase 38, ADR 0010) belongs to the core: no core assembly references a
/// game system, and the contract names no rule of one.
/// </summary>
public class ElementConditionsContractTests
{
    private static readonly string[] CoreAssemblies =
    [
        "OpenTrpg.Core.Domain",
        "OpenTrpg.Core.Application",
        "OpenTrpg.Core.Infrastructure",
    ];

    [Fact]
    public void Core_assemblies_do_not_reference_any_game_system()
    {
        foreach (var name in CoreAssemblies)
        {
            var assembly = Assembly.Load(name);
            var systems = assembly.GetReferencedAssemblies()
                .Select(a => a.Name ?? string.Empty)
                .Where(a => a.StartsWith("OpenTrpg.Systems.", StringComparison.Ordinal))
                .ToList();
            Assert.True(systems.Count == 0, $"{name} references {string.Join(", ", systems)}");
        }
    }

    [Fact]
    public void The_contract_lives_in_the_core_and_names_no_system()
    {
        var types = typeof(RequirementDto).Assembly.GetTypes()
            .Where(t => t.Namespace == typeof(RequirementDto).Namespace)
            .ToList();
        Assert.Contains(typeof(IConditionedElement), types);
        Assert.Contains(typeof(ElementUsesDto), types);
        foreach (var type in types)
        {
            Assert.DoesNotContain("Dnd", type.FullName, StringComparison.OrdinalIgnoreCase);
            foreach (var member in type.GetMembers())
            {
                Assert.DoesNotContain("Dnd", member.Name, StringComparison.OrdinalIgnoreCase);
                Assert.DoesNotContain("Spell", member.Name, StringComparison.Ordinal);
            }
        }
    }

    [Fact]
    public void Requirement_factories_keep_the_reason_only_when_unmet()
    {
        Assert.Equal(RequirementStates.Met, RequirementDto.Evaluated("Nivel 5", met: true, reason: "Tienes 3").State);
        Assert.Null(RequirementDto.Evaluated("Nivel 5", met: true, reason: "Tienes 3").Reason);
        var unmet = RequirementDto.Evaluated("Nivel 5", met: false, reason: "Tienes 3");
        Assert.Equal(RequirementStates.Unmet, unmet.State);
        Assert.Equal("Tienes 3", unmet.Reason);
        Assert.Equal(4, RequirementStates.All.Count);
    }

    [Fact]
    public void Availability_only_fails_on_unmet_requirements()
    {
        Assert.True(ElementConditions.IsAvailable([]));
        Assert.True(ElementConditions.IsAvailable([RequirementDto.Judged("Haber visto el mar"), RequirementDto.Unknown("Nivel 2")]));
        Assert.False(ElementConditions.IsAvailable([RequirementDto.Met("Nivel 2"), RequirementDto.Unmet("Nivel 5")]));
        Assert.Equal(RequirementStates.Met, ElementConditions.Overall([]));
        Assert.Equal(RequirementStates.Judged, ElementConditions.Overall([RequirementDto.Met("A"), RequirementDto.Judged("B")]));
        Assert.Equal(RequirementStates.Unknown, ElementConditions.Overall([RequirementDto.Judged("B"), RequirementDto.Unknown("C")]));
        Assert.Equal(RequirementStates.Unmet, ElementConditions.Overall([RequirementDto.Unknown("C"), RequirementDto.Unmet("D")]));
    }

    [Fact]
    public void Trigger_is_one_line_of_at_most_160_characters()
    {
        Assert.Null(ElementConditions.Trigger("  "));
        Assert.Equal("Cuando una criatura que ves te impacta", ElementConditions.Trigger("  Cuando una criatura\n que ves   te impacta "));
        var cut = ElementConditions.Trigger(new string('a', 300));
        Assert.Equal(ElementConditions.TriggerMaxLength, cut!.Length);
        Assert.EndsWith("…", cut, StringComparison.Ordinal);
    }
}
