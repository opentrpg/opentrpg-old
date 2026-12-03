using System.Runtime.CompilerServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

internal static partial class SrdSnapshot
{
    private const string AsiRogue = "The rogue gets an ability score improvement at levels 4, 8, 10, 12, 16 and 19: the old "
        + "dataset counted them wrong from level 11 on; the pack takes them from the AsiOrFeat rules of level-choices.json.";

    private const string SupremeHealing = "Supreme Healing is a feature of the Life Domain (life-17 lists it); the old dataset "
        + "left it without subclass.";

    private const string ResourceMax = "The pack importer writes the maximum of a resource as the formula text (\"1\" "
        + "instead of 1); LevelChoiceJson.ParseResource reads both the same.";

    private const string Trimmed = "The pack importer trims the paragraphs and drops the empty ones (trailing spaces "
        + "and an empty paragraph of the old dataset).";

    private const string ToolDescriptions = "The tool vocabulary (reference.tools) carries the description of the equipment entry "
        + "of each tool; the old dataset left the vocabulary without text.";

    private const string PrerequisitePrefix = "The pack importer drops the \"Prerequisite:\" prefix of prerequisitesText, so the "
        + "stored text carries no language-specific label.";

    private const string Multiclassing = "The SRD pack carries each class's multiclass prerequisites and proficiencies "
        + "(MulticlassJson); the old dataset left them to a table in code.";

    private const string ClassResource = "The SRD feature carries the class resource it grants (ResourceJson); the old dataset left the "
        + "resources to a table in code.";

    private const string PlayerRestore = "The SRD feature carries the class resource it grants (ResourceJson) and lets the player "
        + "restore it (playerRestore); the old dataset left both to code.";

    private const string ClassModifier = "The SRD feature carries its sheet rule as modifiers (unarmored defense as ArmorClassFormula, "
        + "martial arts as MartialArts, aura of protection as SaveBonus); the old dataset left them to code.";

    private const string Spellcasting = "The SRD class declares how it casts (SpellPreparation, SpellbookStartingSpells) and the rogue "
        + "expertise lists thieves' tools in its filter; the old dataset left both to code.";

    private const string ExtraAttack = "The SRD Extra Attack features carry an AttacksPerAction "
        + "modifier; the old dataset always made one attack per Attack action.";

    private const string SubclassSpells = "The SRD domain and oath spells are granted always prepared by the subclass's first level "
        + "(grants.spells with minLevel); the old dataset left them out.";

    private const string Panel = "The SRD class carries its combat panel (PanelJson); the old dataset left it to app code.";

    private const string ClassColor = "The SRD class declares its colour (Color); the old dataset had none and the app kept a map.";

    private const string Headings = "The converter writes the heading lines of the dataset as bold paragraphs: packs reject "
        + "headings (docs/content-packs.md, Text format).";

    private static readonly Dictionary<string, (string Before, string Now, string Why)> AcceptedDifferences = new(StringComparer.Ordinal)
    {
        ["ReferenceEntry/tools/alchemists-supplies"] = ("900e9ad2ec29ee71", "d37841ae58b8bcf5", ToolDescriptions),
        ["ReferenceEntry/tools/bagpipes"] = ("b36dd2496c324da7", "455de8e57529d240", ToolDescriptions),
        ["ReferenceEntry/tools/brewers-supplies"] = ("406c4ad9d3d0fd6e", "5de713f9be298ff2", ToolDescriptions),
        ["ReferenceEntry/tools/calligraphers-supplies"] = ("a14c9a3300a31e6e", "65e8592c6a2a85ff", ToolDescriptions),
        ["ReferenceEntry/tools/carpenters-tools"] = ("b3b0a8a82aba60d3", "90008e5a9af01b17", ToolDescriptions),
        ["ReferenceEntry/tools/cartographers-tools"] = ("030b20e0d71d5481", "c66838e857a9f6b0", ToolDescriptions),
        ["ReferenceEntry/tools/cobblers-tools"] = ("23b92d864a0ee631", "913aa953e41dea43", ToolDescriptions),
        ["ReferenceEntry/tools/cooks-utensils"] = ("1c813abae8d56687", "3e429c5c58ab2d84", ToolDescriptions),
        ["ReferenceEntry/tools/dice-set"] = ("5b0d81c6b0740313", "1a69f75ed429c391", ToolDescriptions),
        ["ReferenceEntry/tools/drum"] = ("86e254101b6ac031", "35c3259c3a4cdbf5", ToolDescriptions),
        ["ReferenceEntry/tools/dulcimer"] = ("6457c4fd39354832", "9c97a4f51eff831e", ToolDescriptions),
        ["ReferenceEntry/tools/flute"] = ("8aab1dc467c6edf1", "ece561018f2fefd2", ToolDescriptions),
        ["ReferenceEntry/tools/glassblowers-tools"] = ("179b5d93f7a99694", "3d1e2fc95cd594f6", ToolDescriptions),
        ["ReferenceEntry/tools/horn"] = ("32271aa1b7ac5bec", "a0c39dac0068184c", ToolDescriptions),
        ["ReferenceEntry/tools/jewelers-tools"] = ("706620838811fccb", "b6ebc5f52a73cecf", ToolDescriptions),
        ["ReferenceEntry/tools/leatherworkers-tools"] = ("1bafb38a4174b41c", "e549f3dde4c93081", ToolDescriptions),
        ["ReferenceEntry/tools/lute"] = ("6915cc4e731b18e9", "31077bcdfc1853de", ToolDescriptions),
        ["ReferenceEntry/tools/lyre"] = ("028f683958a402fb", "150c316d3c0d0785", ToolDescriptions),
        ["ReferenceEntry/tools/masons-tools"] = ("169da69379de7e5b", "b1f15922d5fd30c3", ToolDescriptions),
        ["ReferenceEntry/tools/navigators-tools"] = ("2de695e7b9a74fec", "b07daadb2de21f3a", ToolDescriptions),
        ["ReferenceEntry/tools/painters-supplies"] = ("dc2d5764c95406d3", "e302ea43dd4771c9", ToolDescriptions),
        ["ReferenceEntry/tools/pan-flute"] = ("1f167716b418460d", "5458a1465efaa1ab", ToolDescriptions),
        ["ReferenceEntry/tools/playing-card-set"] = ("7d5d58c618f73e1a", "31f04a028b5b5886", ToolDescriptions),
        ["ReferenceEntry/tools/potters-tools"] = ("907692568184ac45", "10e5d920e70645fc", ToolDescriptions),
        ["ReferenceEntry/tools/shawm"] = ("6fd24f8261115f18", "f80b15d419d5fe4d", ToolDescriptions),
        ["ReferenceEntry/tools/smiths-tools"] = ("62b4da7dd7f524e2", "cae80b99c6662137", ToolDescriptions),
        ["ReferenceEntry/tools/thieves-tools"] = ("82a5c210ba2d90b4", "a3cf8e6f96907f8b", ToolDescriptions),
        ["ReferenceEntry/tools/tinkers-tools"] = ("fb1dda81c7fdce40", "e40854d571b62f9a", ToolDescriptions),
        ["ReferenceEntry/tools/viol"] = ("64dafe630b3e82a7", "05e8db418e41ee99", ToolDescriptions),
        ["ReferenceEntry/tools/weavers-tools"] = ("bc7f51e98422e7b6", "fd1f33d1dae855f9", ToolDescriptions),
        ["ReferenceEntry/tools/woodcarvers-tools"] = ("c3899a26dda5cfd6", "1e5e597e0574a364", ToolDescriptions),
        ["ClassDefinition/barbarian"] = ("260cb312ceb591e0", "9fea3405a5674c93", Multiclassing + " " + Panel + " " + Conditions + " " + ClassColor),
        ["ClassDefinition/bard"] = ("1103b0734b641ad8", "612431900ee23195", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassDefinition/cleric"] = ("d3f105e2186ef8df", "e619f13bd292d3c3", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassDefinition/druid"] = ("99c9a5d792c7ac65", "564b32e8bcb77072", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassDefinition/fighter"] = ("cc90a97fa1dc181b", "aa584eb9a4d59a6a", Multiclassing + " " + Panel + " " + ClassColor),
        ["ClassDefinition/monk"] = ("aa9b3735874041e6", "5542c60c491af90b", Multiclassing + " " + Panel + " " + ClassColor),
        ["ClassDefinition/paladin"] = ("3c5b164ecfb4a094", "e7f2aae04c6a64e3", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassDefinition/ranger"] = ("e131ab36fbd0950b", "25d35e9119ac572c", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassDefinition/rogue"] = ("85e2fb9f313eff1e", "787a503d73a6d545", Multiclassing + " " + Panel + " " + ClassColor),
        ["ClassDefinition/sorcerer"] = ("72dd89500267ae0f", "ba12403cbca07378", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassDefinition/warlock"] = ("0c51157ae3ada552", "8b1beeb6bf21f1da", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassDefinition/wizard"] = ("716448fc5e89984d", "095b2ce6ff36e0f9", Multiclassing + " " + Spellcasting + " " + Panel + " " + ClassColor),
        ["ClassLevel/rogue-11"] = ("412dfa31598b8990", "b6e7c4543134a5cf", AsiRogue),
        ["ClassLevel/rogue-13"] = ("82444e86bb4b6c4c", "b9a2d2574ff3cd88", AsiRogue),
        ["ClassLevel/rogue-14"] = ("0f2ad91859fbf11a", "37a08c09b57d5b9b", AsiRogue),
        ["ClassLevel/rogue-15"] = ("c84d394459c8bd50", "055ba142e48a5768", AsiRogue),
        ["ClassLevel/rogue-17"] = ("455f4a7407ccfa84", "c464f079a80ea9e5", AsiRogue),
        ["ClassLevel/rogue-18"] = ("98a69d1ec8cc59ad", "b71dbdd2d315d222", AsiRogue),
        ["ClassLevel/rogue-20"] = ("8f147a1fb346ec67", "ab8e9f1511308a55", AsiRogue),
        ["FeatureDefinition/action-surge-1-use"] = ("53e4d9497a3dbd01", "0244615d08a51f9c", ClassResource),
        ["FeatureDefinition/arcane-recovery"] = ("f3da48a6c7ffc4de", "d265e1ee9e8961de", ClassResource),
        ["FeatureDefinition/channel-divinity"] = ("3dc8e036ec3d29b5", "3532c442db922200", ClassResource),
        ["FeatureDefinition/channel-divinity-1-rest"] = ("5e8f396abc1120e0", "d7fec7c19707345c", ClassResource),
        ["FeatureDefinition/font-of-magic"] = ("bccf515b7fa769b0", "2f517b3c3493966d", PlayerRestore),
        ["FeatureDefinition/indomitable-1-use"] = ("37fcc37e208e8657", "b9877d462aea872e", ClassResource),
        ["FeatureDefinition/ki"] = ("74f63a66b227ffcb", "b2e8a3197b4c78f5", ClassResource),
        ["FeatureDefinition/lay-on-hands"] = ("00e2d61311b62cd5", "0a552e3e254f8d70", ClassResource),
        ["FeatureDefinition/natural-recovery"] = ("ef9517811b3f06d8", "3eabb797a4fa92aa", ClassResource),
        ["FeatureDefinition/rage"] = ("8bd956cc29e2bf81", "fbcdf65302115065", ClassResource),
        ["FeatureDefinition/second-wind"] = ("65a67986344dd5aa", "f59756fa4023e569", ClassResource),
        ["FeatureDefinition/wild-shape-cr-1-4-or-below-no-flying-or-swim-speed"] = ("67365de4389eeeb2", "1423710152fb942b", ClassResource),
        ["FeatureDefinition/barbarian-unarmored-defense"] = ("b757c73feddfb22d", "c863305d1d59ac07", ClassModifier + " " + Conditions),
        ["FeatureDefinition/barbarian-extra-attack"] = ("deea926670f87bad", "e8577407bfec9c25", ExtraAttack),
        ["FeatureDefinition/extra-attack-1"] = ("5b7778dd75e58099", "fd115888de56a1aa", ExtraAttack),
        ["FeatureDefinition/monk-extra-attack"] = ("145bfe1073552268", "538de70b788d7a3c", ExtraAttack),
        ["FeatureDefinition/paladin-extra-attack"] = ("7660cd0b0dc92176", "0cd8541a14092f6d", ExtraAttack),
        ["FeatureDefinition/ranger-extra-attack"] = ("e472895a8eb8639f", "03485d34c785daa2", ExtraAttack),
        ["FeatureDefinition/aura-of-protection"] = ("36fc0c744999bbae", "50bec6b2f8acf454", ClassModifier),
        ["FeatureDefinition/martial-arts"] = ("7e1739fc249681b2", "ea41d91f181146cb", ClassModifier),
        ["FeatureDefinition/monk-unarmored-defense"] = ("dd467daa71fb9f54", "478a1dbe22e1e504", ClassModifier + " " + Conditions),
        ["LevelChoiceRule/rogue/-/1/expertise"] = ("6c4f55f56b3cb196", "052d70141e0c2cc7", Spellcasting),
        ["LevelChoiceRule/rogue/-/6/expertise"] = ("b92e9914b860030c", "3ae463c44d5a6b0d", Spellcasting),
        ["SubclassLevel/life-1"] = ("0503bf50e6c7e8f5", "9f2dbfd1da649ddc", SubclassSpells),
        ["SubclassLevel/devotion-3"] = ("d8708f8c2c60bac7", "977246fadeec57e2", SubclassSpells),
        ["SubclassDefinition/devotion"] = ("512eefed0f6b143a", "47bb2e09d8f06bcd", Panel),
        ["SubclassDefinition/draconic"] = ("3e3bb531e4cc4f3d", "695c1c0146ac084a", Panel),
        ["SubclassDefinition/evocation"] = ("d6cae86f94013bf8", "bee30db9a182a6f8", Panel),
        ["SubclassDefinition/fiend"] = ("4473520fcc9bb25b", "06c9520ba058e9bf", Panel),
        ["SubclassDefinition/hunter"] = ("aa6655c843f169e8", "a5ecc841564e18e9", Panel),
        ["SubclassDefinition/land"] = ("9772a15019a7acd2", "a938bd9807a5b17c", Panel),
        ["SubclassDefinition/life"] = ("a41035a56c0830b1", "e1eea7e2916cd58b", Panel),
        ["SubclassDefinition/lore"] = ("3efa05cd054538a7", "1c390b41664b960d", Panel),
        ["SubclassDefinition/thief"] = ("6e1975ed5dfc871d", "24aa1851bc814ce0", Panel),
        ["FeatureDefinition/bardic-inspiration-d10"] = ("43750690a5c29858", "d01500e159a2fa16", Trimmed),
        ["FeatureDefinition/bardic-inspiration-d12"] = ("0757ecc66882d78f", "c0998a7f4ee31046", Trimmed),
        ["FeatureDefinition/bardic-inspiration-d6"] = ("0891df495c19fb3f", "751263b31649f570", Trimmed + " " + ClassResource),
        ["FeatureDefinition/bardic-inspiration-d8"] = ("b59b2b0dccc47886", "552f1fd52582f78a", Trimmed),
        ["FeatureDefinition/flexible-casting-creating-spell-slots"] = ("92125fa78fc81f2f", "5471163a11e32a74", Trimmed),
        ["FeatureDefinition/intimidating-presence"] = ("178aecebbad423cd", "a6a0233c2b2896f3", Trimmed),
        ["FeatureDefinition/magical-secrets-1"] = ("5b1cf43d49d76383", "470aa58db6403adf", Trimmed),
        ["FeatureDefinition/magical-secrets-2"] = ("e7d4e32c5ac5b082", "804265cea83a2c0a", Trimmed),
        ["FeatureDefinition/magical-secrets-3"] = ("332acbcf20f930a4", "7fbafa3a1f93cb70", Trimmed),
        ["FeatureDefinition/song-of-rest-d10"] = ("5789c12925eea353", "e6247c4b83abf551", Trimmed),
        ["FeatureDefinition/song-of-rest-d12"] = ("9d9c3ee7669daf51", "7366e00d5dc5fe5d", Trimmed),
        ["FeatureDefinition/song-of-rest-d6"] = ("e1a28386dfdd23a8", "b2fcd6c607d6f24f", Trimmed),
        ["FeatureDefinition/song-of-rest-d8"] = ("aad7427f4754980d", "ae4d217e753cbe17", Trimmed),
        ["FeatureDefinition/supreme-healing"] = ("d69ee3e64b85b7e6", "bba5d716b3881205", SupremeHealing),
        ["OptionDefinition/eldritch-invocation-thief-of-five-fates"] = ("1c44cd80db01c0ef", "7891aa84039d0f4f", ResourceMax),
        ["OptionDefinition/eldritch-invocation-agonizing-blast"] = ("c27f9de7202bb674", "8fd3c479f891f5c7", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-ascendant-step"] = ("8d29107f9bf79498", "7c54ab601633dba8", PrerequisitePrefix + " " + AtWill),
        ["OptionDefinition/eldritch-invocation-bewitching-whispers"] = ("76195246c17475f2", "5a0abff5971bf567", ResourceMax + " " + PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-book-of-ancient-secrets"] = ("381c05ace73ef4e2", "138df1fd8e3e7c0b", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-chains-of-carceri"] = ("c78d5dc05ac34ba6", "44c6fe1bd0ec4b98", PrerequisitePrefix + " " + AtWill),
        ["OptionDefinition/eldritch-invocation-dreadful-word"] = ("3d3a909099786764", "7d8feaeaaf387bdc", ResourceMax + " " + PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-eldritch-spear"] = ("fdf153a17af11086", "5f7bdff4dd628234", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-lifedrinker"] = ("623eb63a89c72aab", "fda5306cab5221bd", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-master-of-myriad-forms"] = ("0b7f2b63d563f97b", "f668f39245d4ecd7", PrerequisitePrefix + " " + AtWill),
        ["OptionDefinition/eldritch-invocation-minions-of-chaos"] = ("ea57901d45d1a1fc", "948e0ea3eac7fda9", ResourceMax + " " + PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-mire-the-mind"] = ("43c06089067b77ee", "499cb04d5ac40a80", ResourceMax + " " + PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-one-with-shadows"] = ("203bbebabd63cb0f", "f93a9799bc7c075a", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-otherworldly-leap"] = ("5ce91529cab21387", "06429f1766c71b48", PrerequisitePrefix + " " + AtWill),
        ["OptionDefinition/eldritch-invocation-repelling-blast"] = ("44edba12296464fd", "e1897e1412b76e12", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-sculptor-of-flesh"] = ("8718f0e6ffe7c170", "49f345e1368458ea", ResourceMax + " " + PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-sign-of-ill-omen"] = ("454aff1a8e46dc8c", "b07ab40fcac345cf", ResourceMax + " " + PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-thirsting-blade"] = ("7b273de50d69fcbb", "5656655241762d9b", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-visions-of-distant-realms"] = ("848e9f6c57e99c02", "0f9c832c54e32ec2", PrerequisitePrefix + " " + AtWill),
        ["OptionDefinition/eldritch-invocation-voice-of-the-chain-master"] = ("b6e8de78ab219cac", "681ba25288218269", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-whispers-of-the-grave"] = ("4a9252d6e1021f3d", "5efceb99812cad2b", PrerequisitePrefix + " " + AtWill),
        ["OptionDefinition/eldritch-invocation-witch-sight"] = ("8d797ef24a39ad97", "5ccbe2e37856b072", PrerequisitePrefix),
        ["OptionDefinition/eldritch-invocation-armor-of-shadows"] = ("7e84a4b5f33e62ca", "e496a399fb1787f1", AtWill),
        ["OptionDefinition/eldritch-invocation-beast-speech"] = ("a900d7c52bacc511", "1bef85c0f61b9c36", AtWill),
        ["OptionDefinition/eldritch-invocation-eldritch-sight"] = ("ab0ad330869c1fa2", "c5b58ab8c64343f9", AtWill),
        ["OptionDefinition/eldritch-invocation-fiendish-vigor"] = ("c8d6fa83ad759c22", "1167fe59be31d1ab", AtWill),
        ["OptionDefinition/eldritch-invocation-mask-of-many-faces"] = ("07b4963ac21bd780", "84e0306c37964e17", AtWill),
        ["OptionDefinition/eldritch-invocation-misty-visions"] = ("dcff889863980e65", "30aec3379daa34d9", AtWill),
        ["OptionDefinition/fighting-style-archery"] = ("0974fff19e8f9353", "954d63f634c9bfce", Conditions),
        ["OptionDefinition/fighting-style-defense"] = ("ab5a64a9e52843fd", "fd814e7026e930ee", Conditions),
        ["OptionDefinition/fighting-style-dueling"] = ("1917b3a88243ae1e", "7b89861db6d33cf0", Conditions),
        ["OptionDefinition/grappler"] = ("b9094414a5fe7a47", "3e5a29c513c8477c", PrerequisitePrefix),
        ["SpellDefinition/scrying"] = ("b30724c548a8ad23", "ab0b46e8742b4776", Trimmed),
        ["SpellDefinition/animate-objects"] = ("a10585ef32765aab", "5655942471168f38", Headings),
        ["SpellDefinition/control-weather"] = ("e88cfa9f121804cb", "98beac0c15e131f2", Headings),
    };
}
