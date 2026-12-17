local mod	= DBM:NewMod("TormentoftheSayaad", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3485)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(3052)

mod:RegisterCombat("combat")
