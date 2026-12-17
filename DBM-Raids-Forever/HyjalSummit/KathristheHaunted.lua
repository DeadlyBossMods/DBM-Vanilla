local mod	= DBM:NewMod("KathristheHaunted", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(250077)
mod:SetEncounterID(3346)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Soul Tether (3 s cast, then a 30 s channel) puts Soul Rip on players for 5 s; when it ends, a Fragmented Soul spawns from each of them,
--exactly 8.0 s after the cast start. Souls left alive cast Malady (stacking raid damage) at the latest ~1.8 s after her Soul Tether
--channel ends, 33.0 s after the cast start; some cast it earlier, during the channel (7 pulls).
--Soul Rip is 1269555 on 5 players, then 1286298 on 8, then 1286299 on 10. Soul Tether is health-based: Kathris starts at ~40%
--and casts it at 30.7-32.8%, 19.6-22.8% and 10.0-10.7%. Her health is secret, so there's no timer for the next one.
--Spell IDs are secret and every Kathris cast looks the same at its start, but they end differently: Shrouding Bolt and Shriek stop within
--2.02 s, Haunt turns into a channel after 1.5 s, Soul Tether after 3.0 s. A cast still running 2.3 s in without a channel is Soul Tether.
local timerSoulsSpawn			= mod:NewAddsTimer(5.7, 1269555, nil, nil, nil, 1, nil, nil, nil, 1, 3)
local timerSoulTether			= mod:NewCastTimer(30.7, 1270498, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)--the channel ends 33.0 s after the cast start

mod:AddAuraSoundOption({1269555, 1286298, 1286299}, true, 1269555, 1, 1, "targetyou", 2, 0)--Soul Rip
mod:AddAuraSoundOption(1294620, true, 1294620, 1, 1, "fearyou", 19, 0)--Aura of Fear
mod:AddAuraSoundOption(1289433, true, 1289433, 1, 2, "watchfeet", 8, 0)--Shadow Vent GTFO
--https://www.wowhead.com/forever/spell=1289435/tortured-mind aura?
--https://www.wowhead.com/forever/spell=1289433/shadow-vent a gtfo aura?

local castStart

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

local function checkSoulTether(self, startTime)
	if castStart ~= startTime or not self:AntiSpam(30, 1) then return end
	timerSoulsSpawn:Start()
	timerSoulTether:Start()
end

function mod:OnLimitedCombatStart()
	castStart = nil
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_STOP_UNFILTERED", "UNIT_SPELLCAST_INTERRUPTED_UNFILTERED",
		"UNIT_SPELLCAST_CHANNEL_START_UNFILTERED", "UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--The same cast arrives on every token showing her, and a running cast can get a second START; a cast counts from its first START until it
--stops or turns into a channel
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if castStart or not isBoss(uId) then return end
	castStart = GetTime()
	self:Schedule(2.3, checkSoulTether, self, castStart)
end

function mod:UNIT_SPELLCAST_STOP_UNFILTERED(uId)
	if castStart and isBoss(uId) then
		castStart = nil
	end
end
mod.UNIT_SPELLCAST_INTERRUPTED_UNFILTERED = mod.UNIT_SPELLCAST_STOP_UNFILTERED
mod.UNIT_SPELLCAST_CHANNEL_START_UNFILTERED = mod.UNIT_SPELLCAST_STOP_UNFILTERED
mod.UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED = mod.UNIT_SPELLCAST_STOP_UNFILTERED
