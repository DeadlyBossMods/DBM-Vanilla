local mod	= DBM:NewMod("KhaliththeDreadspinner", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3489)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(3052)

mod:RegisterCombat("combat")

mod:AddAuraSoundOption(1308207, nil, 1308207, 1, 1, "fixateyou", 19, 0)
