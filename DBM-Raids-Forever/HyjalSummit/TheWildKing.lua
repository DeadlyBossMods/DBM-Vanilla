local mod	= DBM:NewMod("TheWildKing", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3349)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

mod:AddAuraSoundOption(1327369, true, 1327369, 1, 1, "fixateyou", 19, 0)--Fixate
mod:AddAuraSoundOption(1269603, true, 1269603, 1, 1, "debuffyou", 17, 0)--Dire Laceration on player
mod:AddAuraSoundOption(1269603, "Tank", 1269603, 1, 1, "tauntboss", 2, 0, nil, nil, "cotank", "cotank")--Dire Laceration on cotank
mod:AddAuraSoundOption(1269585, true, 1269585, 1, 3, "fearyou", 19, 0)--Not dodging Dreadful Screech
mod:AddAuraSoundOption(1269877, true, 1269877, 1, 3, "stunyou", 19, 0)--Not dodging Savage Slam
mod:AddAuraSoundOption(1269532, true, 1269532, 1, 2, "watchfeet", 8, 0)--Assimilation (GTFO that heals boss if you stand in it)
