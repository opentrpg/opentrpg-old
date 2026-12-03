using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public static class CatalogErrors
{
    public static AppException ClassNotFound() => AppException.NotFound(Strings.CatalogClassNotFound);

    public static AppException RaceNotFound() => AppException.NotFound(Strings.CatalogRaceNotFound);

    public static AppException SpellNotFound() => AppException.NotFound(Strings.CatalogSpellNotFound);

    public static AppException CreatureNotFound() => AppException.NotFound(Strings.CatalogCreatureNotFound);

    public static AppException RuleNotFound() => AppException.NotFound(Strings.CatalogRuleNotFound);

    public static AppException ReferenceKindNotFound() => AppException.NotFound(Strings.CatalogReferenceKindNotFound);

    public static AppException ItemNotFound() => AppException.NotFound(Strings.CatalogItemNotFound);

    public static AppException FeatureNotFound() => AppException.NotFound(Strings.CatalogFeatureNotFound);

    public static AppException OptionNotFound() => AppException.NotFound(Strings.CatalogOptionNotFound);

    public static AppException SoundNotFound() => AppException.NotFound(Strings.CatalogSoundNotFound);

    public static AppException EquipmentCategoryNotFound() => AppException.NotFound(Strings.CatalogEquipmentCategoryNotFound);
}
