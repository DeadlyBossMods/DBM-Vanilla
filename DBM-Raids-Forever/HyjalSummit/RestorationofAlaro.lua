local mod	= DBM:NewMod("RestorationofAlaro", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3342)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--TODO add https://www.wowhead.com/forever/spell=1288558/enfeeble aura sound if cast itself can't be disambiguated
mod:AddAuraSoundOption(1288561, true, 1288561, 1, 1, "debuffyou", 17, 0)--Faerie Fire (Tank debuff)
mod:AddAuraSoundOption(1331079, false, 1331079, 1, 1, "dotyou", 19, 0)--Moonfire (hard hitting dot)
