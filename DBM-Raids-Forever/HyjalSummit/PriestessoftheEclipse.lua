local mod	= DBM:NewMod("PriestessoftheEclipse", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3341)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--TODO: Add custom audio to one or both marks if instruction is to "find other pooltype" and stack them
mod:AddAuraSoundOption(1271351, true, 1271351, 1, 1, "poolyou", 18, 0)--Lunar Mark (star)
mod:AddAuraSoundOption(1271414, true, 1271351, 1, 2, "watchfeet", 8, 0)--Collapsing Star GTFO (left by lunar mark)
mod:AddAuraSoundOption(1271352, true, 1271352, 1, 1, "poolyou", 18, 0)--Umbral Mark (void pool)
mod:AddAuraSoundOption(1270650, true, 1270650, 1, 1, "runout", 2, 0)--Lunar Fire on Player
mod:AddAuraSoundOption(1270650, "Tank", 1270650, 1, 1, "tauntboss", 2, 0, nil, nil, "cotank", "cotank")--Lunar Fire on CoTank
