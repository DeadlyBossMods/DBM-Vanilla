local mod	= DBM:NewMod("GharalistheAbyssal", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(250075)
mod:SetEncounterID(3345)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Gharalis is possessed by the banshee Kathris (254472). At ~1% he becomes untargetable and she comes out; killing her sends her back in
--(Unstable Possession), reviving him at full health. Addons see the untargeting as UNIT_TARGETABLE_CHANGED on a skull-level unit, and the
--revive only by his next cast start (Rotting Spit, 3.3-3.5 s after the Possession). Spell IDs are secret, but his two cast bars differ in
--length: Rotting Spit 3.0 s, Boiling Scream 2.0 s, so a finished Rotting Spit is recognized and the next one timed from it (15.8-19.4 apart,
--start to start; 2 pulls). Boiling Scream (raid damage over time, the main damage) is irregular, only the first after the pull and after a
--revive is timed. Vicious Bite (tank) is instant and invisible to addons.
--Reeking Miasma: instant cast, then a 5-8 s debuff on 3 players that pulses ~340 on them and everyone near them every 1.5 s. The cast is
--invisible (first at 14.0-15.7, then 16.9-22.8 apart, so only the first is timed); the debuff gets an aura sound.
local timerRottingSpitCD		= mod:NewVarCountTimer("v12.8-16.4", 1263726, nil, nil, nil, 3)--from the end of the previous 3 s cast
local timerBoilingScreamCD		= mod:NewVarTimer("v11.8-12.1", 1263086, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerReekingMiasmaCD		= mod:NewVarTimer("v14.0-15.7", 1298627, nil, nil, nil, 3)

--Reeking Miasma ends when you jump in the water (no "cleanse" voice, so "run out"). Rotting Spit leaves a pool; its debuff gets a GTFO sound.
mod:AddAuraSoundOption(1298627, true, 1298627, 1, 1, "runout", 2, 0)--Reeking Miasma on you: into the water
mod:AddAuraSoundOption(1263738, true, 1263726, 1, 2, "watchfeet", 8, 0)--Rotting Spit pool GTFO
mod:AddAuraSoundOption(1287735, true, 1287735, 1, 1, "stunyou", 19, 0)--Piercing Wail
mod:AddAuraSoundOption(1263129, true, 1263129, 1, 1, "dotyou", 2, 0)--Vicious Bite tank debuff

mod.vb.spitCount = 0
mod.vb.bansheeOut = false
local castStart

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

function mod:OnLimitedCombatStart()
	self.vb.spitCount = 0
	self.vb.bansheeOut = false
	castStart = nil
	timerRottingSpitCD:Start("v8.1-8.4", 1)
	timerBoilingScreamCD:Start()
	timerReekingMiasmaCD:Start()
	self:RegisterShortTermEvents(true, "UNIT_TARGETABLE_CHANGED_UNFILTERED", "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
		"UNIT_SPELLCAST_STOP_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--Gharalis turns untargetable: the banshee is out, his timers stop
function mod:UNIT_TARGETABLE_CHANGED_UNFILTERED(uId)
	if not self.vb.bansheeOut and UnitLevel(uId) == -1 and not UnitCanAttack("player", uId) then
		self.vb.bansheeOut = true
		castStart = nil
		timerRottingSpitCD:Stop()
		timerBoilingScreamCD:Stop()
		timerReekingMiasmaCD:Stop()
	end
end

--The same cast arrives on every token showing him (nameplate, target, focus...), and a running cast can get a second START (new cast bar
--ID, no STOP in between); a cast counts from its first START until his next STOP. His first cast after the banshee phase means he's back.
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not isBoss(uId) then return end
	if self.vb.bansheeOut then
		self.vb.bansheeOut = false
		timerBoilingScreamCD:Start("v3.6-4.8")
	end
	if not castStart then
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
	if castTime > 2.5 and castTime < 3.5 and self:AntiSpam(5, 1) then
		self.vb.spitCount = self.vb.spitCount + 1
		timerRottingSpitCD:Start(nil, self.vb.spitCount + 1)
	end
end
