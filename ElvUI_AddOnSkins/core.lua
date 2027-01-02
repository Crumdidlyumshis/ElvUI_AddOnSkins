local E, L, V, P, G = unpack(ElvUI)
local EP = E.Libs.EP
local ACH = E.Libs.ACH
local AS = E:NewModule('AddOnSkins')

local AddOnName = ...

local _G = _G
local ipairs, pairs = ipairs, pairs
local format, lower = string.format, string.lower

local GetAddOnInfo = GetAddOnInfo
local GetAddOnMetadata = GetAddOnMetadata
local IsAddOnLoadOnDemand = IsAddOnLoadOnDemand

local addonList = {
	'Omen',
	'Recount',
	'SexyCooldown',
	'DBM',
	'Skada',
	'Auctionator',
	'BugSack',
	'CallToArms',
	'Postal',
	'QuestPointer',
	'Clique',
	'FloAspectBar',
	'FloTotemBar',
	'Spy',
	'AtlasLoot',
	'Atlas',
	'FlightMap',
	'WeakAuras',
	'Overachiever',
	'OpenGF',
	'KHunterTimers',
	'TellMeWhen',
	'GearScore',
	'AllStats',
	'BlackList',
	'GnomishVendorShrinker',
	'ACP',
	'EveryQuest',
	'_NPCScan',
	'MoveAnything',
	'VanasKoS',
	'BindPad',
	'ZygorGuidesViewer',
	'ZygorTalentAdvisor',
	'WowLua',
	'ChatBar',
	'Skillet',
	'TotemTimers',
	'PlateBuffs',
	'MageNuggets',
	'InspectEquip',
	'AdvancedTradeSkillWindow',
	'AtlasQuest',
	'AckisRecipeList',
	'LightHeaded',
	'Carbonite',
	'Enchantrix',
	'FishingBuddy',
	'Talented',
	'TinyPad',
	'ZOMGBuffs',
	'BuyEmAll',
	'Doom_CooldownPulse',
	'AdiBags',
	'PallyPower',
	'KarniCrap',
	'TradeskillInfo',
	'PAB',
	'EPGP',
	'EPGP_LootMaster',
	'RaidRoll',
	'RaidCooldowns',
	'EventAlert',
	'WIM',
	'BigWigs',
	'Outfitter',
	'Poisoner',
	'TrinketMenu',
	'Stalker',
	'ChocolateBar',
	'EquipCompare',
	'SuperDuperMacro',
	'CLCRet',
	'FeralbyNight',
	'Factionizer',
	'PowerAuras',
	'Quartz',
	'TipTac',
	'Swatter',
	'BeanCounter',
	'Informant',
	'SlideBar',
	'AuctioneerSuite',
	'Altoholic',
	'LoseControl',
	'SilverDragon',
	'_NPCScanOverlay',
	'Examiner',
	'Mapster',
	'ArkInventory',
	'QuestGuru',
	'QuestGuru_Tracker',
	'SatrinaBuffFrame',
	'LootCouncil_Lite',
	'ElvinCDs',
	'oRA3',
	'RCLootCouncil',
	'QDKP2_GUI',
	'LootWonAlert',
	'LootHistory',
	'Ludwig',
	'LuxShoulderCam',
	'RaidBrowser',
	'AwesomeCVar',
	'ViragDevTool',
	'BattlegroundTargets',
}
local addonAlias = {
	['DBM'] = 'DBM-Core',
	['Swatter'] = '!Swatter',
	['AuctioneerSuite'] = 'Auc-Advanced',
	['_NPCScanOverlay'] = '_NPCScan.Overlay',
	['ElvinCDs'] = '!ElvinCDs',
}

AS.addons = {}

do
	local temp = {}
	for alias, addonName in pairs(addonAlias) do
		temp[lower(addonName)] = alias
	end

	for i = 1, GetNumAddOns() do
		local name, _, _, enabled = GetAddOnInfo(i)
		local state = (enabled and 1) or (IsAddOnLoadOnDemand(i) and 2)

		if state then
			AS.addons[lower(name)] = state

			if temp[name] then
				AS.addons[lower(temp[name])] = state
			end
		end
	end

	V.addOnSkins = {}

	for _, addonName in ipairs(addonList) do
		V.addOnSkins[addonName] = true
	end

	V.addOnSkins.InterfaceOptions = true -- not an addon, the pages of all addons there
end

function AS:IsAddonEnabled(addon)
	return self.addons[lower(addonAlias[addon] or addon)] == 1
end

function AS:IsAddonLOD(addon)
	return self.addons[lower(addonAlias[addon] or addon)] == 2
end

function AS:IsAddonLODorEnabled(addon)
	return self.addons[lower(addonAlias[addon] or addon)] ~= nil
end

-- skins which are new since the last release, the Whats New button of ElvUI looks for the icon
local whatsNew = {
	BattlegroundTargets = true,
	LuxShoulderCam = true,
	RaidBrowser = true
}

local function MarkNew(name) -- the icon goes last to keep the list sorted
	return E.NewSign and name..' '..E.NewSign or name
end

function AS:RegisterAddonOption(addonName, options)
	if not self:IsAddonLODorEnabled(addonName) then return end

	options[addonName] = ACH:Toggle(whatsNew[addonName] and MarkNew(addonName) or addonName, L["TOGGLESKIN_DESC"])
end

do -- the title on top, a label with big centered text
	local AceGUI = E.Libs.AceGUI
	local font = CreateFont('ElvUI_AddOnSkinsTitleFont')

	AceGUI:RegisterWidgetType('AddOnSkins_Title', function()
		local widget = AceGUI.WidgetRegistry.Label()
		widget.type = 'AddOnSkins_Title'

		local OnAcquire, SetFontObject = widget.OnAcquire, widget.SetFontObject
		widget.OnAcquire = function(self)
			E:SetFont(font, E.media.normFont, 40, 'SHADOW')

			OnAcquire(self)
			self:SetJustifyH('CENTER')
		end
		widget.SetFontObject = function(self)
			SetFontObject(self, font)
		end

		return widget
	end, 1)
end

local iconCoords = {0.08, 0.92, 0.08, 0.92}

local function inlineGroup(name, order, get, set, disabled)
	local group = ACH:Group(name, nil, order, nil, get, set, disabled)
	group.inline = true

	return group
end

-- an entry of the list on the left
local function page(name, order, color, icon)
	local group = ACH:Group(format('|cff%s%s|r', color, name), nil, order, 'tab')
	group.icon = [[Interface\Icons\]]..icon
	group.iconCoords = iconCoords

	return group
end

-- a tab of a page, starts with a box that explains it
local function section(name, order, desc, get, set, disabled, hidden)
	local group = ACH:Group(name, nil, order, nil, get, set, disabled, hidden)
	group.args.desc = inlineGroup(L["Description"], 0)
	group.args.desc.args.text = ACH:Description(desc, 1, 'medium')

	return group
end

local function getSetting(info) return E.db.addOnSkins[info[#info]] end
local function setSetting(info, value) E.db.addOnSkins[info[#info]] = value end

local function notInstalled(addonName)
	return function() return not AS:IsAddonLODorEnabled(addonName) end
end

local backdropValues = {
	Default = L["Default"],
	Transparent = L["Transparent"],
	NoBackdrop = NONE
}

-- the skins use these directly, so no shadows
local outlineValues = {
	NONE = L["None"],
	OUTLINE = 'OUTLINE',
	MONOCHROMEOUTLINE = 'MONOCHROMEOUTLINE',
	THICKOUTLINE = 'THICKOUTLINE'
}

local function meterOptions(addonName, key, order, update)
	local function glossDisabled(template)
		return function() return E.db.addOnSkins[template] ~= 'Default' or not AS:IsAddonLODorEnabled(addonName) end
	end

	local group = section(addonName, order, format(L["Changes the backdrop of the window and the title of %s."], addonName), getSetting, function(info, value)
		setSetting(info, value)

		if _G[addonName] then -- could be not loaded yet
			update(E.db.addOnSkins)
		end
	end, notInstalled(addonName))

	local template, title = key..'Template', key..'TitleTemplate'
	group.args[template] = ACH:Select(L["Template"], nil, 1, backdropValues)
	group.args[template..'Gloss'] = ACH:Toggle(L["Template Gloss"], nil, 2, nil, nil, nil, nil, nil, glossDisabled(template))
	group.args.spacer = ACH:Spacer(3, 'full')
	group.args[title] = ACH:Select(L["Title Template"], nil, 4, backdropValues)
	group.args[title..'Gloss'] = ACH:Toggle(L["Title Template Gloss"], nil, 5, nil, nil, nil, nil, nil, glossDisabled(title))

	return group
end

local function getOptions()
	local EMB = E:GetModule('EmbedSystem')

	local positionValues = {
		TOPLEFT = 'TOPLEFT',
		LEFT = 'LEFT',
		BOTTOMLEFT = 'BOTTOMLEFT',
		RIGHT = 'RIGHT',
		TOPRIGHT = 'TOPRIGHT',
		BOTTOMRIGHT = 'BOTTOMRIGHT',
		CENTER = 'CENTER',
		TOP = 'TOP',
		BOTTOM = 'BOTTOM'
	}

	local fontSize = {min = 6, max = 22, step = 1}
	local version = GetAddOnMetadata(AddOnName, 'Version')

	local options = ACH:Group(format('|cff1784d1E|cff3399d1l|cff4daed1v|cff66c3d1U|cff80d8d1I|r |cffffffff%s|r', L["AddOn Skins"]), nil, 50, 'tree')
	E.Options.args.addOnSkins = options

	options.args.title = ACH:Description(GetAddOnMetadata(AddOnName, 'Title'), 1, nil, nil, nil, nil, nil, 'full')
	options.args.title.dialogControl = 'AddOnSkins_Title'
	options.args.version = ACH:Header(format('%s %s', L["Version"], version), 2)

	-- Skins
	local skins = page(L["Skins"], 1, '82ccdd', 'INV_Misc_Bag_08')
	options.args.skins = skins
	skins.args.addons = section(L["AddOns"], 1, L["Only the addons you have installed are listed here. Turn a skin off to see the original look of an addon."], function(info) return E.private.addOnSkins[info[#info]] end, function(info, value)
		E.private.addOnSkins[info[#info]] = value
		E.ShowPopup = true
	end)

	local target = skins.args.addons.args
	for _, addonName in ipairs(addonList) do
		AS:RegisterAddonOption(addonName, target)
	end

	local function setAll(value)
		for _, addonName in ipairs(addonList) do
			if AS:IsAddonLODorEnabled(addonName) then
				E.private.addOnSkins[addonName] = value
			end
		end
		E.private.addOnSkins.InterfaceOptions = value
		E.ShowPopup = true
	end
	skins.args.addons.args.enableAll = ACH:Execute(L["Enable All"], nil, 1, function() setAll(true) end)
	skins.args.addons.args.disableAll = ACH:Execute(L["Disable All"], nil, 2, function() setAll(false) end)
	skins.args.addons.args.spacer = ACH:Spacer(3, 'full')
	target.InterfaceOptions = ACH:Toggle(MarkNew(L["Addon Options Pages"]), L["The pages of other addons in the Interface options of the game."], 4)

	local weakAurasHidden = WeakAuras and WeakAuras.IsCorrectVersion ~= nil or false
	if target.WeakAuras then
		target.WeakAuras.hidden = weakAurasHidden
	end

	-- Embed
	local function embedDisabled() return E.db.addOnSkins.embed.embedType == 'DISABLE' end
	local embedValues = {Recount = 'Recount', Omen = 'Omen', Skada = 'Skada', Details = 'Details'}

	local embed = page(L["Embed Settings"], 2, '78e08f', 'INV_Misc_Note_01')
	options.args.embed = embed
	embed.args.general = section(L["General"], 1, L["Puts one or two damage or threat meters into a chat panel. Works with Details, Omen, Recount and Skada."], function(info) return E.db.addOnSkins.embed[info[#info]] end, function(info, value)
		E.db.addOnSkins.embed[info[#info]] = value
		EMB:EmbedUpdate()
	end)

	local embedArgs = embed.args.general.args
	embedArgs.embedType = ACH:Select(L["Embed Type"], nil, 1, {DISABLE = L["Disable"], SINGLE = L["Single"], DOUBLE = L["Double"]})
	embedArgs.hideChat = ACH:Select(L["Hide Chat Frame"], L["This chat window is hidden while the embedded addons are shown."], 2, EMB:GetChatWindowInfo(), nil, nil, nil, nil, embedDisabled)
	embedArgs.panels = inlineGroup(L["Panels"], 3, nil, nil, embedDisabled)
	embedArgs.panels.args.leftWindow = ACH:Select(L["Left Panel"], nil, 1, embedValues)
	embedArgs.panels.args.rightWindow = ACH:Select(L["Right Panel"], nil, 2, embedValues, nil, nil, nil, nil, function() return E.db.addOnSkins.embed.embedType ~= 'DOUBLE' end)
	embedArgs.panels.args.leftWindowWidth = ACH:Range(L["Left Window Width"], nil, 3, {min = 100, max = 300, step = 1}, nil, nil, nil, function() return E.db.addOnSkins.embed.embedType ~= 'DOUBLE' end)
	embedArgs.position = inlineGroup(L["Position"], 4, nil, nil, embedDisabled)
	embedArgs.position.args.rightChatPanel = ACH:Toggle(L["Embed into Right Chat Panel"], nil, 1)
	embedArgs.position.args.belowTopTab = ACH:Toggle(L["Embed Below Top Tab"], nil, 2)
	embedArgs.combat = inlineGroup(L["Combat"], 5, nil, nil, embedDisabled)
	embedArgs.combat.args.combatOnly = ACH:Toggle(L["Only in Combat"], L["Shows the embedded addons when a fight starts and the chat again after it."], 1, nil, nil, nil, nil, function(_, value)
		E.db.addOnSkins.embed.combatOnly = value
		EMB:UpdateCombat()
	end)
	embedArgs.combat.args.combatDelay = ACH:Range(L["Hide Delay"], L["Seconds after the fight."], 2, {min = 0, max = 60, step = 1}, nil, nil, nil, function() return not E.db.addOnSkins.embed.combatOnly end)
	EMB:UpdateWidthRange()

	-- Damage and threat meters
	local meters = page(L["Damage Meters"], 3, 'e55039', 'Ability_DualWield')
	options.args.meters = meters
	meters.args.skadaGroup = meterOptions('Skada', 'skada', 1, function() Skada:ApplySettings() end)
	meters.args.recountGroup = meterOptions('Recount', 'recount', 2, function(db)
		Recount.MainWindow.header:SetTemplate(db.recountTitleTemplate, db.recountTitleTemplate == 'Default' and db.recountTitleTemplateGloss or false)
		Recount.MainWindow.backdrop:SetTemplate(db.recountTemplate, db.recountTemplate == 'Default' and db.recountTemplateGloss or false)
	end)
	meters.args.omenGroup = meterOptions('Omen', 'omen', 3, function(db)
		Omen.Title:SetTemplate(db.omenTitleTemplate, db.omenTitleTemplate == 'Default' and db.omenTitleTemplateGloss or false)
		Omen.BarList:SetTemplate(db.omenTemplate, db.omenTemplate == 'Default' and db.omenTemplateGloss or false)
	end)

	-- Boss mods
	local function newDBM() return DBM and DBM.ReleaseRevision > 7000 end

	local bossMods = page(L["Boss Mods"], 4, 'f6b93b', 'INV_Misc_Head_Dragon_01')
	options.args.bossMods = bossMods
	bossMods.args.dbmGroup = section('DBM', 1, format(L["Changes the look of the bars of %s."], 'DBM'), getSetting, function(info, value)
		setSetting(info, value)
		if not DBM then return end

		if DBM.ReleaseRevision >= 20220412000000 then -- 9.2.14
			DBT:ApplyStyle()
		else
			DBM.Bars:ApplyStyle()
		end
		DBM.BossHealth:UpdateSettings()
	end, notInstalled('DBM-Core'))

	local dbmArgs = bossMods.args.dbmGroup.args
	dbmArgs.dbmBarHeight = ACH:Range(L["Bar Height"], nil, 1, {min = 6, max = 60, step = 1}, nil, nil, nil, nil, newDBM)
	dbmArgs.dbmBarTextYOffset = ACH:Range(L["Bar Text Y-Offset"], nil, 2, {min = -5, max = 10, step = 1}, nil, nil, nil, function() return not E.db.addOnSkins.DBMSkinHalf end)
	dbmArgs.dbmFont = ACH:SharedMediaFont(L["Font"], nil, 3, nil, nil, nil, nil, newDBM)
	dbmArgs.dbmFontSize = ACH:Range(L["Font Size"], nil, 4, fontSize, nil, nil, nil, nil, newDBM)
	dbmArgs.dbmFontOutline = ACH:Select(L["Font Outline"], nil, 5, outlineValues, nil, nil, nil, nil, nil, newDBM)
	dbmArgs.dbmIconSize = ACH:Range(L["Icon Size"], nil, 6, {min = 0.1, max = 2, step = 0.1})
	dbmArgs.dbmIconXOffset = ACH:Range(L["Icon X-Offset"], nil, 7, {min = -10, max = 10, step = 1}, nil, nil, function(info, value) setSetting(info, value) E.ShowPopup = true end) -- dbm skin should probably be recoded to avoid a UI reload for this option to apply.
	dbmArgs.dbmTemplate = ACH:Select(L["Template"], nil, 8, backdropValues)
	dbmArgs.DBMSkinHalf = ACH:Toggle(L["DBM Half-bar Skin"], nil, 9)

	bossMods.args.bwGroup = section('BigWigs', 2, format(L["Changes the look of the bars of %s."], 'BigWigs'), getSetting, setSetting, notInstalled('BigWigs'))
	local bwArgs = bossMods.args.bwGroup.args
	bwArgs.bigwigsBarHeight = ACH:Range(L["Bar Height"], nil, 1, {min = 10, max = 40, step = 1})
	bwArgs.bigwigsFontSize = ACH:Range(L["Font Size"], nil, 2, fontSize)
	bwArgs.bigwigsFontOutline = ACH:Select(L["Font Outline"], nil, 3, outlineValues)

	-- everything else
	local misc = page(L["Misc Options"], 5, 'a29bfe', 'INV_Misc_Gear_01')
	options.args.misc = misc
	misc.args.waGroup = section('WeakAuras', 1, format(L["Changes the look of %s."], 'WeakAuras'), getSetting, function(info, value)
		setSetting(info, value)
		E.ShowPopup = true
	end, notInstalled('WeakAuras'), weakAurasHidden)
	misc.args.waGroup.args.weakAuraAuraBar = ACH:Toggle(L["AuraBar Backdrop"], nil, 1)
	misc.args.waGroup.args.weakAuraIconCooldown = ACH:Toggle(L["Icon Cooldown"], nil, 2)

	misc.args.chatBarGroup = section('ChatBar', 2, format(L["Changes the look of %s."], 'ChatBar'), getSetting, function(info, value)
		setSetting(info, value)

		if ChatBar_UpdateButtons then
			ChatBar_UpdateButtonOrientation()
			ChatBar_UpdateButtons()
		end
	end, notInstalled('ChatBar'))

	local offset = {min = -300, max = 300, step = 1}
	local chatBarArgs = misc.args.chatBarGroup.args
	chatBarArgs.chatBarSize = ACH:Range(L["Button Size"], nil, 1, {min = 0, max = 60, step = 1})
	chatBarArgs.chatBarSpacing = ACH:Range(L["Button Spacing"], nil, 2, {min = 0, max = 60, step = 1})
	chatBarArgs.chatBarTextPoint = ACH:Select(L["Text Position"], nil, 3, positionValues)
	chatBarArgs.chatBarTextXOffset = ACH:Range(L["Text xOffset"], L["Offset position for text."], 4, offset)
	chatBarArgs.chatBarTextYOffset = ACH:Range(L["Text yOffset"], L["Offset position for text."], 5, offset)

	-- Information
	local information = page(L["Information"], 6, 'ffffff', 'INV_Misc_Book_09')
	options.args.information = information
	information.args.about = section(L["Information"], 1, L["Skins for other addons, so they look like ElvUI."])
	information.args.about.args.issues = ACH:Input(L["Ticket Tracker"], nil, 1, nil, 'full', function() return 'https://github.com/Crumdidlyumshis/ElvUI_AddOnSkins/issues' end)
	information.args.about.args.issues.focusSelect = true
end

function AS:Initialize()
	EP:RegisterPlugin(AddOnName, getOptions)
end

local function InitializeCallback()
	AS:Initialize()
end

E:RegisterModule(AS:GetName(), InitializeCallback)