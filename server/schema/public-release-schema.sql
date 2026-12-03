CREATE TABLE public."AppReleases" (
    "Id" uuid NOT NULL,
    "Version" character varying(32) NOT NULL,
    "BuildNumber" integer NOT NULL,
    "FileId" uuid NOT NULL,
    "Notes" character varying(4000),
    "IsMandatory" boolean NOT NULL,
    "PublishedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."CampaignContentPacks" (
    "CampaignId" uuid NOT NULL,
    "PackId" character varying(60) NOT NULL,
    "EnabledAt" timestamp with time zone NOT NULL,
    "EnabledByUserId" uuid NOT NULL
);

CREATE TABLE public."CampaignDocuments" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "DocumentId" uuid NOT NULL,
    "Note" character varying(500),
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."CampaignInvitations" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "Role" character varying(16) NOT NULL,
    "InvitedByUserId" uuid NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."CampaignMembers" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "Role" character varying(16) NOT NULL,
    "JoinedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."Campaigns" (
    "Id" uuid NOT NULL,
    "Name" character varying(100) NOT NULL,
    "Description" character varying(2000) NOT NULL,
    "OwnerId" uuid NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "ReminderOffsetsMinutesJson" character varying(256) DEFAULT '[1440,120]'::character varying NOT NULL,
    "TimeZoneId" character varying(64) DEFAULT 'Europe/Madrid'::character varying NOT NULL,
    "PlayersCanTakeFromStash" boolean DEFAULT true NOT NULL,
    "StashCopperPieces" bigint DEFAULT 0 NOT NULL,
    "SystemId" character varying(32) DEFAULT 'dnd5e'::character varying NOT NULL
);

CREATE TABLE public."CatalogBackgrounds" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "FeatureName" character varying(200) NOT NULL,
    "FeatureDescription" text NOT NULL,
    "SkillProficiencies" text NOT NULL,
    "StartingEquipmentText" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "StartingEquipmentJson" text,
    "ChoicesJson" text,
    "OptionalTablesJson" text,
    "PersonalityJson" text
);

CREATE TABLE public."CatalogClassLevels" (
    "Index" character varying(100) NOT NULL,
    "ClassIndex" character varying(100) NOT NULL,
    "Level" integer NOT NULL,
    "ProfBonus" integer NOT NULL,
    "AbilityScoreBonuses" integer NOT NULL,
    "FeatureIndexes" text NOT NULL,
    "ClassSpecificJson" text NOT NULL,
    "CantripsKnown" integer,
    "SpellsKnown" integer,
    "SpellSlots" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL
);

CREATE TABLE public."CatalogClasses" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "HitDie" integer NOT NULL,
    "SavingThrows" text NOT NULL,
    "ProficiencyNames" text NOT NULL,
    "SpellcastingAbility" character varying(8),
    "IsSpellcaster" boolean NOT NULL,
    "SpellcastingLevel" integer NOT NULL,
    "IsPactCaster" boolean NOT NULL,
    "SubclassFlavor" character varying(200) NOT NULL,
    "StartingEquipmentText" text NOT NULL,
    "SkillChoicesJson" text DEFAULT ''::text NOT NULL,
    "StartingEquipmentJson" text,
    "Description" text DEFAULT '[]'::text NOT NULL,
    "MulticlassJson" text,
    "ResourcesJson" text,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "SpellListJson" text,
    "SpellcastingJson" text,
    "SubclassLevel" integer DEFAULT 0 NOT NULL,
    "CountsAsCasterLevel" boolean DEFAULT false NOT NULL,
    "IsAuxiliary" boolean DEFAULT false NOT NULL,
    "PrerequisitesJson" text,
    "PrerequisitesText" character varying(2000),
    "SaveDcsJson" text,
    "LocalizedNamesJson" text
);

CREATE TABLE public."CatalogConditions" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Description" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "LocalizedNamesJson" text
);

CREATE TABLE public."CatalogEquipmentCategories" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "ItemIndexes" text NOT NULL,
    "Source" character varying(60) NOT NULL
);

CREATE TABLE public."CatalogFeatures" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "ClassIndex" character varying(100) NOT NULL,
    "SubclassIndex" character varying(100),
    "Level" integer NOT NULL,
    "Description" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "ResourceJson" text,
    "CompanionJson" text,
    "ModifiersJson" text,
    "ItemEnhancementJson" text,
    "Trigger" character varying(160)
);

CREATE TABLE public."CatalogItemDescriptionOverrides" (
    "Source" character varying(60) NOT NULL,
    "ItemIndex" character varying(100) NOT NULL,
    "Description" text NOT NULL,
    "OriginalDescription" text NOT NULL,
    "ImportedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."CatalogLevelChoiceRules" (
    "Id" character varying(308) NOT NULL,
    "ClassIndex" character varying(100) NOT NULL,
    "SubclassIndex" character varying(100),
    "Level" integer NOT NULL,
    "Key" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Kind" character varying(32) NOT NULL,
    "SetId" character varying(100),
    "Choose" integer NOT NULL,
    "FromJson" text,
    "FilterJson" text,
    "Replaces" boolean NOT NULL,
    "Cumulative" boolean NOT NULL,
    "Note" character varying(2000) NOT NULL,
    "Source" character varying(60) NOT NULL,
    "After" character varying(100),
    "AlsoFromJson" text
);

CREATE TABLE public."CatalogOptionSets" (
    "SetId" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Source" character varying(60) NOT NULL
);

CREATE TABLE public."CatalogOptions" (
    "Index" character varying(100) NOT NULL,
    "SetId" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Description" text NOT NULL,
    "PrerequisitesText" character varying(2000),
    "PrerequisitesJson" text,
    "ModifiersJson" text NOT NULL,
    "AbilityIncreaseJson" text,
    "GrantsJson" text,
    "ResourceJson" text,
    "Source" character varying(60) NOT NULL,
    "CostJson" text,
    "Category" character varying(40),
    "ChoicesJson" text,
    "LevelChoicesJson" text,
    "CreationOnly" boolean DEFAULT false NOT NULL,
    "Starter" boolean DEFAULT false NOT NULL,
    "Repeatable" boolean DEFAULT false NOT NULL,
    "ItemEffectsJson" text,
    "Trigger" character varying(160)
);

CREATE TABLE public."CatalogRaceExtensions" (
    "Id" character varying(161) NOT NULL,
    "RaceIndex" character varying(100) NOT NULL,
    "TraitIndexes" text NOT NULL,
    "GrantsJson" text,
    "Source" character varying(60) NOT NULL,
    "HeightWeightJson" text
);

CREATE TABLE public."CatalogRaces" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Speed" integer NOT NULL,
    "Size" character varying(100) NOT NULL,
    "AbilityBonusesJson" text NOT NULL,
    "TraitIndexes" text NOT NULL,
    "Languages" text NOT NULL,
    "Age" text NOT NULL,
    "Alignment" text NOT NULL,
    "SizeDescription" text NOT NULL,
    "SubraceIndexes" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "ChoicesJson" text,
    "Resistances" text DEFAULT '[]'::text NOT NULL,
    "GrantsJson" text,
    "HeightWeightJson" text,
    "LocalizedNamesJson" text
);

CREATE TABLE public."CatalogRollTables" (
    "Source" character varying(60) NOT NULL,
    "Key" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Dice" character varying(8) NOT NULL,
    "ClassIndex" character varying(100),
    "SubclassIndex" character varying(100),
    "EntriesJson" text NOT NULL
);

CREATE TABLE public."CatalogSkills" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "AbilityIndex" character varying(8) NOT NULL,
    "Description" text NOT NULL
);

CREATE TABLE public."CatalogSpellTags" (
    "Tag" character varying(100) NOT NULL,
    "SpellIndex" character varying(100) NOT NULL,
    "Source" character varying(60) NOT NULL
);

CREATE TABLE public."CatalogSpells" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Level" integer NOT NULL,
    "School" character varying(100) NOT NULL,
    "CastingTime" character varying(100) NOT NULL,
    "Range" character varying(100) NOT NULL,
    "Components" text NOT NULL,
    "Material" text,
    "Duration" character varying(100) NOT NULL,
    "Concentration" boolean NOT NULL,
    "Ritual" boolean NOT NULL,
    "Description" text NOT NULL,
    "HigherLevel" text NOT NULL,
    "ClassIndexes" text NOT NULL,
    "SubclassIndexes" text NOT NULL,
    "AttackType" character varying(16),
    "DamageJson" text,
    "DcAbility" character varying(8),
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "Category" character varying(16) DEFAULT 'Utility'::character varying NOT NULL,
    "HealJson" text,
    "Trigger" character varying(160)
);

CREATE TABLE public."CatalogSubclassLevels" (
    "Index" character varying(100) NOT NULL,
    "SubclassIndex" character varying(100) NOT NULL,
    "Level" integer NOT NULL,
    "FeatureIndexes" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "GrantsJson" text
);

CREATE TABLE public."CatalogSubclasses" (
    "Index" character varying(100) NOT NULL,
    "ClassIndex" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Flavor" character varying(200) NOT NULL,
    "Description" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "SpellcastingJson" text,
    "ExpandedSpellListJson" text,
    "PrerequisitesJson" text,
    "PrerequisitesText" character varying(2000),
    "LocalizedNamesJson" text
);

CREATE TABLE public."CatalogSubraces" (
    "Index" character varying(100) NOT NULL,
    "RaceIndex" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Description" text NOT NULL,
    "AbilityBonusesJson" text NOT NULL,
    "TraitIndexes" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "ChoicesJson" text,
    "Resistances" text DEFAULT '[]'::text NOT NULL,
    "GrantsJson" text,
    "Speed" integer,
    "HeightWeightJson" text,
    "LocalizedNamesJson" text
);

CREATE TABLE public."CatalogTraits" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Description" text NOT NULL,
    "RaceIndexes" text NOT NULL,
    "SubraceIndexes" text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "ResourceJson" text
);

CREATE TABLE public."CatalogTrinkets" (
    "Source" character varying(60) NOT NULL,
    "Roll" integer NOT NULL,
    "ItemIndex" character varying(100) NOT NULL
);

CREATE TABLE public."ChangeRequests" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "RequestedByUserId" uuid NOT NULL,
    "Type" character varying(16) NOT NULL,
    "PayloadJson" text NOT NULL,
    "Status" character varying(16) NOT NULL,
    "ResolvedByUserId" uuid,
    "ResolvedAt" timestamp with time zone,
    "Comment" character varying(1000),
    "CreatedAt" timestamp with time zone NOT NULL,
    "BeforeJson" text
);

CREATE TABLE public."CharacterChoices" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "Level" integer NOT NULL,
    "ClassIndex" character varying(100),
    "Key" character varying(100) NOT NULL,
    "SelectedJson" text NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."CharacterClassLevels" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "ClassIndex" character varying(100) NOT NULL,
    "SubclassIndex" character varying(100),
    "Level" integer NOT NULL,
    "Order" integer NOT NULL
);

CREATE TABLE public."CharacterCompanions" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "BeastIndex" character varying(100) NOT NULL,
    "Name" character varying(100) NOT NULL,
    "HitPointsCurrent" integer NOT NULL,
    "HitPointsMaxOverride" integer,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."CharacterItems" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "TemplateId" uuid,
    "Quantity" integer NOT NULL,
    "Equipped" boolean NOT NULL,
    "Attuned" boolean NOT NULL,
    "Charges" integer,
    "ChargesMax" integer,
    "SortOrder" integer NOT NULL,
    "Notes" character varying(2000),
    "OverrideName" character varying(200),
    "OverrideDescription" text,
    "OverrideCategory" character varying(32),
    "OverrideDamageDice" character varying(32),
    "OverrideDamageType" character varying(32),
    "OverrideVersatileDice" character varying(32),
    "OverrideProperties" text,
    "OverrideRangeNormal" integer,
    "OverrideRangeLong" integer,
    "OverrideArmorClassBase" integer,
    "OverrideAddDexModifier" boolean,
    "OverrideMaxDexBonus" integer,
    "OverrideStrengthMinimum" integer,
    "OverrideStealthDisadvantage" boolean,
    "OverrideWeightLb" numeric(10,2),
    "OverrideRarity" character varying(16),
    "OverrideRequiresAttunement" boolean,
    "OverrideAttackBonus" integer,
    "OverrideDamageBonus" integer,
    "OverrideEffects" text,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "OverrideModifiers" text
);

CREATE TABLE public."CharacterOverrides" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "Field" character varying(132) NOT NULL,
    "Value" integer NOT NULL,
    "Note" character varying(500)
);

CREATE TABLE public."CharacterProficiencies" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "Type" character varying(16) NOT NULL,
    "Key" character varying(100) NOT NULL,
    "Expertise" boolean NOT NULL,
    "Source" character varying(16) NOT NULL
);

CREATE TABLE public."CharacterResources" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "Key" character varying(100),
    "Name" character varying(100) NOT NULL,
    "Max" integer NOT NULL,
    "Used" integer NOT NULL,
    "Recharge" character varying(16) NOT NULL,
    "IsAuto" boolean NOT NULL,
    "RollCount" integer,
    "RollDie" integer,
    "RollRest" character varying(16),
    "RollsJson" text DEFAULT '[]'::text NOT NULL,
    "RollsPending" boolean DEFAULT false NOT NULL
);

CREATE TABLE public."CharacterSpellSlots" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "Level" integer NOT NULL,
    "Used" integer NOT NULL
);

CREATE TABLE public."CharacterSpells" (
    "Id" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "SpellIndex" character varying(100) NOT NULL,
    "ClassIndex" character varying(100) NOT NULL,
    "IsPrepared" boolean NOT NULL,
    "AlwaysPrepared" boolean NOT NULL
);

CREATE TABLE public."Characters" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "OwnerUserId" uuid,
    "Name" character varying(100) NOT NULL,
    "Status" character varying(16) NOT NULL,
    "CopperPieces" integer NOT NULL,
    "Notes" text NOT NULL,
    "Backstory" text NOT NULL,
    "PortraitFileId" uuid,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "Version" integer DEFAULT 0 NOT NULL,
    "Bonds" character varying(1000) DEFAULT ''::character varying NOT NULL,
    "Flaws" character varying(1000) DEFAULT ''::character varying NOT NULL,
    "Ideals" character varying(1000) DEFAULT ''::character varying NOT NULL,
    "PersonalityTraits" character varying(1000) DEFAULT ''::character varying NOT NULL,
    "HeightInches" integer,
    "WeightPounds" integer,
    "PreviousOwnerName" character varying(100)
);

CREATE TABLE public."ContentPacks" (
    "Id" character varying(60) NOT NULL,
    "SystemId" character varying(32) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Version" character varying(40) NOT NULL,
    "FormatVersion" integer NOT NULL,
    "IsBase" boolean NOT NULL,
    "ImportedAt" timestamp with time zone NOT NULL,
    "CountsJson" text NOT NULL,
    "Requires" text NOT NULL
);

CREATE TABLE public."DirectMessages" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "SenderUserId" uuid NOT NULL,
    "RecipientUserId" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "Body" character varying(2000) NOT NULL,
    "SentAt" timestamp with time zone NOT NULL,
    "ReadAt" timestamp with time zone,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."Dnd5eCampaignRules" (
    "CampaignId" uuid NOT NULL,
    "StarterFeatsEnabled" boolean NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."Dnd5eCharacters" (
    "CharacterId" uuid NOT NULL,
    "RaceIndex" character varying(100),
    "SubraceIndex" character varying(100),
    "BackgroundIndex" character varying(100),
    "Alignment" character varying(50),
    "ApplyRacialBonuses" boolean NOT NULL,
    "HpMode" character varying(16) NOT NULL,
    "BaseStr" integer NOT NULL,
    "BaseDex" integer NOT NULL,
    "BaseCon" integer NOT NULL,
    "BaseInt" integer NOT NULL,
    "BaseWis" integer NOT NULL,
    "BaseCha" integer NOT NULL,
    "HitPointsCurrent" integer NOT NULL,
    "TemporaryHitPoints" integer NOT NULL,
    "DeathSaveSuccesses" integer NOT NULL,
    "DeathSaveFailures" integer NOT NULL,
    "ExhaustionLevel" integer NOT NULL,
    "ConditionsJson" text NOT NULL,
    "ConcentratingOnSpellIndex" character varying(100),
    "Inspiration" boolean NOT NULL,
    "HitDiceUsedJson" text NOT NULL,
    "BackgroundDetail" character varying(200) NOT NULL,
    "PendingLevelUpTo" integer,
    "LevelGrantedByUserId" uuid,
    "LevelGrantedAt" timestamp with time zone,
    "SpellPreparationPending" boolean NOT NULL,
    "SpellPreparationReason" character varying(16),
    "ItemEnhancementsJson" text DEFAULT '{}'::text NOT NULL,
    "DesperationPoints" integer DEFAULT 0 NOT NULL,
    "InspirationPoints" integer DEFAULT 0 NOT NULL
);

CREATE TABLE public."Dnd5eCreatures" (
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Type" character varying(40) NOT NULL,
    "Subtype" character varying(200),
    "Size" character varying(16) NOT NULL,
    "ChallengeRating" double precision NOT NULL,
    "DataJson" text NOT NULL,
    "Source" character varying(60) NOT NULL
);

CREATE TABLE public."Dnd5eEncounterCombatants" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "Kind" character varying(20) NOT NULL,
    "CharacterId" uuid,
    "CreatureIndex" character varying(100),
    "Name" character varying(80) NOT NULL,
    "Initiative" integer,
    "InitiativeBonus" integer NOT NULL,
    "Attitude" character varying(20) NOT NULL,
    "PortraitFileId" uuid,
    "ArmorClass" integer NOT NULL,
    "HitPointsMax" integer NOT NULL,
    "HitPointsCurrent" integer NOT NULL,
    "TemporaryHitPoints" integer NOT NULL,
    "SortOrder" integer NOT NULL
);

CREATE TABLE public."Dnd5eEncounters" (
    "CampaignId" uuid NOT NULL,
    "Round" integer NOT NULL,
    "ActiveCombatantId" uuid,
    "UpdatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."Dnd5eReferenceEntries" (
    "Kind" character varying(40) NOT NULL,
    "Index" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "DescriptionJson" text NOT NULL,
    "Source" character varying(60) NOT NULL
);

CREATE TABLE public."Dnd5eRules" (
    "Index" character varying(100) NOT NULL,
    "Title" character varying(200) NOT NULL,
    "Category" character varying(40) NOT NULL,
    "Body" text NOT NULL,
    "Tags" text NOT NULL,
    "Source" character varying(60) NOT NULL
);

CREATE TABLE public."GameSessions" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "Number" integer NOT NULL,
    "Title" character varying(200) NOT NULL,
    "StartsAt" timestamp with time zone NOT NULL,
    "DurationMinutes" integer,
    "Location" character varying(200),
    "Notes" text,
    "SummaryMarkdown" text,
    "SummaryUpdatedAt" timestamp with time zone,
    "Status" character varying(16) NOT NULL,
    "CreatedByUserId" uuid NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."ItemTemplates" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid,
    "Index" character varying(100),
    "Name" character varying(200) NOT NULL,
    "Category" character varying(32) NOT NULL,
    "Subcategory" character varying(100) NOT NULL,
    "Rarity" character varying(16),
    "RequiresAttunement" boolean NOT NULL,
    "CostCp" integer,
    "WeightLb" numeric(10,2),
    "DamageDice" character varying(32),
    "DamageType" character varying(32),
    "VersatileDice" character varying(32),
    "Properties" text NOT NULL,
    "RangeNormal" integer,
    "RangeLong" integer,
    "ArmorClassBase" integer,
    "AddDexModifier" boolean,
    "MaxDexBonus" integer,
    "StrengthMinimum" integer,
    "StealthDisadvantage" boolean NOT NULL,
    "Description" text NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "Effects" text DEFAULT '[]'::text NOT NULL,
    "Modifiers" text DEFAULT '[]'::text NOT NULL,
    "Source" character varying(60) DEFAULT 'srd'::character varying NOT NULL,
    "SystemDataJson" text,
    "PropertyTags" text DEFAULT ''::text NOT NULL,
    "LocalizedNamesJson" text
);

CREATE TABLE public."LibraryDocuments" (
    "Id" uuid NOT NULL,
    "Title" character varying(200) NOT NULL,
    "Description" character varying(2000),
    "Category" character varying(16) NOT NULL,
    "FileId" uuid NOT NULL,
    "PageCount" integer,
    "IsSystem" boolean NOT NULL,
    "UploadedByUserId" uuid,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."LoreAttachments" (
    "Id" uuid NOT NULL,
    "LoreEntryId" uuid NOT NULL,
    "FileId" uuid NOT NULL,
    "Caption" character varying(200),
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."LoreEntries" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "Title" character varying(200) NOT NULL,
    "Slug" character varying(100) NOT NULL,
    "Category" character varying(16) NOT NULL,
    "ContentMarkdown" text NOT NULL,
    "Visibility" character varying(16) NOT NULL,
    "ParentId" uuid,
    "SortOrder" integer NOT NULL,
    "CoverFileId" uuid,
    "CreatedByUserId" uuid NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."MapFogs" (
    "MapId" uuid NOT NULL,
    "WidthPx" integer NOT NULL,
    "HeightPx" integer NOT NULL,
    "Png" bytea NOT NULL
);

CREATE TABLE public."MapPins" (
    "Id" uuid NOT NULL,
    "MapId" uuid NOT NULL,
    "X" double precision NOT NULL,
    "Y" double precision NOT NULL,
    "Title" character varying(100) NOT NULL,
    "Note" text NOT NULL,
    "Icon" character varying(16) NOT NULL,
    "Color" character varying(9),
    "LoreEntryId" uuid,
    "Visibility" character varying(16) NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "LabelOffsetX" double precision,
    "LabelOffsetY" double precision,
    "LinkedMapId" uuid
);

CREATE TABLE public."Maps" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "Name" character varying(100) NOT NULL,
    "FileId" uuid NOT NULL,
    "WidthPx" integer NOT NULL,
    "HeightPx" integer NOT NULL,
    "Visibility" character varying(16) NOT NULL,
    "SortOrder" integer NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "FogRevision" integer DEFAULT 0 NOT NULL,
    "HasFog" boolean DEFAULT false NOT NULL
);

CREATE TABLE public."OwnershipTransfers" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "FromUserId" uuid NOT NULL,
    "ToUserId" uuid NOT NULL,
    "PreviousOwnerNewRole" character varying(16) NOT NULL,
    "TransferredAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."PartyStashItems" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "TemplateId" uuid,
    "OverrideName" character varying(200),
    "OverrideDescription" text,
    "OverrideCategory" character varying(32),
    "OverrideDamageDice" character varying(32),
    "OverrideDamageType" character varying(32),
    "OverrideVersatileDice" character varying(32),
    "OverrideProperties" text,
    "OverrideRangeNormal" integer,
    "OverrideRangeLong" integer,
    "OverrideArmorClassBase" integer,
    "OverrideAddDexModifier" boolean,
    "OverrideMaxDexBonus" integer,
    "OverrideStrengthMinimum" integer,
    "OverrideStealthDisadvantage" boolean,
    "OverrideWeightLb" numeric(10,2),
    "OverrideRarity" character varying(16),
    "OverrideRequiresAttunement" boolean,
    "OverrideAttackBonus" integer,
    "OverrideDamageBonus" integer,
    "OverrideEffects" text,
    "OverrideModifiers" text,
    "Quantity" integer NOT NULL,
    "Charges" integer,
    "ChargesMax" integer,
    "Notes" character varying(2000),
    "AddedAt" timestamp with time zone NOT NULL,
    "AddedByUserId" uuid NOT NULL,
    "Version" integer NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."PasswordTokens" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "TokenHash" character varying(64) NOT NULL,
    "Purpose" character varying(16) NOT NULL,
    "ExpiresAt" timestamp with time zone NOT NULL,
    "UsedAt" timestamp with time zone,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."RefreshTokens" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "TokenHash" character varying(64) NOT NULL,
    "ExpiresAt" timestamp with time zone NOT NULL,
    "RevokedAt" timestamp with time zone,
    "ReplacedByTokenHash" character varying(64),
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."Reminders" (
    "Id" uuid NOT NULL,
    "SessionId" uuid NOT NULL,
    "OffsetMinutes" integer NOT NULL,
    "SendAt" timestamp with time zone NOT NULL,
    "SentAt" timestamp with time zone,
    "Attempts" integer NOT NULL,
    "LastAttemptAt" timestamp with time zone,
    "FailedAt" timestamp with time zone,
    "LastError" character varying(500)
);

CREATE TABLE public."RestRequests" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "CharacterId" uuid NOT NULL,
    "RequestedByUserId" uuid NOT NULL,
    "Kind" character varying(16) NOT NULL,
    "PayloadJson" text NOT NULL,
    "Status" character varying(16) NOT NULL,
    "RequestedAt" timestamp with time zone NOT NULL,
    "ResolvedByUserId" uuid,
    "ResolvedAt" timestamp with time zone,
    "Comment" character varying(1000),
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."SessionRsvps" (
    "Id" uuid NOT NULL,
    "SessionId" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "Status" character varying(16) NOT NULL,
    "Comment" character varying(500),
    "UpdatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."ShopItems" (
    "Id" uuid NOT NULL,
    "ShopId" uuid NOT NULL,
    "TemplateId" uuid,
    "OverrideName" character varying(200),
    "OverrideDescription" text,
    "OverrideCategory" character varying(32),
    "OverrideDamageDice" character varying(32),
    "OverrideDamageType" character varying(32),
    "OverrideVersatileDice" character varying(32),
    "OverrideProperties" text,
    "OverrideRangeNormal" integer,
    "OverrideRangeLong" integer,
    "OverrideArmorClassBase" integer,
    "OverrideAddDexModifier" boolean,
    "OverrideMaxDexBonus" integer,
    "OverrideStrengthMinimum" integer,
    "OverrideStealthDisadvantage" boolean,
    "OverrideWeightLb" numeric(10,2),
    "OverrideRarity" character varying(16),
    "OverrideRequiresAttunement" boolean,
    "OverrideAttackBonus" integer,
    "OverrideDamageBonus" integer,
    "OverrideEffects" text,
    "PriceCp" integer NOT NULL,
    "Stock" integer,
    "SortOrder" integer NOT NULL,
    "Version" integer NOT NULL,
    "OverrideModifiers" text
);

CREATE TABLE public."Shops" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "Name" character varying(100) NOT NULL,
    "Description" character varying(5000),
    "IsOpen" boolean NOT NULL,
    "BuybackPercent" integer NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."StoredFiles" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid,
    "OwnerUserId" uuid,
    "FileName" character varying(255) NOT NULL,
    "ContentType" character varying(100) NOT NULL,
    "SizeBytes" bigint NOT NULL,
    "Sha256" character varying(64) NOT NULL,
    "Kind" character varying(32) NOT NULL,
    "StoragePath" character varying(400) NOT NULL,
    "WidthPx" integer,
    "HeightPx" integer,
    "CreatedAt" timestamp with time zone NOT NULL
);

CREATE TABLE public."Transactions" (
    "Id" uuid NOT NULL,
    "CampaignId" uuid NOT NULL,
    "ShopId" uuid,
    "CharacterId" uuid,
    "Type" character varying(16) NOT NULL,
    "ItemName" character varying(200) NOT NULL,
    "Quantity" integer NOT NULL,
    "TotalCp" integer NOT NULL,
    "At" timestamp with time zone NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "ActorUserId" uuid
);

CREATE TABLE public."Users" (
    "Id" uuid NOT NULL,
    "Email" character varying(254) NOT NULL,
    "DisplayName" character varying(100) NOT NULL,
    "PasswordHash" character varying(512),
    "Role" character varying(16) NOT NULL,
    "IsActive" boolean NOT NULL,
    "LastLoginAt" timestamp with time zone,
    "CreatedAt" timestamp with time zone NOT NULL,
    "NotificationsEnabled" boolean DEFAULT true NOT NULL
);

CREATE TABLE public."__EFMigrationsHistory" (
    "MigrationId" character varying(150) NOT NULL,
    "ProductVersion" character varying(32) NOT NULL
);

ALTER TABLE ONLY public."AppReleases"
    ADD CONSTRAINT "PK_AppReleases" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CampaignContentPacks"
    ADD CONSTRAINT "PK_CampaignContentPacks" PRIMARY KEY ("CampaignId", "PackId");

ALTER TABLE ONLY public."CampaignDocuments"
    ADD CONSTRAINT "PK_CampaignDocuments" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CampaignInvitations"
    ADD CONSTRAINT "PK_CampaignInvitations" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CampaignMembers"
    ADD CONSTRAINT "PK_CampaignMembers" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Campaigns"
    ADD CONSTRAINT "PK_Campaigns" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CatalogBackgrounds"
    ADD CONSTRAINT "PK_CatalogBackgrounds" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogClassLevels"
    ADD CONSTRAINT "PK_CatalogClassLevels" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogClasses"
    ADD CONSTRAINT "PK_CatalogClasses" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogConditions"
    ADD CONSTRAINT "PK_CatalogConditions" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogEquipmentCategories"
    ADD CONSTRAINT "PK_CatalogEquipmentCategories" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogFeatures"
    ADD CONSTRAINT "PK_CatalogFeatures" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogItemDescriptionOverrides"
    ADD CONSTRAINT "PK_CatalogItemDescriptionOverrides" PRIMARY KEY ("Source", "ItemIndex");

ALTER TABLE ONLY public."CatalogLevelChoiceRules"
    ADD CONSTRAINT "PK_CatalogLevelChoiceRules" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CatalogOptionSets"
    ADD CONSTRAINT "PK_CatalogOptionSets" PRIMARY KEY ("SetId");

ALTER TABLE ONLY public."CatalogOptions"
    ADD CONSTRAINT "PK_CatalogOptions" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogRaceExtensions"
    ADD CONSTRAINT "PK_CatalogRaceExtensions" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CatalogRaces"
    ADD CONSTRAINT "PK_CatalogRaces" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogRollTables"
    ADD CONSTRAINT "PK_CatalogRollTables" PRIMARY KEY ("Source", "Key");

ALTER TABLE ONLY public."CatalogSkills"
    ADD CONSTRAINT "PK_CatalogSkills" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogSpellTags"
    ADD CONSTRAINT "PK_CatalogSpellTags" PRIMARY KEY ("Source", "Tag", "SpellIndex");

ALTER TABLE ONLY public."CatalogSpells"
    ADD CONSTRAINT "PK_CatalogSpells" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogSubclassLevels"
    ADD CONSTRAINT "PK_CatalogSubclassLevels" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogSubclasses"
    ADD CONSTRAINT "PK_CatalogSubclasses" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogSubraces"
    ADD CONSTRAINT "PK_CatalogSubraces" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogTraits"
    ADD CONSTRAINT "PK_CatalogTraits" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."CatalogTrinkets"
    ADD CONSTRAINT "PK_CatalogTrinkets" PRIMARY KEY ("Source", "Roll");

ALTER TABLE ONLY public."ChangeRequests"
    ADD CONSTRAINT "PK_ChangeRequests" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterChoices"
    ADD CONSTRAINT "PK_CharacterChoices" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterClassLevels"
    ADD CONSTRAINT "PK_CharacterClassLevels" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterCompanions"
    ADD CONSTRAINT "PK_CharacterCompanions" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterItems"
    ADD CONSTRAINT "PK_CharacterItems" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterOverrides"
    ADD CONSTRAINT "PK_CharacterOverrides" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterProficiencies"
    ADD CONSTRAINT "PK_CharacterProficiencies" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterResources"
    ADD CONSTRAINT "PK_CharacterResources" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterSpellSlots"
    ADD CONSTRAINT "PK_CharacterSpellSlots" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."CharacterSpells"
    ADD CONSTRAINT "PK_CharacterSpells" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Characters"
    ADD CONSTRAINT "PK_Characters" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."ContentPacks"
    ADD CONSTRAINT "PK_ContentPacks" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."DirectMessages"
    ADD CONSTRAINT "PK_DirectMessages" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Dnd5eCampaignRules"
    ADD CONSTRAINT "PK_Dnd5eCampaignRules" PRIMARY KEY ("CampaignId");

ALTER TABLE ONLY public."Dnd5eCharacters"
    ADD CONSTRAINT "PK_Dnd5eCharacters" PRIMARY KEY ("CharacterId");

ALTER TABLE ONLY public."Dnd5eCreatures"
    ADD CONSTRAINT "PK_Dnd5eCreatures" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."Dnd5eEncounterCombatants"
    ADD CONSTRAINT "PK_Dnd5eEncounterCombatants" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Dnd5eEncounters"
    ADD CONSTRAINT "PK_Dnd5eEncounters" PRIMARY KEY ("CampaignId");

ALTER TABLE ONLY public."Dnd5eReferenceEntries"
    ADD CONSTRAINT "PK_Dnd5eReferenceEntries" PRIMARY KEY ("Kind", "Index");

ALTER TABLE ONLY public."Dnd5eRules"
    ADD CONSTRAINT "PK_Dnd5eRules" PRIMARY KEY ("Index");

ALTER TABLE ONLY public."GameSessions"
    ADD CONSTRAINT "PK_GameSessions" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."ItemTemplates"
    ADD CONSTRAINT "PK_ItemTemplates" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."LibraryDocuments"
    ADD CONSTRAINT "PK_LibraryDocuments" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."LoreAttachments"
    ADD CONSTRAINT "PK_LoreAttachments" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."LoreEntries"
    ADD CONSTRAINT "PK_LoreEntries" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."MapFogs"
    ADD CONSTRAINT "PK_MapFogs" PRIMARY KEY ("MapId");

ALTER TABLE ONLY public."MapPins"
    ADD CONSTRAINT "PK_MapPins" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Maps"
    ADD CONSTRAINT "PK_Maps" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."OwnershipTransfers"
    ADD CONSTRAINT "PK_OwnershipTransfers" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."PartyStashItems"
    ADD CONSTRAINT "PK_PartyStashItems" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."PasswordTokens"
    ADD CONSTRAINT "PK_PasswordTokens" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."RefreshTokens"
    ADD CONSTRAINT "PK_RefreshTokens" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Reminders"
    ADD CONSTRAINT "PK_Reminders" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."RestRequests"
    ADD CONSTRAINT "PK_RestRequests" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."SessionRsvps"
    ADD CONSTRAINT "PK_SessionRsvps" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."ShopItems"
    ADD CONSTRAINT "PK_ShopItems" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Shops"
    ADD CONSTRAINT "PK_Shops" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."StoredFiles"
    ADD CONSTRAINT "PK_StoredFiles" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Transactions"
    ADD CONSTRAINT "PK_Transactions" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."Users"
    ADD CONSTRAINT "PK_Users" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."__EFMigrationsHistory"
    ADD CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY ("MigrationId");

CREATE UNIQUE INDEX "IX_AppReleases_BuildNumber" ON public."AppReleases" USING btree ("BuildNumber");

CREATE INDEX "IX_AppReleases_FileId" ON public."AppReleases" USING btree ("FileId");

CREATE UNIQUE INDEX "IX_AppReleases_Version" ON public."AppReleases" USING btree ("Version");

CREATE INDEX "IX_CampaignContentPacks_PackId" ON public."CampaignContentPacks" USING btree ("PackId");

CREATE UNIQUE INDEX "IX_CampaignDocuments_CampaignId_DocumentId" ON public."CampaignDocuments" USING btree ("CampaignId", "DocumentId");

CREATE INDEX "IX_CampaignDocuments_DocumentId" ON public."CampaignDocuments" USING btree ("DocumentId");

CREATE UNIQUE INDEX "IX_CampaignInvitations_CampaignId_UserId" ON public."CampaignInvitations" USING btree ("CampaignId", "UserId");

CREATE INDEX "IX_CampaignInvitations_InvitedByUserId" ON public."CampaignInvitations" USING btree ("InvitedByUserId");

CREATE INDEX "IX_CampaignInvitations_UserId" ON public."CampaignInvitations" USING btree ("UserId");

CREATE UNIQUE INDEX "IX_CampaignMembers_CampaignId_UserId" ON public."CampaignMembers" USING btree ("CampaignId", "UserId");

CREATE INDEX "IX_CampaignMembers_UserId" ON public."CampaignMembers" USING btree ("UserId");

CREATE INDEX "IX_Campaigns_OwnerId" ON public."Campaigns" USING btree ("OwnerId");

CREATE INDEX "IX_CatalogBackgrounds_Name" ON public."CatalogBackgrounds" USING btree ("Name");

CREATE INDEX "IX_CatalogBackgrounds_Source" ON public."CatalogBackgrounds" USING btree ("Source");

CREATE UNIQUE INDEX "IX_CatalogClassLevels_ClassIndex_Level" ON public."CatalogClassLevels" USING btree ("ClassIndex", "Level");

CREATE INDEX "IX_CatalogClassLevels_Source" ON public."CatalogClassLevels" USING btree ("Source");

CREATE INDEX "IX_CatalogClasses_Name" ON public."CatalogClasses" USING btree ("Name");

CREATE INDEX "IX_CatalogClasses_Source" ON public."CatalogClasses" USING btree ("Source");

CREATE INDEX "IX_CatalogConditions_Name" ON public."CatalogConditions" USING btree ("Name");

CREATE INDEX "IX_CatalogConditions_Source" ON public."CatalogConditions" USING btree ("Source");

CREATE INDEX "IX_CatalogEquipmentCategories_Source" ON public."CatalogEquipmentCategories" USING btree ("Source");

CREATE INDEX "IX_CatalogFeatures_ClassIndex_Level" ON public."CatalogFeatures" USING btree ("ClassIndex", "Level");

CREATE INDEX "IX_CatalogFeatures_Name" ON public."CatalogFeatures" USING btree ("Name");

CREATE INDEX "IX_CatalogFeatures_Source" ON public."CatalogFeatures" USING btree ("Source");

CREATE INDEX "IX_CatalogFeatures_SubclassIndex" ON public."CatalogFeatures" USING btree ("SubclassIndex");

CREATE INDEX "IX_CatalogItemDescriptionOverrides_ItemIndex" ON public."CatalogItemDescriptionOverrides" USING btree ("ItemIndex");

CREATE INDEX "IX_CatalogLevelChoiceRules_ClassIndex_Level" ON public."CatalogLevelChoiceRules" USING btree ("ClassIndex", "Level");

CREATE INDEX "IX_CatalogLevelChoiceRules_Source" ON public."CatalogLevelChoiceRules" USING btree ("Source");

CREATE INDEX "IX_CatalogOptionSets_Source" ON public."CatalogOptionSets" USING btree ("Source");

CREATE INDEX "IX_CatalogOptions_SetId" ON public."CatalogOptions" USING btree ("SetId");

CREATE INDEX "IX_CatalogOptions_Source" ON public."CatalogOptions" USING btree ("Source");

CREATE INDEX "IX_CatalogRaceExtensions_RaceIndex" ON public."CatalogRaceExtensions" USING btree ("RaceIndex");

CREATE INDEX "IX_CatalogRaceExtensions_Source" ON public."CatalogRaceExtensions" USING btree ("Source");

CREATE INDEX "IX_CatalogRaces_Name" ON public."CatalogRaces" USING btree ("Name");

CREATE INDEX "IX_CatalogRaces_Source" ON public."CatalogRaces" USING btree ("Source");

CREATE INDEX "IX_CatalogRollTables_SubclassIndex" ON public."CatalogRollTables" USING btree ("SubclassIndex");

CREATE INDEX "IX_CatalogSkills_Name" ON public."CatalogSkills" USING btree ("Name");

CREATE INDEX "IX_CatalogSpellTags_SpellIndex" ON public."CatalogSpellTags" USING btree ("SpellIndex");

CREATE INDEX "IX_CatalogSpells_Level" ON public."CatalogSpells" USING btree ("Level");

CREATE INDEX "IX_CatalogSpells_Name" ON public."CatalogSpells" USING btree ("Name");

CREATE INDEX "IX_CatalogSpells_Source" ON public."CatalogSpells" USING btree ("Source");

CREATE INDEX "IX_CatalogSubclassLevels_Source" ON public."CatalogSubclassLevels" USING btree ("Source");

CREATE UNIQUE INDEX "IX_CatalogSubclassLevels_SubclassIndex_Level" ON public."CatalogSubclassLevels" USING btree ("SubclassIndex", "Level");

CREATE INDEX "IX_CatalogSubclasses_ClassIndex" ON public."CatalogSubclasses" USING btree ("ClassIndex");

CREATE INDEX "IX_CatalogSubclasses_Name" ON public."CatalogSubclasses" USING btree ("Name");

CREATE INDEX "IX_CatalogSubclasses_Source" ON public."CatalogSubclasses" USING btree ("Source");

CREATE INDEX "IX_CatalogSubraces_Name" ON public."CatalogSubraces" USING btree ("Name");

CREATE INDEX "IX_CatalogSubraces_RaceIndex" ON public."CatalogSubraces" USING btree ("RaceIndex");

CREATE INDEX "IX_CatalogSubraces_Source" ON public."CatalogSubraces" USING btree ("Source");

CREATE INDEX "IX_CatalogTraits_Name" ON public."CatalogTraits" USING btree ("Name");

CREATE INDEX "IX_CatalogTraits_Source" ON public."CatalogTraits" USING btree ("Source");

CREATE INDEX "IX_ChangeRequests_CampaignId_Status" ON public."ChangeRequests" USING btree ("CampaignId", "Status");

CREATE INDEX "IX_ChangeRequests_CharacterId_Status" ON public."ChangeRequests" USING btree ("CharacterId", "Status");

CREATE INDEX "IX_ChangeRequests_RequestedByUserId" ON public."ChangeRequests" USING btree ("RequestedByUserId");

CREATE INDEX "IX_ChangeRequests_ResolvedByUserId" ON public."ChangeRequests" USING btree ("ResolvedByUserId");

CREATE INDEX "IX_CharacterChoices_CharacterId_ClassIndex_Key" ON public."CharacterChoices" USING btree ("CharacterId", "ClassIndex", "Key");

CREATE UNIQUE INDEX "IX_CharacterClassLevels_CharacterId_ClassIndex" ON public."CharacterClassLevels" USING btree ("CharacterId", "ClassIndex");

CREATE INDEX "IX_CharacterCompanions_CharacterId" ON public."CharacterCompanions" USING btree ("CharacterId");

CREATE INDEX "IX_CharacterItems_CampaignId" ON public."CharacterItems" USING btree ("CampaignId");

CREATE INDEX "IX_CharacterItems_CharacterId" ON public."CharacterItems" USING btree ("CharacterId");

CREATE INDEX "IX_CharacterItems_TemplateId" ON public."CharacterItems" USING btree ("TemplateId");

CREATE UNIQUE INDEX "IX_CharacterOverrides_CharacterId_Field" ON public."CharacterOverrides" USING btree ("CharacterId", "Field");

CREATE UNIQUE INDEX "IX_CharacterProficiencies_CharacterId_Type_Key" ON public."CharacterProficiencies" USING btree ("CharacterId", "Type", "Key");

CREATE INDEX "IX_CharacterResources_CharacterId" ON public."CharacterResources" USING btree ("CharacterId");

CREATE UNIQUE INDEX "IX_CharacterSpellSlots_CharacterId_Level" ON public."CharacterSpellSlots" USING btree ("CharacterId", "Level");

CREATE UNIQUE INDEX "IX_CharacterSpells_CharacterId_SpellIndex_ClassIndex" ON public."CharacterSpells" USING btree ("CharacterId", "SpellIndex", "ClassIndex");

CREATE INDEX "IX_Characters_CampaignId" ON public."Characters" USING btree ("CampaignId");

CREATE INDEX "IX_Characters_OwnerUserId" ON public."Characters" USING btree ("OwnerUserId");

CREATE INDEX "IX_Characters_PortraitFileId" ON public."Characters" USING btree ("PortraitFileId");

CREATE INDEX "IX_ContentPacks_SystemId" ON public."ContentPacks" USING btree ("SystemId");

CREATE INDEX "IX_DirectMessages_CampaignId_RecipientUserId_ReadAt" ON public."DirectMessages" USING btree ("CampaignId", "RecipientUserId", "ReadAt");

CREATE INDEX "IX_DirectMessages_CampaignId_SenderUserId" ON public."DirectMessages" USING btree ("CampaignId", "SenderUserId");

CREATE INDEX "IX_DirectMessages_CharacterId" ON public."DirectMessages" USING btree ("CharacterId");

CREATE INDEX "IX_DirectMessages_RecipientUserId" ON public."DirectMessages" USING btree ("RecipientUserId");

CREATE INDEX "IX_DirectMessages_SenderUserId" ON public."DirectMessages" USING btree ("SenderUserId");

CREATE INDEX "IX_Dnd5eCharacters_LevelGrantedByUserId" ON public."Dnd5eCharacters" USING btree ("LevelGrantedByUserId");

CREATE INDEX "IX_Dnd5eCreatures_Name" ON public."Dnd5eCreatures" USING btree ("Name");

CREATE INDEX "IX_Dnd5eCreatures_Source" ON public."Dnd5eCreatures" USING btree ("Source");

CREATE INDEX "IX_Dnd5eCreatures_Type" ON public."Dnd5eCreatures" USING btree ("Type");

CREATE INDEX "IX_Dnd5eEncounterCombatants_CampaignId" ON public."Dnd5eEncounterCombatants" USING btree ("CampaignId");

CREATE INDEX "IX_Dnd5eEncounterCombatants_CharacterId" ON public."Dnd5eEncounterCombatants" USING btree ("CharacterId");

CREATE INDEX "IX_Dnd5eEncounterCombatants_PortraitFileId" ON public."Dnd5eEncounterCombatants" USING btree ("PortraitFileId");

CREATE INDEX "IX_Dnd5eReferenceEntries_Source" ON public."Dnd5eReferenceEntries" USING btree ("Source");

CREATE INDEX "IX_Dnd5eRules_Source" ON public."Dnd5eRules" USING btree ("Source");

CREATE INDEX "IX_Dnd5eRules_Title" ON public."Dnd5eRules" USING btree ("Title");

CREATE UNIQUE INDEX "IX_GameSessions_CampaignId_Number" ON public."GameSessions" USING btree ("CampaignId", "Number");

CREATE INDEX "IX_GameSessions_CreatedByUserId" ON public."GameSessions" USING btree ("CreatedByUserId");

CREATE INDEX "IX_ItemTemplates_CampaignId_Name" ON public."ItemTemplates" USING btree ("CampaignId", "Name");

CREATE INDEX "IX_ItemTemplates_Category" ON public."ItemTemplates" USING btree ("Category");

CREATE UNIQUE INDEX "IX_ItemTemplates_Index" ON public."ItemTemplates" USING btree ("Index");

CREATE INDEX "IX_ItemTemplates_Name" ON public."ItemTemplates" USING btree ("Name");

CREATE INDEX "IX_ItemTemplates_Source" ON public."ItemTemplates" USING btree ("Source");

CREATE INDEX "IX_LibraryDocuments_FileId" ON public."LibraryDocuments" USING btree ("FileId");

CREATE INDEX "IX_LibraryDocuments_UploadedByUserId" ON public."LibraryDocuments" USING btree ("UploadedByUserId");

CREATE INDEX "IX_LoreAttachments_FileId" ON public."LoreAttachments" USING btree ("FileId");

CREATE INDEX "IX_LoreAttachments_LoreEntryId" ON public."LoreAttachments" USING btree ("LoreEntryId");

CREATE UNIQUE INDEX "IX_LoreEntries_CampaignId_Slug" ON public."LoreEntries" USING btree ("CampaignId", "Slug");

CREATE INDEX "IX_LoreEntries_CoverFileId" ON public."LoreEntries" USING btree ("CoverFileId");

CREATE INDEX "IX_LoreEntries_CreatedByUserId" ON public."LoreEntries" USING btree ("CreatedByUserId");

CREATE INDEX "IX_LoreEntries_ParentId" ON public."LoreEntries" USING btree ("ParentId");

CREATE INDEX "IX_MapPins_LinkedMapId" ON public."MapPins" USING btree ("LinkedMapId");

CREATE INDEX "IX_MapPins_LoreEntryId" ON public."MapPins" USING btree ("LoreEntryId");

CREATE INDEX "IX_MapPins_MapId" ON public."MapPins" USING btree ("MapId");

CREATE INDEX "IX_Maps_CampaignId" ON public."Maps" USING btree ("CampaignId");

CREATE INDEX "IX_Maps_FileId" ON public."Maps" USING btree ("FileId");

CREATE INDEX "IX_OwnershipTransfers_CampaignId" ON public."OwnershipTransfers" USING btree ("CampaignId");

CREATE INDEX "IX_OwnershipTransfers_FromUserId" ON public."OwnershipTransfers" USING btree ("FromUserId");

CREATE INDEX "IX_OwnershipTransfers_ToUserId" ON public."OwnershipTransfers" USING btree ("ToUserId");

CREATE INDEX "IX_PartyStashItems_AddedByUserId" ON public."PartyStashItems" USING btree ("AddedByUserId");

CREATE INDEX "IX_PartyStashItems_CampaignId" ON public."PartyStashItems" USING btree ("CampaignId");

CREATE INDEX "IX_PartyStashItems_TemplateId" ON public."PartyStashItems" USING btree ("TemplateId");

CREATE UNIQUE INDEX "IX_PasswordTokens_TokenHash" ON public."PasswordTokens" USING btree ("TokenHash");

CREATE INDEX "IX_PasswordTokens_UserId" ON public."PasswordTokens" USING btree ("UserId");

CREATE UNIQUE INDEX "IX_RefreshTokens_TokenHash" ON public."RefreshTokens" USING btree ("TokenHash");

CREATE INDEX "IX_RefreshTokens_UserId" ON public."RefreshTokens" USING btree ("UserId");

CREATE INDEX "IX_Reminders_SentAt_FailedAt_SendAt" ON public."Reminders" USING btree ("SentAt", "FailedAt", "SendAt");

CREATE INDEX "IX_Reminders_SessionId" ON public."Reminders" USING btree ("SessionId");

CREATE INDEX "IX_RestRequests_CampaignId_Status" ON public."RestRequests" USING btree ("CampaignId", "Status");

CREATE UNIQUE INDEX "IX_RestRequests_CharacterId_Pending" ON public."RestRequests" USING btree ("CharacterId") WHERE (("Status")::text = 'Pending'::text);

CREATE INDEX "IX_RestRequests_CharacterId_Status" ON public."RestRequests" USING btree ("CharacterId", "Status");

CREATE INDEX "IX_RestRequests_RequestedByUserId" ON public."RestRequests" USING btree ("RequestedByUserId");

CREATE INDEX "IX_RestRequests_ResolvedByUserId" ON public."RestRequests" USING btree ("ResolvedByUserId");

CREATE UNIQUE INDEX "IX_SessionRsvps_SessionId_UserId" ON public."SessionRsvps" USING btree ("SessionId", "UserId");

CREATE INDEX "IX_SessionRsvps_UserId" ON public."SessionRsvps" USING btree ("UserId");

CREATE INDEX "IX_ShopItems_ShopId" ON public."ShopItems" USING btree ("ShopId");

CREATE INDEX "IX_ShopItems_TemplateId" ON public."ShopItems" USING btree ("TemplateId");

CREATE INDEX "IX_Shops_CampaignId_Name" ON public."Shops" USING btree ("CampaignId", "Name");

CREATE INDEX "IX_StoredFiles_CampaignId" ON public."StoredFiles" USING btree ("CampaignId");

CREATE INDEX "IX_StoredFiles_OwnerUserId" ON public."StoredFiles" USING btree ("OwnerUserId");

CREATE UNIQUE INDEX "IX_StoredFiles_StoragePath" ON public."StoredFiles" USING btree ("StoragePath");

CREATE INDEX "IX_Transactions_ActorUserId" ON public."Transactions" USING btree ("ActorUserId");

CREATE INDEX "IX_Transactions_CampaignId" ON public."Transactions" USING btree ("CampaignId");

CREATE INDEX "IX_Transactions_CharacterId" ON public."Transactions" USING btree ("CharacterId");

CREATE INDEX "IX_Transactions_ShopId" ON public."Transactions" USING btree ("ShopId");

CREATE UNIQUE INDEX "IX_Users_Email" ON public."Users" USING btree ("Email");

ALTER TABLE ONLY public."AppReleases"
    ADD CONSTRAINT "FK_AppReleases_StoredFiles_FileId" FOREIGN KEY ("FileId") REFERENCES public."StoredFiles"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."CampaignContentPacks"
    ADD CONSTRAINT "FK_CampaignContentPacks_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CampaignContentPacks"
    ADD CONSTRAINT "FK_CampaignContentPacks_ContentPacks_PackId" FOREIGN KEY ("PackId") REFERENCES public."ContentPacks"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CampaignDocuments"
    ADD CONSTRAINT "FK_CampaignDocuments_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CampaignDocuments"
    ADD CONSTRAINT "FK_CampaignDocuments_LibraryDocuments_DocumentId" FOREIGN KEY ("DocumentId") REFERENCES public."LibraryDocuments"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CampaignInvitations"
    ADD CONSTRAINT "FK_CampaignInvitations_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CampaignInvitations"
    ADD CONSTRAINT "FK_CampaignInvitations_Users_InvitedByUserId" FOREIGN KEY ("InvitedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."CampaignInvitations"
    ADD CONSTRAINT "FK_CampaignInvitations_Users_UserId" FOREIGN KEY ("UserId") REFERENCES public."Users"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CampaignMembers"
    ADD CONSTRAINT "FK_CampaignMembers_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CampaignMembers"
    ADD CONSTRAINT "FK_CampaignMembers_Users_UserId" FOREIGN KEY ("UserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."Campaigns"
    ADD CONSTRAINT "FK_Campaigns_Users_OwnerId" FOREIGN KEY ("OwnerId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."CatalogClassLevels"
    ADD CONSTRAINT "FK_CatalogClassLevels_CatalogClasses_ClassIndex" FOREIGN KEY ("ClassIndex") REFERENCES public."CatalogClasses"("Index") ON DELETE CASCADE;

ALTER TABLE ONLY public."CatalogFeatures"
    ADD CONSTRAINT "FK_CatalogFeatures_CatalogClasses_ClassIndex" FOREIGN KEY ("ClassIndex") REFERENCES public."CatalogClasses"("Index") ON DELETE CASCADE;

ALTER TABLE ONLY public."CatalogFeatures"
    ADD CONSTRAINT "FK_CatalogFeatures_CatalogSubclasses_SubclassIndex" FOREIGN KEY ("SubclassIndex") REFERENCES public."CatalogSubclasses"("Index") ON DELETE CASCADE;

ALTER TABLE ONLY public."CatalogRaceExtensions"
    ADD CONSTRAINT "FK_CatalogRaceExtensions_CatalogRaces_RaceIndex" FOREIGN KEY ("RaceIndex") REFERENCES public."CatalogRaces"("Index") ON DELETE CASCADE;

ALTER TABLE ONLY public."CatalogSubclassLevels"
    ADD CONSTRAINT "FK_CatalogSubclassLevels_CatalogSubclasses_SubclassIndex" FOREIGN KEY ("SubclassIndex") REFERENCES public."CatalogSubclasses"("Index") ON DELETE CASCADE;

ALTER TABLE ONLY public."CatalogSubclasses"
    ADD CONSTRAINT "FK_CatalogSubclasses_CatalogClasses_ClassIndex" FOREIGN KEY ("ClassIndex") REFERENCES public."CatalogClasses"("Index") ON DELETE CASCADE;

ALTER TABLE ONLY public."CatalogSubraces"
    ADD CONSTRAINT "FK_CatalogSubraces_CatalogRaces_RaceIndex" FOREIGN KEY ("RaceIndex") REFERENCES public."CatalogRaces"("Index") ON DELETE CASCADE;

ALTER TABLE ONLY public."ChangeRequests"
    ADD CONSTRAINT "FK_ChangeRequests_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."ChangeRequests"
    ADD CONSTRAINT "FK_ChangeRequests_Characters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Characters"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."ChangeRequests"
    ADD CONSTRAINT "FK_ChangeRequests_Users_RequestedByUserId" FOREIGN KEY ("RequestedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."ChangeRequests"
    ADD CONSTRAINT "FK_ChangeRequests_Users_ResolvedByUserId" FOREIGN KEY ("ResolvedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."CharacterChoices"
    ADD CONSTRAINT "FK_CharacterChoices_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterClassLevels"
    ADD CONSTRAINT "FK_CharacterClassLevels_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterCompanions"
    ADD CONSTRAINT "FK_CharacterCompanions_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterItems"
    ADD CONSTRAINT "FK_CharacterItems_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterItems"
    ADD CONSTRAINT "FK_CharacterItems_Characters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Characters"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterItems"
    ADD CONSTRAINT "FK_CharacterItems_ItemTemplates_TemplateId" FOREIGN KEY ("TemplateId") REFERENCES public."ItemTemplates"("Id");

ALTER TABLE ONLY public."CharacterOverrides"
    ADD CONSTRAINT "FK_CharacterOverrides_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterProficiencies"
    ADD CONSTRAINT "FK_CharacterProficiencies_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterResources"
    ADD CONSTRAINT "FK_CharacterResources_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterSpellSlots"
    ADD CONSTRAINT "FK_CharacterSpellSlots_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."CharacterSpells"
    ADD CONSTRAINT "FK_CharacterSpells_Dnd5eCharacters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Dnd5eCharacters"("CharacterId") ON DELETE CASCADE;

ALTER TABLE ONLY public."Characters"
    ADD CONSTRAINT "FK_Characters_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Characters"
    ADD CONSTRAINT "FK_Characters_StoredFiles_PortraitFileId" FOREIGN KEY ("PortraitFileId") REFERENCES public."StoredFiles"("Id");

ALTER TABLE ONLY public."Characters"
    ADD CONSTRAINT "FK_Characters_Users_OwnerUserId" FOREIGN KEY ("OwnerUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."DirectMessages"
    ADD CONSTRAINT "FK_DirectMessages_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."DirectMessages"
    ADD CONSTRAINT "FK_DirectMessages_Characters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Characters"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."DirectMessages"
    ADD CONSTRAINT "FK_DirectMessages_Users_RecipientUserId" FOREIGN KEY ("RecipientUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."DirectMessages"
    ADD CONSTRAINT "FK_DirectMessages_Users_SenderUserId" FOREIGN KEY ("SenderUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."Dnd5eCampaignRules"
    ADD CONSTRAINT "FK_Dnd5eCampaignRules_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Dnd5eCharacters"
    ADD CONSTRAINT "FK_Dnd5eCharacters_Characters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Characters"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Dnd5eCharacters"
    ADD CONSTRAINT "FK_Dnd5eCharacters_Users_LevelGrantedByUserId" FOREIGN KEY ("LevelGrantedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."Dnd5eEncounterCombatants"
    ADD CONSTRAINT "FK_Dnd5eEncounterCombatants_Characters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Characters"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Dnd5eEncounterCombatants"
    ADD CONSTRAINT "FK_Dnd5eEncounterCombatants_Dnd5eEncounters_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Dnd5eEncounters"("CampaignId") ON DELETE CASCADE;

ALTER TABLE ONLY public."Dnd5eEncounterCombatants"
    ADD CONSTRAINT "FK_Dnd5eEncounterCombatants_StoredFiles_PortraitFileId" FOREIGN KEY ("PortraitFileId") REFERENCES public."StoredFiles"("Id") ON DELETE SET NULL;

ALTER TABLE ONLY public."Dnd5eEncounters"
    ADD CONSTRAINT "FK_Dnd5eEncounters_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."GameSessions"
    ADD CONSTRAINT "FK_GameSessions_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."GameSessions"
    ADD CONSTRAINT "FK_GameSessions_Users_CreatedByUserId" FOREIGN KEY ("CreatedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."ItemTemplates"
    ADD CONSTRAINT "FK_ItemTemplates_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."LibraryDocuments"
    ADD CONSTRAINT "FK_LibraryDocuments_StoredFiles_FileId" FOREIGN KEY ("FileId") REFERENCES public."StoredFiles"("Id");

ALTER TABLE ONLY public."LibraryDocuments"
    ADD CONSTRAINT "FK_LibraryDocuments_Users_UploadedByUserId" FOREIGN KEY ("UploadedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."LoreAttachments"
    ADD CONSTRAINT "FK_LoreAttachments_LoreEntries_LoreEntryId" FOREIGN KEY ("LoreEntryId") REFERENCES public."LoreEntries"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."LoreAttachments"
    ADD CONSTRAINT "FK_LoreAttachments_StoredFiles_FileId" FOREIGN KEY ("FileId") REFERENCES public."StoredFiles"("Id");

ALTER TABLE ONLY public."LoreEntries"
    ADD CONSTRAINT "FK_LoreEntries_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."LoreEntries"
    ADD CONSTRAINT "FK_LoreEntries_LoreEntries_ParentId" FOREIGN KEY ("ParentId") REFERENCES public."LoreEntries"("Id") ON DELETE SET NULL;

ALTER TABLE ONLY public."LoreEntries"
    ADD CONSTRAINT "FK_LoreEntries_StoredFiles_CoverFileId" FOREIGN KEY ("CoverFileId") REFERENCES public."StoredFiles"("Id");

ALTER TABLE ONLY public."LoreEntries"
    ADD CONSTRAINT "FK_LoreEntries_Users_CreatedByUserId" FOREIGN KEY ("CreatedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."MapFogs"
    ADD CONSTRAINT "FK_MapFogs_Maps_MapId" FOREIGN KEY ("MapId") REFERENCES public."Maps"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."MapPins"
    ADD CONSTRAINT "FK_MapPins_LoreEntries_LoreEntryId" FOREIGN KEY ("LoreEntryId") REFERENCES public."LoreEntries"("Id") ON DELETE SET NULL;

ALTER TABLE ONLY public."MapPins"
    ADD CONSTRAINT "FK_MapPins_Maps_LinkedMapId" FOREIGN KEY ("LinkedMapId") REFERENCES public."Maps"("Id") ON DELETE SET NULL;

ALTER TABLE ONLY public."MapPins"
    ADD CONSTRAINT "FK_MapPins_Maps_MapId" FOREIGN KEY ("MapId") REFERENCES public."Maps"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Maps"
    ADD CONSTRAINT "FK_Maps_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Maps"
    ADD CONSTRAINT "FK_Maps_StoredFiles_FileId" FOREIGN KEY ("FileId") REFERENCES public."StoredFiles"("Id");

ALTER TABLE ONLY public."OwnershipTransfers"
    ADD CONSTRAINT "FK_OwnershipTransfers_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."OwnershipTransfers"
    ADD CONSTRAINT "FK_OwnershipTransfers_Users_FromUserId" FOREIGN KEY ("FromUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."OwnershipTransfers"
    ADD CONSTRAINT "FK_OwnershipTransfers_Users_ToUserId" FOREIGN KEY ("ToUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."PartyStashItems"
    ADD CONSTRAINT "FK_PartyStashItems_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."PartyStashItems"
    ADD CONSTRAINT "FK_PartyStashItems_ItemTemplates_TemplateId" FOREIGN KEY ("TemplateId") REFERENCES public."ItemTemplates"("Id");

ALTER TABLE ONLY public."PartyStashItems"
    ADD CONSTRAINT "FK_PartyStashItems_Users_AddedByUserId" FOREIGN KEY ("AddedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."PasswordTokens"
    ADD CONSTRAINT "FK_PasswordTokens_Users_UserId" FOREIGN KEY ("UserId") REFERENCES public."Users"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."RefreshTokens"
    ADD CONSTRAINT "FK_RefreshTokens_Users_UserId" FOREIGN KEY ("UserId") REFERENCES public."Users"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Reminders"
    ADD CONSTRAINT "FK_Reminders_GameSessions_SessionId" FOREIGN KEY ("SessionId") REFERENCES public."GameSessions"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."RestRequests"
    ADD CONSTRAINT "FK_RestRequests_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."RestRequests"
    ADD CONSTRAINT "FK_RestRequests_Characters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Characters"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."RestRequests"
    ADD CONSTRAINT "FK_RestRequests_Users_RequestedByUserId" FOREIGN KEY ("RequestedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."RestRequests"
    ADD CONSTRAINT "FK_RestRequests_Users_ResolvedByUserId" FOREIGN KEY ("ResolvedByUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."SessionRsvps"
    ADD CONSTRAINT "FK_SessionRsvps_GameSessions_SessionId" FOREIGN KEY ("SessionId") REFERENCES public."GameSessions"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."SessionRsvps"
    ADD CONSTRAINT "FK_SessionRsvps_Users_UserId" FOREIGN KEY ("UserId") REFERENCES public."Users"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."ShopItems"
    ADD CONSTRAINT "FK_ShopItems_ItemTemplates_TemplateId" FOREIGN KEY ("TemplateId") REFERENCES public."ItemTemplates"("Id");

ALTER TABLE ONLY public."ShopItems"
    ADD CONSTRAINT "FK_ShopItems_Shops_ShopId" FOREIGN KEY ("ShopId") REFERENCES public."Shops"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Shops"
    ADD CONSTRAINT "FK_Shops_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."StoredFiles"
    ADD CONSTRAINT "FK_StoredFiles_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."StoredFiles"
    ADD CONSTRAINT "FK_StoredFiles_Users_OwnerUserId" FOREIGN KEY ("OwnerUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

ALTER TABLE ONLY public."Transactions"
    ADD CONSTRAINT "FK_Transactions_Campaigns_CampaignId" FOREIGN KEY ("CampaignId") REFERENCES public."Campaigns"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Transactions"
    ADD CONSTRAINT "FK_Transactions_Characters_CharacterId" FOREIGN KEY ("CharacterId") REFERENCES public."Characters"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Transactions"
    ADD CONSTRAINT "FK_Transactions_Shops_ShopId" FOREIGN KEY ("ShopId") REFERENCES public."Shops"("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."Transactions"
    ADD CONSTRAINT "FK_Transactions_Users_ActorUserId" FOREIGN KEY ("ActorUserId") REFERENCES public."Users"("Id") ON DELETE RESTRICT;

INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005171441_InitialAuth', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005172549_AddCampaigns', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005174015_AddCatalog', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005180942_AddCharacters', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005183117_AddItemsAndShops', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005190022_AddFilesLoreMapsLibrary', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005191551_AddSessionsAndReminders', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005192852_AddAppReleases', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261005211422_AddInstanceSettings', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006050030_DropInstanceSettings', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006052019_AddItemModifiers', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006054510_AddPartyStashAndDirectMessages', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006055949_AddClassSkillChoices', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006061259_AddCatalogSource', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006171634_AddRestRequestsAndPendingLevelUp', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006180029_AddLevelChoices', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006214055_AddStartingEquipment', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006230327_AddSpellPreparation', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006233939_AddOriginChoicesAndRestRolls', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261006235451_MakeDmCharactersNpcs', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261007023617_AddTrinketTable', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261007044618_AddCharacterPersonality', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009032934_AddSpellHealing', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009033142_AddInvitationsAndChangeRequestSnapshots', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009140837_AddRaceGrantsAndExtensions', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009143732_AddSubclassFeatureResources', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009145509_AddSubclassSpellcasting', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009151435_AddSubclassExpandedSpellList', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009153444_AddOptionCostAndChoiceOrder', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009155917_AddCharacterCompanions', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261009161639_AddSubclassFeatureModifiers', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010022948_AddCharacterHeightAndWeight', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010034755_AddCampaignSystemId', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010053203_RenameRestRequestPayload', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010063232_MoveDnd5eCharacterColumns', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010141512_ReplaceCatalogImportsWithContentPacks', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010141552_AddCampaignContentPacks', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010142923_AddDnd5eCreatures', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010142954_AddDnd5eRulesReferenceEntriesAndSources', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010144216_AddOptionCategory', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010173058_AddSubclassPrerequisites', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010173543_AddLevelChoiceAlsoFrom', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010174712_AddOptionChoices', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010175624_AddCreationFeatsAndCampaignRules', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010181640_AddAuxiliaryClasses', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010192740_AddClassSaveDcsAndItemPropertyTags', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010203751_AddResourceRulesSpellTagsAndRepeatableFeats', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010205111_AllowSeveralCompanionsPerCharacter', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261010210449_AddItemEnhancementsAndGrafts', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261011055942_ItemDescriptionOverrides', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261111235649_AddMapPinLabelOffset', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261112010227_AddMapPinLinkedMap', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261113210556_AddMapFog', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261121025156_AddCharacterPreviousOwnerName', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261121030533_AddElementTriggers', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261121040639_AddCatalogLocalizedNames', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261126211129_AddEncounters', '10.0.12');
INSERT INTO public."__EFMigrationsHistory" VALUES ('20261202123752_AddInspirationAndDesperationPoints', '10.0.12');
