local mod	= DBM:NewMod("CouncilofThorns", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3347)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--TODO, record custom audio for https://www.wowhead.com/forever/spell=1289126/emerald-weakness and https://www.wowhead.com/forever/spell=1289131/astral-weakness
--TODO https://www.wowhead.com/forever/spell=1335345/arcane-weakness also a thing? it only affected single player while others consistently affected half the raid
--mod:AddAuraSoundOption(1289126, true, 1289126, 1, 1, "emeraldyou", 21, 0)--Emerald Weakness
--mod:AddAuraSoundOption(1289131, true, 1289131, 1, 1, "astralyou", 21, 0)--Astral Weakness
mod:AddAuraSoundOption(1289130, true, 1289130, 1, 2, "watchfeet", 8, 0)--Hurricane GTFO
