local mod	= DBM:NewMod("Umbrinoth", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3488)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(3052)

mod:RegisterCombat("combat")

local timerBerserk			= mod:NewBerserkTimer(514)--8:34 according to wowhead

function mod:OnLimitedCombatStart(delay)
	timerBerserk:Start(-delay)
end
