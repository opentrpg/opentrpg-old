using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public static class MoneyLimits
{
    public static string MoneyRangeMessage(ICurrencySystem currency) =>
        string.Format(Strings.CharacterMoneyOutOfRange, currency.Format(Character.MaxMoney));

    public static string PriceRangeMessage(ICurrencySystem currency) =>
        string.Format(Strings.ItemCostOutOfRange, currency.Format(ItemLimits.MaxCost));

    public static string DeltaRangeMessage(ICurrencySystem currency) =>
        string.Format(Strings.ItemMoneyDeltaOutOfRange, Character.MaxMoney, currency.Format(Character.MaxMoney));

    public static string StashTooHighMessage(ICurrencySystem currency) =>
        string.Format(Strings.ItemStashMoneyTooHigh, currency.Format(Campaign.MaxStashMoney));

    public static void EnsureCharacterCanReceive(Character character, long delta, ICurrencySystem currency)
    {
        if (delta > 0 && character.Money + delta > Character.MaxMoney)
        {
            throw AppException.Rejected(string.Format(Strings.CharacterMoneyTooHigh, currency.Format(Character.MaxMoney)));
        }
    }

    public static void EnsureStashCanReceive(Campaign campaign, long delta, ICurrencySystem currency)
    {
        if (delta > 0 && campaign.StashMoney + delta > Campaign.MaxStashMoney)
        {
            throw AppException.Rejected(StashTooHighMessage(currency));
        }
    }
}
