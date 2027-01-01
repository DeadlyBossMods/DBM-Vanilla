local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local isWrath = DBM:IsWrath()
local catID
if isBCC or isClassic then
	catID = 4
elseif isWrath then--Wrath classic
	catID = 3
else--Cataclysm classic
	catID = 5
end
local mod	= DBM:NewMod("EdgeOfMadness", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15083)
mod:SetEncounterID(788)
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 24684 24699 24683 24646",
		"SPELL_AURA_APPLIED 24664 8269 24699",
		"SPELL_SUMMON 24728 24683"
	)

	--TODO, this mod was a huge mess, wrong spellIds, duplicate events. So It needs heavy review with logs
	--Regular Warnings
	local warnIllusions	= mod:Warning({type = "spell", spellId = 24728, color = 1, legacyOption = "announce24728spell"})
	local warnSleep		= mod:Warning({type = "spell", spellId = 24664, color = 1, legacyOption = "announce24664spell"})
	local warnChainBurn	= mod:Warning({type = "spell", spellId = 24684, color = 1, legacyOption = "announce24684spell"})
	local warnFrenzy	= mod:Warning({type = "spell", spellId = 8269, color = 1, legacyOption = "announce8269spell"})
	local warnVanish	= mod:Warning({type = "spell", spellId = 24699, color = 1, legacyOption = "announce24699spell"})
	local warnCloud		= mod:Warning({type = "spell", spellId = 24683, color = 1, legacyOption = "announce24683spell"})

	--Special Warnings
	local warnKite	= mod:Warning({type = "move", spellId = 24646, color = 1, special = true, optionDefault = true, voiceVersion = 2, voice = "keepmove", legacyOption = "SpecWarn24646move"})

	local timerSleep	= mod:NewBuffActiveTimer(6, 24664, nil, nil, nil, 3)
	local timerCloud	= mod:NewBuffActiveTimer(15, 24683, nil, nil, nil, 3)
	local timerKite		= mod:NewBuffActiveTimer(15, 24646)

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(24684) then
			warnChainBurn:Show()
		elseif args:IsSpell(24699) and args:IsSrcTypeHostile() then
			warnVanish:Show()
		elseif args:IsSpell(24683) then
			warnCloud:Show()
			timerCloud:Start()
		elseif args:IsSpell(24646) then -- Gri'lek kiting
			warnKite:Show()
			warnKite:Play("keepmove")
			timerKite:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(24664) and args:IsDestTypePlayer() and  self:AntiSpam(3, 1) then
			warnSleep:Show()
			timerSleep:Start()
		elseif args:IsSpell(24699) and args:IsDestTypeHostile() then
			warnFrenzy:Show()
		end
	end

	function mod:SPELL_SUMMON(args)
		if args:IsSpell(24728) then
			warnIllusions:Show()
		--elseif args:IsSpell(24683) then
		--	warnCloud:Show()
		--	timerCloud:Start()
		end
	end
end
