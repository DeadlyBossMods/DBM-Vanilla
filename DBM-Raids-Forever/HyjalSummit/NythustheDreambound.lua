local mod	= DBM:NewMod("NythustheDreambound", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3348)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--TODO, record audio for good buff?
mod:AddAuraSoundOption(1315237, true, 1315237, 1, 1, "debuffyou", 17, 0)--Breath of Decay on player
mod:AddAuraSoundOption(1315237, "Tank", 1315237, 1, 1, "tauntboss", 2, 0, nil, nil, "cotank", "cotank")--Breath of Decay on cotank
mod:AddAuraSoundOption(1271000, nil, 1271000, 1, 1, "stunyou", 19, 0)--Crushing Brambles
--mod:AddAuraSoundOption(1270810, nil, 1270810, 1, 1, "goodbuff", 21, 0)--Unstable Dream
