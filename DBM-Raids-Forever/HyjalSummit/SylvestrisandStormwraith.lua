local mod	= DBM:NewMod("SylvestrisandStormwraith", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3340)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

mod:AddAuraSoundOption(1272606, true, 1272606, 1, 2, "watchfeet", 2, 0)--Rain of Arrows GTFO
mod:AddAuraSoundOption(1272962, true, 1272962, 1, 3, "slowyou", 2, 0)--Storm Leap
--https://www.wowhead.com/forever/spell=1272973/ruination priority dispel curse, but probably don't need aura sound for it if we can disambiguate cast
