local mod	= DBM:NewMod("Amethrax", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3484)
mod:SetCreatureID(259907)
mod:SetZone(3052)

mod:RegisterCombat("combat")

mod:AddAuraSoundOption(1303673, "Tank", 1322304, 1, 1, "tauntboss", 12, 0, nil, nil, "cotank")--Jagged Wounds (debuff from Crystal Breaker)
