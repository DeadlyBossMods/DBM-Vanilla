local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 3
else--retail or wrath classic and later
	catID = 2
end
local mod	= DBM:NewMod("Moam", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15340)
mod:SetEncounterID(720)
mod:SetModelID(15392)
mod:SetZone(509)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 25685",
		"SPELL_AURA_REMOVED 25685"
	)

	--Energize is mode boss goes in during Summon Mana Fiend Phase
	--TODO, update timrs on mana drains/etc
	--TODO, verify if arcane eruption wll always be the same
	--"Arcane Eruption-25672-npc:15340 = pull:325.8", -- [1]
	local warnStoneform		= mod:Warning({type = "spell", spellId = 25685, color = 2, legacyOption = "announce25685spell"})

	local timerStoneform	= mod:NewNextTimer(90, 25685, nil, nil, nil, 6)
	local timerStoneformDur	= mod:NewBuffActiveTimer(90, 25685, nil, nil, nil, 6)

	function mod:OnCombatStart()
		timerStoneform:Start()
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(25685) then
			warnStoneform:Show()
			timerStoneformDur:Start()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(25685) then
			timerStoneformDur:Stop()
			timerStoneform:Start()
		end
	end
end
