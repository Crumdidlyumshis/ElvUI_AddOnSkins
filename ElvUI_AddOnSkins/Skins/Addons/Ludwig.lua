local E, L, V, P, G = unpack(ElvUI)
local AS = E:GetModule('AddOnSkins')
local S = E:GetModule('Skins')

if not AS:IsAddonLODorEnabled('Ludwig') then return end

local _G = _G

-- Ludwig 1.8.7

S:AddCallbackForAddon('Ludwig', 'Ludwig', function()
	if not E.private.addOnSkins.Ludwig then return end

	local LudwigFrame = _G.LudwigFrame
	LudwigFrame:StripTextures()
	LudwigFrame:CreateBackdrop('Transparent')
	LudwigFrame.backdrop:Point('TOPLEFT', 10, -11)
	LudwigFrame.backdrop:Point('BOTTOMRIGHT', -31, 70)

	_G.LudwigFrameIcon:Kill()
	_G.LudwigFrameRefresh:Kill()

	S:HandleCloseButton(_G.LudwigFrameCloseButton, LudwigFrame.backdrop)

	S:HandleEditBox(_G.LudwigFrameSearch)
	S:HandleEditBox(_G.LudwigFrameMinLevel)
	S:HandleEditBox(_G.LudwigFrameMaxLevel)
	S:HandleCloseButton(_G.LudwigFrameReset)

	_G.LudwigFrameScroll:StripTextures()
	S:HandleScrollBar(_G.LudwigFrameScrollScrollBar)

	S:HandleDropDownBox(_G.LudwigFrameQuality, 120)
	S:HandleDropDownBox(_G.LudwigFrameType, 230)
end)
