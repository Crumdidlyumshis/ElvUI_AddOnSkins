local E, L, V, P, G = unpack(ElvUI)
local AS = E:GetModule('AddOnSkins')
local S = E:GetModule('Skins')

local _G = _G
local ipairs = ipairs

if not AS:IsAddonLODorEnabled('LuxShoulderCam') then return end

S:AddCallbackForAddon('LuxShoulderCam', 'LuxShoulderCam', function()
	if not E.private.addOnSkins.LuxShoulderCam then return end

	_G.lscFrame:SetTemplate('Transparent')

	for _, button in ipairs({ _G.lscBtnRaise, _G.lscBtnLower, _G.lscBtnRight, _G.lscBtnLeft, _G.lscBtnReset, _G.lscBtnClose }) do
		S:HandleButton(button)
	end
end)
