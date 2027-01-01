local mod	= DBM:NewMod("TimeLostBattalion", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3339)
--mod:SetCreatureID(0)--Creature ID needed (261790 Astraea)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Three bosses join one after another: Vaelorian (mana) at the pull, Basaltus (rage) at ~34, Astraea (rage) at ~107 (1 pull).
--Spell IDs, names and GUIDs are secret; level, hostility, power type and whether a unit has a target aren't.
--Boulder Toss (Basaltus, 2.0 s cast): he drops his target within 0.05 s of the cast start and throws at a spot on the
--ground (no player target, also not in the combat log); the boulder rolls through 1-2 players 3.1-3.6 s after the start.
--His other cast, Avalanche Wave (4.0 s), keeps the tank targeted until it ends. Astraea has no cast bars, only instants
--and a channel, so a skull-level rage unit's cast start followed by a target loss is Boulder Toss (6 of 6 in the log).
local warnBoulderToss			= mod:Warning({type = "dodge", spellId = 1291080, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1291080dodge"})

--Not sure what to do with all these debuffs yet so commented til priorities and sounds chosen
--mod:AddAuraSoundOption(1291147, true, 1291147, 1, 1, "runout", 2, 0)--Phase Rend
--mod:AddAuraSoundOption(1313152, true, 1313152, 1, 1, "runout", 2, 0)--Curse of the Mountain
mod:AddAuraSoundOption(1290729, true, 1290729, 1, 1, "scatter", 2, 0)--Fel Kindling
mod:AddAuraSoundOption(1290793, true, 1290793, 1, 1, "poolyou", 18, 0)--Chaos Brand
mod:AddAuraSoundOption(1313148, true, 1313148, 1, 2, "watchfeet", 8, 0)--Fel Fire (ground)
mod:AddAuraSoundOption(1294208, true, 1294208, 1, 1, "slowyou", 20, 0)--Slow Poison
--Astraea's Arcane Bloom (1313330) explodes after 5.0 s on its player and everyone near them; each player hit gets a ground effect (1291383)
mod:AddAuraSoundOption(1313330, true, 1313330, 1, 1, "bombyou", 12, 0)--Arcane Bloom (bomb)
mod:AddAuraSoundOption(1291383, true, 1291383, 1, 2, "watchfeet", 8, 0)--Arcane Bloom (ground)

local castStart

local function isBasaltus(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId) and UnitPowerType(uId) == Enum.PowerType.Rage
end

function mod:OnLimitedCombatStart()
	castStart = nil
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_STOP_UNFILTERED", "UNIT_TARGET_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--The same cast arrives on every token showing him and can restart once; a cast counts from its first START until his STOP
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not castStart and isBasaltus(uId) then
		castStart = GetTime()
	end
end

function mod:UNIT_SPELLCAST_STOP_UNFILTERED(uId)
	if castStart and isBasaltus(uId) then
		castStart = nil
	end
end

function mod:UNIT_TARGET_UNFILTERED(uId)
	if castStart and GetTime() - castStart < 0.3 and isBasaltus(uId) and not UnitExists(uId .. "target") and self:AntiSpam(5, 1) then
		warnBoulderToss:Show()
		warnBoulderToss:Play("watchstep")
	end
end
