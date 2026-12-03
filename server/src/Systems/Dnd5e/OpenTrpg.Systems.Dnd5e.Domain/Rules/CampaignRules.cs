namespace OpenTrpg.Systems.Dnd5e.Domain.Rules;

public sealed class Dnd5eCampaignRules
{
    private Dnd5eCampaignRules()
    {
    }

    public Guid CampaignId { get; private set; }

    public bool StarterFeatsEnabled { get; private set; }

    public string OptionalRulesJson { get; private set; } = "[]";

    public IReadOnlyList<EnabledOptionalRule> OptionalRules => EnabledOptionalRule.ParseAll(OptionalRulesJson);

    public DateTimeOffset UpdatedAt { get; private set; }

    public static Dnd5eCampaignRules Create(Guid campaignId, DateTimeOffset now) => new()
    {
        CampaignId = campaignId,
        UpdatedAt = now,
    };

    public bool SetOptionalRules(IReadOnlyList<EnabledOptionalRule> rules, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(rules);
        var json = EnabledOptionalRule.Serialize(rules);
        if (json == OptionalRulesJson)
        {
            return false;
        }

        OptionalRulesJson = json;
        UpdatedAt = now;
        return true;
    }

    public bool SetStarterFeats(bool enabled, DateTimeOffset now)
    {
        if (StarterFeatsEnabled == enabled)
        {
            return false;
        }

        StarterFeatsEnabled = enabled;
        UpdatedAt = now;
        return true;
    }
}
