local mod	= DBM:NewMod("Bandalar", "DBM-Raids-Vanilla", 9)

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3337)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")
