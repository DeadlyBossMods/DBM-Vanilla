local mod	= DBM:NewMod("TrackerStillwind", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3343)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

mod:AddAuraSoundOption(1288908, true, 1288908, 1, 1, "debuffyou", 17, 0)--Pierce Armor on player
mod:AddAuraSoundOption(1288908, "Tank", 1288908, 1, 1, "tauntboss", 2, 0, nil, nil, "cotank", "cotank")--Pierce Armor on cotank
