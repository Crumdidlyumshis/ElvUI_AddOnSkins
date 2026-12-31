local E, L, V, P, G = unpack(ElvUI)
local AS = E:GetModule('AddOnSkins')
local S = E:GetModule('Skins')

if not AS:IsAddonLODorEnabled('ViragDevTool') then return end

local _G = _G
local next = next
local unpack = unpack
local hooksecurefunc = hooksecurefunc

local PlaySound = PlaySound

local COLOR_PICKERS = 5 -- table, function, string, number and default

local function SkinFrame(frame)
	frame:StripTextures()
	frame:SetTemplate('Transparent')
end

-- the lines on the left side are created when they are needed
local function SkinRemoveButtons(scrollFrame)
	for _, row in next, scrollFrame.buttons or {} do
		if not row.isSkinned then
			S:HandleCloseButton(row.actionButton)

			row.isSkinned = true
		end
	end
end

-- the options are created when they are opened
local function SkinOptions()
	local frame = _G.ViragDevToolOptionsMainFrame
	if not frame or frame.isSkinned then return end

	SkinFrame(frame)
	S:HandleButton(_G.VDTFrameColorReset, true, nil, nil, true)

	for i = 1, COLOR_PICKERS do
		local button = _G['VDTColorPickerFrameItem'..i..'Button']
		if button then
			S:HandleButton(button, true, nil, nil, true)

			button.colorTexture:SetTexture(button:GetFontString():GetTextColor())
		end
	end

	frame.isSkinned = true
end

S:AddCallbackForAddon('ViragDevTool', 'ViragDevTool', function()
	if not E.private.addOnSkins.ViragDevTool then return end

	local ViragDevTool = _G.ViragDevTool
	local sideBar = _G.ViragDevToolFrameSideBar

	SkinFrame(_G.ViragDevToolFrame)
	SkinFrame(sideBar)
	SkinFrame(_G.ViragDevToolFrameScrollFrame)
	SkinFrame(_G.ViragDevToolFrameSideBarScrollFrame)

	for _, button in next, {
		_G.ViragDevToolFrameClearButton,
		_G.ViragDevToolFrameAddGlobalButton,
		_G.ViragDevToolFrameFrameStack,
		_G.ViragDevToolFrameHelpButton,
		_G.ViragDevToolFrameFNCallLabelButton
	} do
		S:HandleButton(button, true, nil, nil, true)
	end

	S:HandleEditBox(_G.ViragDevToolFrameTextArea, 'Transparent')
	S:HandleEditBox(_G.ViragDevToolFrameSideBarTextArea, 'Transparent')
	S:HandleScrollBar(_G.ViragDevToolFrameScrollFrameScrollBar)
	S:HandleScrollBar(_G.ViragDevToolFrameSideBarScrollFrameScrollBar)
	S:HandleCloseButton(_G.ViragDevToolFrameCloseWndButton)

	local resizeButton = _G.ViragDevToolFrameResizeButton
	S:HandleNextPrevButton(resizeButton)
	resizeButton:GetNormalTexture():SetRotation(-2.35)
	resizeButton:GetPushedTexture():SetRotation(-2.35)

	-- Side Bar
	local color = E:ClassColor(E.myclass)
	local tabs = {
		_G.ViragDevToolFrameSideBarHistoryButton,
		_G.ViragDevToolFrameSideBarEventsButton,
		_G.ViragDevToolFrameSideBarLogButton
	}

	for _, tab in next, tabs do
		S:HandleButton(tab, true, nil, nil, true)
		tab:OffsetFrameLevel(2)
	end

	local function UpdateSideBar()
		for _, tab in next, tabs do
			if tab:GetChecked() then
				tab.backdrop:SetBackdropColor(color.r, color.g, color.b)
			else
				tab.backdrop:SetBackdropColor(unpack(E.media.backdropfadecolor))
			end
		end

		SkinRemoveButtons(_G.ViragDevToolFrameSideBarScrollFrame)
	end

	local toggle = _G.ViragDevToolFrameToggleSideBarButton
	S:HandleNextPrevButton(toggle, sideBar:IsShown() and 'right' or 'left')

	hooksecurefunc(ViragDevTool, 'ToggleSidebar', function()
		local isShown = sideBar:IsShown()
		local rotation = isShown and S.ArrowRotation.right or S.ArrowRotation.left

		toggle:GetNormalTexture():SetRotation(rotation)
		toggle:GetPushedTexture():SetRotation(rotation)
		toggle:GetDisabledTexture():SetRotation(rotation)

		PlaySound(isShown and 'igQuestLogOpen' or 'igQuestLogClose')
	end)

	hooksecurefunc(ViragDevTool, 'UpdateSideBarUI', UpdateSideBar)
	hooksecurefunc(ViragDevTool, 'LoadInterfaceOptions', SkinOptions)

	UpdateSideBar()
	SkinOptions()
end)
