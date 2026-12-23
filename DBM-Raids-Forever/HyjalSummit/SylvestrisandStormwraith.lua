local mod	= DBM:NewMod("SylvestrisandStormwraith", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3340)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Shared health (1 pull): Sylvestris alone until ~79% (Elune's Grace at 54.7), then Stormwraith alone, both from ~55% (140).
--Health or time? Unclear from one pull; boss health is secret to addons either way.
--Stormwraith's abilities (Storm Leap 15-17 apart, Ruination 31-33 apart, Rupture) are instant and invisible to addons.
--Sylvestris' cast bars: Ricochet 2.0 s (random player, bounces up to ~13 yd, up to 7 players: spread), Charged Shot 4.0 s
--(tank). Spell IDs are secret, so a finished cast is recognized by its length and restarts its own timer (start to start:
--Ricochet 8.5-13.3, Charged Shot 15.8-21.9). Stormwraith has no cast bars, so any skull-level cast is hers.
local timerRicochetCD			= mod:NewVarTimer("v6.5-11.3", 1272758, nil, nil, nil, 3)--from the end of the 2 s cast
local timerChargedShotCD		= mod:NewVarTimer("v11.8-17.9", 1272771, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--from the end of the 4 s cast

--Rain of Arrows (Sylvestris): instant, so only its debuff on players standing in it is a cue; 8-35% of max health per
--1 s tick, 1-3 ticks per stay (1 pull), enough to kill. "Run out", played by the client for the player in it.
mod:AddAuraSoundOption(1272606, true, 1272606, 1, 2, "runout", 2, 0)--Rain of Arrows GTFO
mod:AddAuraSoundOption(1272962, true, 1272962, 1, 3, "slowyou", 2, 0)--Storm Leap
--https://www.wowhead.com/forever/spell=1272973/ruination priority dispel curse, but probably don't need aura sound for it if we can disambiguate cast

local castStart

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

function mod:OnLimitedCombatStart(delay)
	castStart = nil
	timerRicochetCD:Start(9.8 - delay)
	timerChargedShotCD:Start(11.8 - delay)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
		"UNIT_SPELLCAST_STOP_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--The same cast arrives on every token showing her, and a running cast can get a second START; a cast counts from its
--first START until her STOP. A start older than 5 s is stale: the end of that cast was missed (she went out of sight).
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if (not castStart or GetTime() - castStart > 5) and isBoss(uId) then
		castStart = GetTime()
	end
end

function mod:UNIT_SPELLCAST_STOP_UNFILTERED(uId)
	if castStart and isBoss(uId) then
		castStart = nil
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId)
	if not castStart or not isBoss(uId) then return end
	local castTime = GetTime() - castStart
	castStart = nil
	if castTime > 1.5 and castTime < 2.5 and self:AntiSpam(3, 1) then--Ricochet
		timerRicochetCD:Start()
	elseif castTime > 3.5 and castTime < 4.5 and self:AntiSpam(3, 2) then--Charged Shot
		timerChargedShotCD:Start()
	end
end
