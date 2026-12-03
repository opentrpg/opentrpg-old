using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed partial class LinkedChoicesPackTests
{
    [Fact]
    public async Task The_import_rejects_links_that_cannot_be_resolved()
    {
        var pack = Pack();
        pack["id"] = "vinculos-mal";
        var text = pack.ToJsonString().Replace(PackId, "vinculos-mal", StringComparison.Ordinal);
        pack = JsonNode.Parse(text)!.AsObject();
        var guild = pack["optionSets"]![2]!["options"]![0]!.AsObject();
        guild["choices"] = new JsonArray(
            Choice("escuela", "OptionSet", "escuelas", linkedTo: Link("estilo", "within")),
            Choice("estilo", "OptionSet", "estilos", linkedTo: Link("escuela", "within")),
            Choice("eco", "Skill", linkedTo: Link("nada", "same")),
            Choice("salvacion", "SavingThrow", choose: 2, linkedTo: Link("abilityIncrease", "same")),
            Choice("pericia", "Skill", linkedTo: Link("escuela", "same")),
            Choice("rara", "Skill", linkedTo: Link("escuela", "luego")));
        pack["optionSets"]![1]!["options"]![0]!["parent"] = "vinculos-mal-inexistente";
        pack["classes"]![0]!["levelChoices"]![0]!["linkedTo"] = Link("otra", "same");
        var feats = pack["feats"]!.AsArray();
        feats[0]!["choices"]![0]!["kind"] = "Skill";

        var errors = await ImportErrorsAsync(pack);
        var all = string.Join("\n", errors);
        const string Choices = "optionSets[2].options[0].choices";
        foreach (var path in new[]
                 {
                     $"{Choices}[0].linkedTo.choice:", $"{Choices}[1].linkedTo.choice:", $"{Choices}[2].linkedTo.choice:",
                     $"{Choices}[3].choose:", $"{Choices}[3].linkedTo.choice:", $"{Choices}[4].linkedTo.rule:", $"{Choices}[5].linkedTo.rule:",
                     "optionSets[1].options[0].parent:", "classes[0].levelChoices[0].linkedTo:", "feats[0].choices[0].linkedTo.rule:",
                 })
        {
            Assert.True(errors.Any(e => e.StartsWith(path, StringComparison.Ordinal)), $"{path}\n{all}");
        }
    }

    [Fact]
    public async Task The_import_rejects_a_within_choice_whose_options_have_no_parent()
    {
        var pack = JsonNode.Parse(Pack().ToJsonString().Replace(PackId, "vinculos-sinpadre", StringComparison.Ordinal))!.AsObject();
        pack["optionSets"]![1]!["options"]![3]!.AsObject().Remove("parent");

        var errors = await ImportErrorsAsync(pack);
        var all = string.Join("\n", errors);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[2].options[0].choices[1].linkedTo.rule:", StringComparison.Ordinal)), all);
    }
}
