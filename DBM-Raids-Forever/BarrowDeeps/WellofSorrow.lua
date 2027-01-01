local mod	= DBM:NewMod("WellofSorrow", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(259866)
mod:SetEncounterID(3483)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--The Well has no unit on Forever, so none of its casts are visible (timings from 4 pulls)
--Hydraulic Press (1293599, tank hit) isn't timed: 15.2-23.8 apart
--Violent Swell (1293604) only starts after 4-7 deaths, not on a clock
--Power Overwhelming: 3 random players get a stacking DoT (1293537) at cast end; a dying Corrupted Tear seems to clear it from one player.
--Cast every 30.3, but when it's due during a Merciless Flood cast it waits and starts 0.42 after the Flood. Summon Tears (every 40) waits the same way.
--Merciless Flood (2.0 s cast, frost damage to the whole raid) lands 23.8-27.2 after the pull, then 23.0-31.7 apart with no visible pattern.
--It's found afterwards in the raid's health updates: the frame within its window (22.5-33.5 after the last one) with the most raid members
--updating, including frost damage (UNIT_COMBAT school 16). Heals and DoT ticks update fewer at once. Found 16 of 17 Floods in 3 pulls;
--the miss (3.7 s off) was with 7 players dead. The events are registered only while a window is open.
--Regular Warnings
local warnPowerOverwhelming		= mod:Warning({type = "count", spellId = 1311134, color = 2, legacyOption = "announce1311134count"})
local warnMercilessFlood		= mod:Warning({type = "sooncount", spellId = 1293569, color = 1, legacyOption = "announce1293569sooncount"})--at the earliest cast start
--Special Warnings
local warnSummonTears		= mod:Warning({type = "switchcount", spellId = 1293400, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn1293400switchcount"})

local timerPowerOverwhelmingCD	= mod:NewCDCountTimer(30.3, 1311134)
local timerMercilessFloodCD		= mod:NewVarCountTimer("v23.0-31.7", 1293569, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)--to the hit, 2.0 s after the cast start
local timerSummonTearsCD		= mod:NewCDCountTimer(40, 1293400, nil, nil, nil, 1)
local timerBerserk				= mod:NewBerserkTimer(240)

mod:AddAuraSoundOption(1293537, nil, 1311134, 1, 1, "debuffyou", 17, 0)--Power Overwhelming debuff on you

mod.vb.powerCount = 0
mod.vb.floodCount = 0
mod.vb.tearsCount = 0

local powerTime -- GetTime() of the last Power Overwhelming warning, 0.4 before its cast starts
local tearsTime -- GetTime() of the last Summon Tears warning, 0.3 before the cast
-- Flood window: the frame (GetTime() value) with the most raid members updating
local bestCount, bestTime
local frameTime, frameCount, frameFrost
local frameUnits = {}

local function powerOverwhelming(self)
	powerTime = GetTime()
	self.vb.powerCount = self.vb.powerCount + 1
	warnPowerOverwhelming:Show(self.vb.powerCount)
	timerPowerOverwhelmingCD:Start(30.3, self.vb.powerCount + 1)
	self:Schedule(30.3, powerOverwhelming, self)
end

local function floodSoon(self)
	self.vb.floodCount = self.vb.floodCount + 1
	warnMercilessFlood:Show(self.vb.floodCount)
end

local function finishFrame()
	if frameTime and frameFrost and (not bestCount or frameCount >= bestCount) then
		bestCount, bestTime = frameCount, frameTime
	end
end

local function countUnit(uId, frost)
	local now = GetTime()
	if now ~= frameTime then
		finishFrame()
		frameTime, frameCount, frameFrost = now, 0, false
		table.wipe(frameUnits)
	end
	if not frameUnits[uId] then
		frameUnits[uId] = true
		frameCount = frameCount + 1
	end
	if frost then
		frameFrost = true
	end
end

local function summonTears(self)
	tearsTime = GetTime()
	self.vb.tearsCount = self.vb.tearsCount + 1
	warnSummonTears:Show(self.vb.tearsCount)
	warnSummonTears:Play("killmob")
	timerSummonTearsCD:Start(40, self.vb.tearsCount + 1)
	self:Schedule(40, summonTears, self)
end

local function isRaidMember(uId)
	return uId:sub(1, 4) == "raid" and uId:sub(5, 7) ~= "pet"
end

local function openFloodWindow(self)
	bestCount, bestTime, frameTime = nil, nil, nil
	mod:RegisterShortTermEvents(true, "UNIT_HEALTH_UNFILTERED", "UNIT_COMBAT_UNFILTERED")
end

local closeFloodWindow

-- anchor: GetTime() the Flood hit
---@param self DBMMod
local function floodLanded(self, anchor)
	local now = GetTime()
	-- Power Overwhelming due during the Flood cast waited for it
	if powerTime and powerTime > anchor - 2.4 and powerTime < anchor + 0.42 then
		local nextPower = anchor + 0.42 - 0.4 + 30.3
		self:Unschedule(powerOverwhelming)
		self:Schedule(nextPower - now, powerOverwhelming, self)
		timerPowerOverwhelmingCD:Stop()
		timerPowerOverwhelmingCD:Start(nextPower - now, self.vb.powerCount + 1)
		DBM:Debug("Well of Sorrow: Power Overwhelming waited for the Flood", 2)
	end
	if tearsTime and tearsTime > anchor - 2.3 and tearsTime < anchor + 0.44 then
		local nextTears = anchor + 0.44 - 0.3 + 40
		self:Unschedule(summonTears)
		self:Schedule(nextTears - now, summonTears, self)
		timerSummonTearsCD:Stop()
		timerSummonTearsCD:Start(nextTears - now, self.vb.tearsCount + 1)
		DBM:Debug("Well of Sorrow: Summon Tears waited for the Flood", 2)
	end
	timerMercilessFloodCD:Start(("v%.1f-%.1f"):format(anchor + 23.0 - now, anchor + 31.7 - now), self.vb.floodCount + 1)
	self:Schedule(anchor + 21.0 - now, floodSoon, self)--earliest cast start
	self:Schedule(anchor + 22.5 - now, openFloodWindow, self)
	self:Schedule(anchor + 33.5 - now, closeFloodWindow, self, anchor + 27.3)
end

-- guess: GetTime() used when no frame stood out (middle of the window)
---@param self DBMMod
closeFloodWindow = function(self, guess)
	finishFrame()
	self:UnregisterShortTermEvents()
	frameTime = nil
	local anchor = guess
	if bestCount and bestCount >= 3 then
		anchor = bestTime
		DBM:Debug(("Well of Sorrow: Flood found %.1f s ago (%d raid members)"):format(GetTime() - anchor, bestCount), 2)
	else
		DBM:Debug("Well of Sorrow: Flood not found, assuming the middle of its window", 2)
	end
	floodLanded(self, anchor)
end

function mod:UNIT_HEALTH_UNFILTERED(uId)
	if isRaidMember(uId) then
		countUnit(uId)
	end
end

--Amount is secret; action and school aren't
function mod:UNIT_COMBAT_UNFILTERED(uId, action, _, _, school)
	if action == "WOUND" and school == 16 and isRaidMember(uId) then
		countUnit(uId, true)
	end
end


function mod:OnLimitedCombatStart(delay)
	self.vb.powerCount = 0
	self.vb.floodCount = 0
	self.vb.tearsCount = 0
	powerTime, tearsTime = nil, nil
	local pull = GetTime() - delay
	timerPowerOverwhelmingCD:Start(10.5 - delay, 1)
	self:Schedule(10.5 - delay, powerOverwhelming, self)
	timerMercilessFloodCD:Start("v23.8-27.2", 1)
	self:Schedule(21.8 - delay, floodSoon, self)
	self:Schedule(20.5 - delay, openFloodWindow, self)
	self:Schedule(28.5 - delay, closeFloodWindow, self, pull + 25.4)
	timerSummonTearsCD:Start(30 - delay, 1)
	self:Schedule(30 - delay, summonTears, self)
	timerBerserk:Start(240 - delay)
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end
