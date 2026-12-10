local mod	= DBM:NewMod("SylvestrisandStormwraith", "DBM-Raids-Vanilla", 9)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3340)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")
