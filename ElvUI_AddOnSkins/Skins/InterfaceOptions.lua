local E, L, V, P, G = unpack(ElvUI)
local AS = E:GetModule('AddOnSkins')
local S = E:GetModule('Skins')

local _G = _G
local type = type
local next = next
local ipairs = ipairs
local strfind = strfind
local strlower = strlower
local hooksecurefunc = hooksecurefunc

-- The pages addons add to the Interface options. Most of them use the same Blizzard templates,
-- these are found by their textures, so what has a skin already is left alone.

local function HasTexture(texture, pattern)
	local path = texture and texture.GetTexture and texture:GetTexture()
	return type(path) == 'string' and strfind(strlower(path), pattern) ~= nil
end

local function FindTexture(frame, pattern)
	for _, region in next, { frame:GetRegions() } do
		if HasTexture(region, pattern) then
			return true
		end
	end
end

local function HasBackdrop(frame, key, pattern)
	local backdrop = frame:GetBackdrop()
	local path = backdrop and backdrop[key]
	return type(path) == 'string' and strfind(strlower(path), pattern) ~= nil
end

local function SkinButton(button)
	local normal = button:GetNormalTexture()
	if HasTexture(normal, 'ui%-panel%-minimizebutton') then
		S:HandleCloseButton(button)
	elseif FindTexture(button, 'ui%-panel%-button') or FindTexture(button, 'ui%-dialogbox%-button') then
		S:HandleButton(button)
	elseif HasTexture(normal, 'ui%-plusbutton') or HasTexture(normal, 'ui%-minusbutton') then
		S:HandleCollapseTexture(button, true)
		button:SetHighlightTexture(E.ClearTexture)
	end
end

local function SkinCheckButton(button)
	local normal = button:GetNormalTexture()
	if HasTexture(normal, 'ui%-checkbox') then
		S:HandleCheckBox(button)
	elseif HasTexture(normal, 'ui%-radiobutton') then
		S:HandleRadioButton(button)
	end
end

local function SkinEditBox(editBox)
	if editBox.backdrop then return end

	local found
	for _, region in next, { editBox:GetRegions() } do
		if HasTexture(region, 'common%-input%-border') or HasTexture(region, 'ui%-chatinputborder') then
			region:Kill()
			found = true
		end
	end

	if found then
		S:HandleEditBox(editBox)
	elseif HasBackdrop(editBox, 'edgeFile', 'ui%-tooltip%-border') then
		editBox:SetTemplate('Transparent')
	end
end

local function SkinSlider(slider)
	if slider.backdrop then return end

	local name = slider:GetName()
	local up = slider.ScrollUpButton or (name and _G[name..'ScrollUpButton'])
	if not up and slider:GetOrientation() == 'VERTICAL' then -- a scroll bar without names
		for _, child in next, { slider:GetChildren() } do
			if child:IsObjectType('Button') then
				local normal = child:GetNormalTexture()
				if HasTexture(normal, 'scrollupbutton') then
					slider.ScrollUpButton, up = child, child
				elseif HasTexture(normal, 'scrolldownbutton') then
					slider.ScrollDownButton = child
				end
			end
		end
	end

	if up then
		S:HandleTrimScrollBar(slider)
	elseif HasBackdrop(slider, 'bgFile', 'ui%-sliderbar%-background') then
		S:HandleSliderFrame(slider)
	end
end

local function SkinFrame(frame)
	if frame.backdrop then return end

	local name = frame:GetName()
	local middle = frame.Middle or (name and _G[name..'Middle'])
	local corner = name and _G[name..'TopLeft']
	if HasTexture(middle, 'charactercreate%-labelframe') then
		S:HandleDropDownBox(frame, middle:GetWidth() + 50)
	elseif HasBackdrop(frame, 'edgeFile', 'ui%-tooltip%-border') then
		frame:SetTemplate('Transparent')
	elseif HasTexture(corner, 'ui%-tooltip%-border') then -- a border made of textures
		for _, region in next, { frame:GetRegions() } do
			if HasTexture(region, 'ui%-tooltip%-border') or HasTexture(region, 'ui%-optionsframe%-spacer') then
				region:Hide()
			end
		end

		frame:SetTemplate('Transparent')
	end
end

local skinTypes = {
	Button = SkinButton,
	CheckButton = SkinCheckButton,
	EditBox = SkinEditBox,
	Slider = SkinSlider,
	Frame = SkinFrame
}

local function UpdateBackdropColor(backdrop)
	local r, g, b, a = backdrop:GetBackdropColor()
	backdrop.fill:SetTexture(r, g, b, a)
end

local function UpdateBackdropBorderColor(backdrop)
	local r, g, b, a = backdrop:GetBackdropBorderColor()
	backdrop.border:SetTexture(r, g, b, a)
end

-- In a scroll frame the backdrop is drawn over its parent and hides the text and checks,
-- so there the parent draws it and the backdrop only keeps the size.
local function FlattenBackdrop(frame)
	local backdrop = frame.backdrop
	if not backdrop or backdrop.fill then return end

	backdrop.border = frame:CreateTexture(nil, 'BACKGROUND')
	backdrop.border:SetAllPoints(backdrop)

	backdrop.fill = frame:CreateTexture(nil, 'BORDER')
	backdrop.fill:SetInside(backdrop)

	UpdateBackdropColor(backdrop)
	UpdateBackdropBorderColor(backdrop)

	hooksecurefunc(backdrop, 'SetBackdropColor', UpdateBackdropColor)
	hooksecurefunc(backdrop, 'SetBackdropBorderColor', UpdateBackdropBorderColor)

	backdrop:SetAlpha(0)
end

local function SkinChildren(frame, inScroll)
	local scrollChild = frame:IsObjectType('ScrollFrame') and frame:GetScrollChild()

	for _, child in next, { frame:GetChildren() } do
		if not child.obj then -- AceGUI widgets have their own skin
			local childInScroll = inScroll or child == scrollChild
			local skin = skinTypes[child:GetObjectType()]
			if skin then
				skin(child)

				if childInScroll then
					FlattenBackdrop(child)
				end
			end

			SkinChildren(child, childInScroll)
		end
	end
end

local function IsAddOnPage(panel)
	for _, page in ipairs(_G.INTERFACEOPTIONS_ADDONCATEGORIES) do
		if page == panel then
			return true
		end
	end
end

function AS:SkinOptionsPage(panel)
	if panel.obj then return end
	if panel:GetName() and not IsAddOnPage(panel) then return end -- the pages of the game have a name, pages added to its list by a client mod don't

	SkinChildren(panel)
	E:Delay(0.05, SkinChildren, panel) -- some pages are only filled after they are shown
end

S:AddCallback('AddOnSkins_InterfaceOptions', function()
	if not E.private.addOnSkins.InterfaceOptions then return end

	hooksecurefunc('InterfaceOptionsList_DisplayPanel', function(panel)
		AS:SkinOptionsPage(panel)
	end)
end)
