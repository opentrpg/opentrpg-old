using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public const int IndexMaxLength = 100;
    public const int AlignmentMaxLength = 50;

    public const int BackgroundDetailMaxLength = 200;
    public const int MaxDeathSaves = 3;

    public const int MaxDeathSaveFailures = 10;
    public const int MaxExhaustionLevel = 6;

    public const int MaxPoints = 20;
    public const int MaxTemporaryHitPoints = 999;
    public const int MaxConditions = 20;
    public const int ConditionNoteMaxLength = 200;

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    private readonly List<CharacterClassLevel> _classes = [];
    private readonly List<CharacterProficiency> _proficiencies = [];
    private readonly List<CharacterSpell> _spells = [];
    private readonly List<SpellSlotState> _spellSlots = [];
    private readonly List<CharacterResource> _resources = [];
    private readonly List<CharacterOverride> _overrides = [];

    private Dnd5eCharacter()
    {
    }

    public Guid Id { get; private set; }

    public Character Character { get; private set; } = null!;

    public Guid CampaignId => Character.CampaignId;

    public Guid? OwnerUserId => Character.OwnerUserId;

    public string Name => Character.Name;

    public CharacterStatus Status => Character.Status;

    public IReadOnlyCollection<CharacterItem> Items => Character.Items;

    public DateTimeOffset CreatedAt => Character.CreatedAt;

    public string? RaceIndex { get; private set; }

    public string? SubraceIndex { get; private set; }

    public string? BackgroundIndex { get; private set; }

    public string? Alignment { get; private set; }

    public bool ApplyRacialBonuses { get; private set; } = true;

    public HpMode HpMode { get; private set; }

    public int BaseStr { get; private set; } = 10;

    public int BaseDex { get; private set; } = 10;

    public int BaseCon { get; private set; } = 10;

    public int BaseInt { get; private set; } = 10;

    public int BaseWis { get; private set; } = 10;

    public int BaseCha { get; private set; } = 10;

    public int HitPointsCurrent { get; private set; }

    public int TemporaryHitPoints { get; private set; }

    public int DeathSaveSuccesses { get; private set; }

    public int DeathSaveFailures { get; private set; }

    public int ExhaustionLevel { get; private set; }

    public string ConditionsJson { get; private set; } = "[]";

    public string StatesJson { get; private set; } = "[]";

    public string? ConcentratingOnSpellIndex { get; private set; }

    public bool Inspiration { get; private set; }

    public int InspirationPoints { get; private set; }

    public int DesperationPoints { get; private set; }

    public string HitDiceUsedJson { get; private set; } = "{}";

    public string ItemEnhancementsJson { get; private set; } = "{}";

    public string BackgroundDetail { get; private set; } = string.Empty;

    public IReadOnlyCollection<CharacterClassLevel> Classes => _classes;

    public IReadOnlyCollection<CharacterProficiency> Proficiencies => _proficiencies;

    public IReadOnlyCollection<CharacterSpell> Spells => _spells;

    public IReadOnlyCollection<SpellSlotState> SpellSlots => _spellSlots;

    public IReadOnlyCollection<CharacterResource> Resources => _resources;

    public IReadOnlyCollection<CharacterOverride> Overrides => _overrides;

    public IReadOnlyList<CharacterClassLevel> OrderedClasses => [.. _classes.OrderBy(c => c.Order)];

    public AbilityScores BaseAbilities => new(BaseStr, BaseDex, BaseCon, BaseInt, BaseWis, BaseCha);

    public int TotalLevel => _classes.Sum(c => c.Level);

    public IReadOnlyList<CharacterCondition> Conditions =>
        JsonSerializer.Deserialize<List<CharacterCondition>>(ConditionsJson, JsonOptions) ?? [];

    public IReadOnlyDictionary<string, int> HitDiceUsed =>
        JsonSerializer.Deserialize<Dictionary<string, int>>(HitDiceUsedJson, JsonOptions) ?? [];

    public IReadOnlyDictionary<Guid, IReadOnlyList<string>> ItemEnhancements
    {
        get
        {
            try
            {
                return (JsonSerializer.Deserialize<Dictionary<Guid, List<string>>>(ItemEnhancementsJson, JsonOptions) ?? [])
                    .Where(e => e.Value.Count > 0)
                    .ToDictionary(e => e.Key, e => (IReadOnlyList<string>)e.Value);
            }
            catch (JsonException)
            {
                return new Dictionary<Guid, IReadOnlyList<string>>();
            }
        }
    }

    public IReadOnlyList<string> ItemEnhancementsOf(Guid itemId) => ItemEnhancements.GetValueOrDefault(itemId) ?? [];

    public void SetItemEnhancements(Guid itemId, IReadOnlyList<string> options, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(options);
        if (Character.Items.All(i => i.Id != itemId))
        {
            throw DomainException.NotFound(Strings.SheetItemNotInInventory);
        }

        var all = ItemEnhancements
            .Where(e => e.Key != itemId && Character.Items.Any(i => i.Id == e.Key))
            .ToDictionary(e => e.Key, e => e.Value.ToList());
        var cleaned = options.Select(o => o.Trim()).Where(o => o.Length > 0).Distinct(StringComparer.Ordinal).ToList();
        if (cleaned.Count > 0)
        {
            all[itemId] = cleaned;
        }

        ItemEnhancementsJson = JsonSerializer.Serialize(all, JsonOptions);
        Touch(now);
    }

    public static Dnd5eCharacter Create(Character character)
    {
        ArgumentNullException.ThrowIfNull(character);
        return new Dnd5eCharacter { Id = character.Id, Character = character, HpMode = HpMode.Average };
    }

    public bool IsOwnedBy(Guid userId) => Character.IsOwnedBy(userId);

    public bool CanViewSheet(Guid actorUserId, bool actorIsDm) => Character.CanViewSheet(actorUserId, actorIsDm);

    public SheetEditMode ResolveSheetEdit(Guid actorUserId, bool actorIsDm) => Character.ResolveSheetEdit(actorUserId, actorIsDm);

    public void EnsureCanTrack(Guid actorUserId, bool actorIsDm) => Character.EnsureCanTrack(actorUserId, actorIsDm);

    public void Activate(int maxHp, DateTimeOffset now)
    {
        Character.Activate(now);
        EnterPlay(maxHp);
    }

    public void EnterPlay(int maxHp) => HitPointsCurrent = Math.Max(0, maxHp);
}
