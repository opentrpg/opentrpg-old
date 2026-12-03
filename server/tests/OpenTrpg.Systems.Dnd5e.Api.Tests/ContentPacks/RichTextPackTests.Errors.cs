namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class RichTextPackTests
{
    private const string BadPack = """
        { "formatVersion": 1, "id": "rt-bad", "name": "Rich text bad", "version": "1", "requires": ["rt-base"],
          "spells": [ { "index": "rt-bad-dim", "name": "**Dim** Light", "level": 0, "school": "evocation", "castingTime": "1 action",
            "range": "30 feet", "duration": "Instantaneous", "classes": ["wizard"], "material": "a __bent__ nail", "description": [
              "# Title",
              "Text <b>bold</b>",
              "![map](map.png)",
              "Read [the guide](https://example.org).",
              "```",
              "| A | B |",
              "| 1 | 2 |",
              "Paragraph",
              "| A | B |",
              "| --- | --- |",
              "| 1 | 2 | 3 |",
              "Broken [[spell:rt-base-ember",
              "[[spells:rt-base-ember]]",
              "[[spell:rt-other-mist]]",
              "[[spell:rt-bad-nothing]]",
              "- a\n  - b\n    - c",
              "Plain words\n\n    indented code",
              "[[old-tower]]"
            ] } ],
          "feats": [ { "index": "rt-bad-step", "name": "Quiet Step", "trigger": "When [[spell:rt-base-ember]] hits",
            "prerequisitesText": "**Dexterity** 13", "description": ["A quiet step."] } ],
          "creatures": [ { "index": "rt-bad-moth", "name": "Ash Moth", "size": "Tiny", "type": "beast", "armorClass": 12, "hitPoints": 3,
            "speed": { "walk": 10, "fly": 30 }, "abilities": { "str": 3, "dex": 14, "con": 8, "int": 2, "wis": 10, "cha": 4 },
            "challengeRating": 0, "actions": [ { "name": "Flutter", "description": "### Flutter\nThe moth flutters." } ] } ] }
        """;

    [Fact]
    public async Task Rejected_markup_is_reported_at_its_field_path_with_what_to_write_instead()
    {
        var errors = await ErrorsAsync(BadPack);

        const string D = "spells[0].description";
        Assert.Contains($"{D}[0]: Headings are not allowed; write it as a bold paragraph: **Title**.", errors);
        Assert.Contains($"{D}[1]: HTML tags are not allowed; use the text format instead (**bold**, *italic*, lists, tables).", errors);
        Assert.Contains($"{D}[2]: Images are not allowed; remove the image and describe it in words.", errors);
        Assert.Contains($"{D}[3]: Web and Markdown links are not allowed; link a catalog element with [[type:index]] or write the address as plain text.", errors);
        Assert.Contains($"{D}[4]: Code blocks are not allowed (fences or lines indented 4 spaces); write it as a paragraph or a list.", errors);
        Assert.Contains($"{D}[5]: This table has no separator row; add one after the header row, e.g. | --- | --- |.", errors);
        Assert.Contains($"{D}[10]: This table row has 3 cells but the header has 2; give every row 2 cells.", errors);
        Assert.Contains($"{D}[11]: Malformed catalog link; write [[type:index]] or [[type:index|label]].", errors);
        Assert.Contains(
            $"{D}[12]: Unknown link type \"spells\"; use one of: spell, item, feat, option, feature, condition, creature, class, race, background, rule.",
            errors);
        Assert.Contains(
            $"{D}[13]: The link target spell:rt-other-mist is not in the SRD, this pack or the packs in requires; fix the index or add its pack to requires.",
            errors);
        Assert.Contains(errors, e => e.StartsWith($"{D}[14]: The link target spell:rt-bad-nothing ", StringComparison.Ordinal));
        Assert.Contains($"{D}[15]: Lists allow one level of nesting; move this item to the first or second level.", errors);
        Assert.Contains(errors, e => e.StartsWith($"{D}[16]: Code blocks are not allowed", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"{D}[17]: Malformed catalog link", StringComparison.Ordinal));
        Assert.Contains("creatures[0].actions[0].description: Headings are not allowed; write it as a bold paragraph: **Title**.", errors);
        Assert.DoesNotContain(errors, e => e.StartsWith($"{D}[6]:", StringComparison.Ordinal) || e.StartsWith($"{D}[7]:", StringComparison.Ordinal));
    }

    [Fact]
    public async Task Plain_fields_reject_bold_underline_and_links()
    {
        var errors = await ErrorsAsync(BadPack);

        const string Plain = "Plain text only; remove the markup (**, __, [[ ]]).";
        Assert.Contains($"spells[0].name: {Plain}", errors);
        Assert.Contains($"spells[0].material: {Plain}", errors);
        Assert.Contains($"feats[0].trigger: {Plain}", errors);
        Assert.Contains($"feats[0].prerequisitesText: {Plain}", errors);
        Assert.DoesNotContain(errors, e => e.StartsWith("feats[0].description", StringComparison.Ordinal));
    }
}
