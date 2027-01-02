local E, L, V, P, G = unpack(ElvUI)
local AS = E:GetModule('AddOnSkins')
local S = E:GetModule('Skins')

if not AS:IsAddonLODorEnabled('BattlegroundTargets') then return end

local _G = _G
local next = next
local unpack = unpack
local CreateFrame = CreateFrame
local hooksecurefunc = hooksecurefunc

-- BattlegroundTargets CF-HD v1.2
-- The addon draws everything with colored textures and colors them again later, so these are hidden.

local function SkinTextButton(button)
	button.Background:Hide()
	button.Border:Hide()
	S:HandleButton(button)
end

local function SkinCloseButton(button)
	button.Back:Hide()
	button.Border:Hide()
	S:HandleCloseButton(button)
	button:SetHitRectInsets(0, 0, 0, 0)
end

local function SkinCheckButton(button) -- the button is as wide as its text, only the border has the size of the box
	button.Background:Hide()
	button.Border:Hide()
	button.Normal:SetTexture(E.ClearTexture)

	button:CreateBackdrop()
	button.backdrop:ClearAllPoints()
	button.backdrop:SetAllPoints(button.Border)

	if E.private.skins.checkBoxSkin then
		button.Checked:SetTexture(E.Media.Textures.Melli)
		button.Checked:SetVertexColor(1, 0.82, 0, 0.8)
		button.Checked:SetInside(button.backdrop)
	end
end

local function UpdateTab(border)
	border:GetParent():SetBackdropBorderColor(unpack(border.selected and E.media.rgbvaluecolor or E.media.bordercolor))
end

local function UpdateTabBorder(border, red)
	border.selected = red == 0.8 -- the color of the selected tab
	UpdateTab(border)
end

local function SkinTab(tab)
	tab.Texture:Hide()
	tab.TextureBorder:Hide()
	tab.TextureBottom:Hide()
	tab:SetTemplate()

	tab.TextureBorder.selected = tab.show
	UpdateTab(tab.TextureBorder)
	hooksecurefunc(tab.TextureBorder, 'SetTexture', UpdateTabBorder)
end

local function ShowThumb(slider)
	slider:GetThumbTexture():SetAlpha(1)
end

local function HideThumb(slider)
	slider:GetThumbTexture():SetAlpha(0)
end

local function SkinSlider(slider)
	slider.Background:Hide()
	S:HandleSliderFrame(slider)

	if not slider:IsEnabled() or slider:IsEnabled() == 0 then
		HideThumb(slider)
	end

	hooksecurefunc(slider, 'Enable', ShowThumb)
	hooksecurefunc(slider, 'Disable', HideThumb)
end

local function SkinPullDown(button)
	button.PullDownButtonBG:Hide()
	button.PullDownButtonBorder:Hide()
	button.PullDownButtonExpand:SetTexture(E.ClearTexture)
	button:SetTemplate()

	local arrow = button:CreateTexture(nil, 'OVERLAY')
	arrow:SetTexture(E.Media.Textures.ArrowUp)
	arrow:SetRotation(S.ArrowRotation.down)
	arrow:Size(16)
	arrow:Point('RIGHT', -2, 0)
end

local function SkinFrame(frame, template)
	frame.FrameBorder:Hide()

	local options = _G.BattlegroundTargets_OptionsFrame
	if frame == options.Dummy1 then -- only a line
		frame.FrameBackground:SetTexture(1, 1, 1, 0.2)
	else
		frame.FrameBackground:Hide()

		if frame ~= options.Base then -- the title is a part of the window
			frame:SetTemplate(template)
		end
	end
end

local function SkinWidgets(frame, template)
	if frame.PullDownMenu then
		SkinPullDown(frame)
	elseif frame.FrameBorder then
		SkinFrame(frame, template)
	elseif frame.TextureBottom then
		SkinTab(frame)
	elseif frame.sliderBGM then
		SkinSlider(frame)
	elseif frame.Checked then
		SkinCheckButton(frame)
	elseif frame.Back then
		SkinCloseButton(frame)
	elseif frame.Border and frame.Background then
		SkinTextButton(frame)
	end

	for _, child in next, { frame:GetChildren() } do
		if child ~= frame.backdrop then
			SkinWidgets(child, frame == _G.BattlegroundTargets_OptionsFrame and 'Transparent' or nil)
		end
	end
end

local function SkinAddon()
	SkinWidgets(_G.BattlegroundTargets_OptionsFrame, 'Transparent')
	SkinFrame(_G.BattlegroundTargets_MainFrame, 'Transparent')
	SkinWidgets(_G.BattlegroundTargets_InterfaceOptions)

	for _, child in next, { _G.WorldStateScoreFrame:GetChildren() } do
		if child.FrameBorder then -- the warning above the score
			SkinWidgets(child, 'Transparent')
		end
	end
end

S:AddCallbackForAddon('BattlegroundTargets', 'BattlegroundTargets', function()
	if not E.private.addOnSkins.BattlegroundTargets then return end

	if _G.BattlegroundTargets_OptionsFrame then
		SkinAddon()
	else -- made at login, maybe after this
		local waiter = CreateFrame('Frame')
		waiter:RegisterEvent('PLAYER_ENTERING_WORLD')
		waiter:SetScript('OnEvent', function(self)
			self:UnregisterAllEvents()
			SkinAddon()
		end)
	end
end)
