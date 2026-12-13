local mod	= DBM:NewMod("ElderTangleclaw", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3486)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(3052)

mod:RegisterCombat("combat")

mod:AddAuraSoundOption(1301177, nil, 1301177, 1, 1, "stunyou", 19, 0)--Crushing Waters
