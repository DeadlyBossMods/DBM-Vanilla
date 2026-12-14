local mod	= DBM:NewMod("Bandalar", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(249790)
mod:SetEncounterID(3337)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--60.7 s cycle (1 pull): Force of Nature (channel, 7 Treants) at 20.3, Entangling Roots +25.6, Heaven's Wrath +29.2 (3 players, 6 s debuff,
--then hits them and anyone near them). Force of Nature is the boss's only channel, so it's detected as a channel start on a hostile
--skull-level unit to resync; without that unit, the cycle keeps running on time. Wild Slash (tank) is 18.2-21.8 apart, only the first is timed.
local warnRoots					= mod:NewCountAnnounce(1250381, 3)
local specWarnForceOfNature		= mod:NewSpecialWarningSwitchCount(1250316, "-Healer", nil, nil, 1, 2, nil, nil, "killmob")
local specWarnHeavensWrath		= mod:NewSpecialWarningCount(1250387, nil, nil, nil, 2, 2, nil, nil, "scatter")

local timerForceOfNatureCD		= mod:NewCDCountTimer(60.7, 1250316, nil, nil, nil, 1)
local timerRootsCD				= mod:NewCDCountTimer(25.6, 1250381, nil, nil, nil, 3)
local timerHeavensWrathCD		= mod:NewCDCountTimer(29.2, 1250387, nil, nil, nil, 3)
local timerWildSlashCD			= mod:NewCDTimer(14.3, 1250494, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

mod:AddAuraSoundOption(1250387, true, 1250387, 1, 1, "runout", 2, 0)--Heaven's Wrath
mod:AddAuraSoundOption(1250381, true, 1250381, 1, 1, "debuffyou", 17, 0)--Roots

mod.vb.natureCount = 0

---@param self DBMMod
local function roots(self, count)
	warnRoots:Show(count)
end

---@param self DBMMod
local function heavensWrath(self, count)
	specWarnHeavensWrath:Show(count)
	specWarnHeavensWrath:Play("scatter")
end

local forceOfNatureFallback

---@param self DBMMod
local function forceOfNature(self)
	self.vb.natureCount = self.vb.natureCount + 1
	local count = self.vb.natureCount
	specWarnForceOfNature:Show(count)
	specWarnForceOfNature:Play("killmob")
	self:Unschedule(roots)
	self:Unschedule(heavensWrath)
	self:Unschedule(forceOfNatureFallback)
	timerRootsCD:Stop()
	timerHeavensWrathCD:Stop()
	timerForceOfNatureCD:Stop()
	timerRootsCD:Start(25.6, count)
	timerHeavensWrathCD:Start(29.2, count)
	timerForceOfNatureCD:Start(60.7, count + 1)
	self:Schedule(25.6, roots, self, count)
	self:Schedule(29.2, heavensWrath, self, count)
	self:Schedule(61.5, forceOfNatureFallback, self)
end

--Runs when the channel wasn't seen in time; the shared throttle keeps a late detection from counting twice
---@param self DBMMod
forceOfNatureFallback = function(self)
	if self:AntiSpam(20, 1) then
		forceOfNature(self)
	end
end

function mod:OnLimitedCombatStart(delay)
	self.vb.natureCount = 0
	timerWildSlashCD:Start(14.3 - delay)
	timerForceOfNatureCD:Start(20.3 - delay, 1)
	timerRootsCD:Start(45.9 - delay, 1)
	timerHeavensWrathCD:Start(49.5 - delay, 1)
	self:Schedule(21.1 - delay, forceOfNatureFallback, self)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--Spell ID is secret; the channel arrives on every token showing the boss and restarts mid-channel
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if UnitLevel(uId) == -1 and UnitCanAttack("player", uId) and self:AntiSpam(20, 1) then
		forceOfNature(self)
	end
end
