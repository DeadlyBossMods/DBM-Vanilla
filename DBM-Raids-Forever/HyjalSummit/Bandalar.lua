local mod	= DBM:NewMod("Bandalar", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(249790)
mod:SetEncounterID(3337)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--60.7 s cycle (2 pulls): Force of Nature (channel, 7 Treants) at 20.3, Entangling Roots +25.6, Heaven's Wrath +29.2 (3 players, 6 s debuff,
--then hits them and anyone near them). Force of Nature is the boss's only channel, so it's detected as a channel start on a hostile
--skull-level unit to resync; without that unit, the cycle keeps running on time.
--Spell IDs and auras are secret, but his cast bars differ in length: Wild Slash 1.0 s, Heaven's Wrath 2.0 s (1.98-2.02), Entangling
--Roots 3.0 s (magic, on 5 players). A finished cast is recognized by its length: Wild Slash times the next one (18.2-21.9 start to
--start), Roots tells magic dispellers to dispel, Heaven's Wrath gets a silent warning. Who has which debuff can't be seen, so only
--the aura sounds (played by the client) are personal.
--Regular Warnings
local warnRoots					= mod:Warning({type = "count", spellId = 1250381, color = 2, legacyOption = "announce1250381count"})
local warnHeavensWrath			= mod:Warning({type = "count", spellId = 1250387, color = 2, sound = false, legacyOption = "announce1250387count"})
--Special Warnings
local warnForceOfNature		= mod:Warning({type = "switchcount", spellId = 1250316, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn1250316switchcount"})
local warnRootsDispel		= mod:Warning({type = "dispel", spellId = 1250381, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn1250381dispel"})

local timerForceOfNatureCD		= mod:NewCDCountTimer(60.7, 1250316, nil, nil, nil, 1)
local timerRootsCD				= mod:NewCDCountTimer(25.6, 1250381, nil, nil, nil, 3)
local timerHeavensWrathCD		= mod:NewCDCountTimer(29.2, 1250387, nil, nil, nil, 3)
local timerWildSlashCD			= mod:NewVarTimer("v17.2-20.9", 1250494, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

mod:AddAuraSoundOption(1250387, true, 1250387, 1, 1, "bombyou", 12, 0)--Heaven's Wrath
mod:AddAuraSoundOption(1250381, true, 1250381, 1, 1, "debuffyou", 17, 0)--Roots

mod.vb.natureCount = 0
local castStart

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

---@param self DBMMod
local function roots(self, count)
	warnRoots:Show(count)
end

local forceOfNatureFallback

---@param self DBMMod
local function forceOfNature(self)
	self.vb.natureCount = self.vb.natureCount + 1
	local count = self.vb.natureCount
	warnForceOfNature:Show(count)
	warnForceOfNature:Play("killmob")
	self:Unschedule(roots)
	self:Unschedule(forceOfNatureFallback)
	timerRootsCD:Stop()
	timerHeavensWrathCD:Stop()
	timerForceOfNatureCD:Stop()
	timerRootsCD:Start(25.6, count)
	timerHeavensWrathCD:Start(29.2, count)
	timerForceOfNatureCD:Start(60.7, count + 1)
	self:Schedule(25.6, roots, self, count)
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
	castStart = nil
	timerWildSlashCD:Start("v13.7-14.3")
	timerForceOfNatureCD:Start(20.3 - delay, 1)
	timerRootsCD:Start(45.9 - delay, 1)
	timerHeavensWrathCD:Start(49.5 - delay, 1)
	self:Schedule(21.1 - delay, forceOfNatureFallback, self)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED", "UNIT_SPELLCAST_START_UNFILTERED",
		"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED", "UNIT_SPELLCAST_STOP_UNFILTERED")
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

--The same cast arrives on every token showing him, and a running cast can get a second START (new cast bar ID, no STOP in
--between); a cast counts from its first START until his next STOP. SUCCEEDED comes before STOP.
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not castStart and isBoss(uId) then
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
	if castTime > 2.5 and castTime < 3.5 and self:AntiSpam(5, 2) then--Entangling Roots
		warnRootsDispel:Show(DBM_COMMON_L.ALLIES)
		warnRootsDispel:Play("helpdispel")
	elseif castTime > 1.5 and castTime < 2.5 and self:AntiSpam(5, 4) then--Heaven's Wrath
		warnHeavensWrath:Show(self.vb.natureCount)
	elseif castTime > 0.5 and castTime < 1.5 and self:AntiSpam(5, 3) then--Wild Slash
		timerWildSlashCD:Start()
	end
end
