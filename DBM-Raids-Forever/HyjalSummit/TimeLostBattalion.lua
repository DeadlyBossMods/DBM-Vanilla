local mod	= DBM:NewMod("TimeLostBattalion", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3339)
--mod:SetCreatureID(0)--Creature ID needed (261790 Astraea)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Not sure what to do with all these debuffs yet so commented til priorities and sounds chosen
--mod:AddAuraSoundOption(1291147, true, 1291147, 1, 1, "runout", 2, 0)--Phase Rend
--mod:AddAuraSoundOption(1313330, true, 1313330, 1, 1, "runout", 2, 0)--Arcane Bloom
--mod:AddAuraSoundOption(1313152, true, 1313152, 1, 1, "runout", 2, 0)--Curse of the Mountain
mod:AddAuraSoundOption(1290729, true, 1290729, 1, 1, "scatter", 2, 0)--Fel Kindling
mod:AddAuraSoundOption(1290793, true, 1290793, 1, 1, "poolyou", 18, 0)--Chaos Brand
--TODO, is https://www.wowhead.com/forever/spell=1313148/fel-fire a GTFO or a dot? if a GTFO then add a type 2 aura sound for it
mod:AddAuraSoundOption(1294208, true, 1294208, 1, 1, "slowyou", 20, 0)--Slow Poison
mod:AddAuraSoundOption(1291383, true, 1291383, 1, 1, "dotyou", 19, 0)--Arcane Bloom (hard hitting dot)
