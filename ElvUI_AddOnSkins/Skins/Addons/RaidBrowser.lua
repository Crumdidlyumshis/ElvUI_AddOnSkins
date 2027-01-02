local E, L, V, P, G = unpack(ElvUI)
local AS = E:GetModule('AddOnSkins')
local S = E:GetModule('Skins')

if not AS:IsAddonLODorEnabled('RaidBrowser') then return end

local _G = _G

-- RaidBrowser 1.3.0

S:AddCallbackForAddon('RaidBrowser', 'RaidBrowser', function()
	if not E.private.addOnSkins.RaidBrowser then return end

	local LFRBrowseFrame = _G.LFRBrowseFrame

	-- in line with the buttons at the bottom
	local saveButton = _G.RaidBrowserRaidSetSaveButton
	S:HandleButton(saveButton)
	saveButton:Size(110, 24)
	saveButton:ClearAllPoints()
	saveButton:Point('TOPLEFT', LFRBrowseFrame, 19, -42)

	local raidSetMenu = _G.RaidBrowserRaidSetMenu
	S:HandleDropDownBox(raidSetMenu, 239)
	raidSetMenu:ClearAllPoints()
	raidSetMenu:Point('TOPLEFT', LFRBrowseFrame, 113, -40)
end)
