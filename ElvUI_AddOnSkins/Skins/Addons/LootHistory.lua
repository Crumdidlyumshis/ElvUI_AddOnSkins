local E, L, V, P, G = unpack(ElvUI)
local AS = E:GetModule('AddOnSkins')
local S = E:GetModule('Skins')

if not AS:IsAddonLODorEnabled('LootHistory') then return end

local _G = _G
local next = next
local unpack = unpack
local hooksecurefunc = hooksecurefunc

local GetItemInfo = GetItemInfo

-- LootHistory 1.2
-- https://gitlab.com/Artur91425/LootHistory

local function SkinItem(button)
	for _, key in next, { 'Divider', 'NameBorderLeft', 'NameBorderRight', 'NameBorderMid', 'IconBorder', 'ActiveHighlight' } do
		button[key]:SetTexture()
	end

	-- Create a backdrop around the icon
	button:CreateBackdrop()
	button.backdrop:SetOutside(button.Icon)
	button.Icon:SetParent(button.backdrop)
	button.Icon:SetTexCoords()

	S:HandleCollapseTexture(button.ToggleButton, true)

	button.isSkinned = true
end

-- the newest item is always the first one, so the buttons show another item after each roll
local function UpdateLoots(frame)
	for _, button in next, frame.itemFrames do
		if not button.isSkinned then
			SkinItem(button)
		end

		local _, _, quality = GetItemInfo(button.itemLink or '')
		if quality then
			button.backdrop:SetBackdropBorderColor(E:GetItemQualityColor(quality))
		else
			button.backdrop:SetBackdropBorderColor(unpack(E.media.bordercolor))
		end
	end
end

S:AddCallbackForAddon('LootHistory', 'LootHistory', function()
	if not E.private.addOnSkins.LootHistory then return end

	local LootHistoryFrame = _G.LootHistoryFrame
	LootHistoryFrame:StripTextures()
	LootHistoryFrame:SetTemplate('Transparent')
	LootHistoryFrame.Label:ClearAllPoints()
	LootHistoryFrame.Label:Point('TOPLEFT', 6, -6)
	S:HandleCloseButton(LootHistoryFrame.CloseButton)

	local resizeButton = LootHistoryFrame.ResizeButton
	resizeButton:StripTextures()
	resizeButton:SetTemplate()
	resizeButton:Width(LootHistoryFrame:GetWidth())
	resizeButton:Height(19)
	resizeButton:ClearAllPoints()
	resizeButton:Point('TOP', LootHistoryFrame, 'BOTTOM', 0, -2)

	local resizeText = resizeButton:CreateFontString(nil, 'OVERLAY')
	resizeText:FontTemplate(nil, 16, 'OUTLINE')
	resizeText:SetJustifyH('CENTER')
	resizeText:Point('CENTER', resizeButton)
	resizeText:SetText('v v v v')
	resizeButton.text = resizeText

	_G.LootHistoryFrameScrollFrame:StripTextures()
	S:HandleTrimScrollBar(_G.LootHistoryFrameScrollFrameScrollBar)

	-- the option the addon adds to the Controls page of the Interface options
	local autoOpen = _G.InterfaceOptionsControlsPanelAutoOpenLootHistory
	if autoOpen then
		S:HandleCheckBox(autoOpen)
	end

	hooksecurefunc('LootHistoryFrame_FullUpdate', UpdateLoots)
	UpdateLoots(LootHistoryFrame)
end)
