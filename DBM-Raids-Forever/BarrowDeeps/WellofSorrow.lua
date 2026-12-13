local mod	= DBM:NewMod("WellofSorrow", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetCreatureID(259866)
mod:SetEncounterID(3483)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--No combat log, boss unit or timeline events on Forever: everything runs from ENCOUNTER_START (timings from 3 pulls)
--Hydraulic Press (1293599, tank hit) isn't timed: 15.2-23.3 apart, so it drifts without the casts
--Violent Swell (1293604) only starts after 4-7 deaths, not on a clock
--Power Overwhelming: 3 random players get a stacking DoT (1293537) at cast end; a dying Corrupted Tear seems to clear it from one player
local warnPowerOverwhelming		= mod:NewCountAnnounce(1311134, 3)
local specWarnMercilessFlood	= mod:NewSpecialWarningCount(1293569, nil, nil, nil, 2, 2, nil, nil, "aesoon")
local specWarnSummonTears		= mod:NewSpecialWarningSwitchCount(1293400, "-Healer", nil, nil, 1, 2, nil, nil, "killmob")

local timerPowerOverwhelmingCD	= mod:NewCDCountTimer(30.3, 1311134)
local timerMercilessFloodCD		= mod:NewCDCountTimer(24.3, 1293569, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerSummonTearsCD		= mod:NewCDCountTimer(40, 1293400, nil, nil, nil, 1)
local timerBerserk				= mod:NewBerserkTimer(240)

mod:AddAuraSoundOption(1293537, nil, 1311134, 1, 1, "debuffyou", 17, 0)--Power Overwhelming debuff on you

--Earliest cast start per Flood across pulls (first one 22.6-25.2, later ones within ~1.5)
local floodTimes = {22.6, 46.9, 76.1, 105.2, 131.3}

mod.vb.powerCount = 0
mod.vb.floodCount = 0
mod.vb.tearsCount = 0

local function powerOverwhelming(self)
	self.vb.powerCount = self.vb.powerCount + 1
	warnPowerOverwhelming:Show(self.vb.powerCount)
	timerPowerOverwhelmingCD:Start(30.3, self.vb.powerCount + 1)
	self:Schedule(30.3, powerOverwhelming, self)
end

local function mercilessFlood(self)
	local count = self.vb.floodCount + 1
	self.vb.floodCount = count
	specWarnMercilessFlood:Show(count)
	specWarnMercilessFlood:Play("aesoon")
	local nextTime = floodTimes[count + 1]
	if nextTime then
		timerMercilessFloodCD:Start(nextTime - floodTimes[count], count + 1)
		self:Schedule(nextTime - floodTimes[count], mercilessFlood, self)
	end
end

local function summonTears(self)
	self.vb.tearsCount = self.vb.tearsCount + 1
	specWarnSummonTears:Show(self.vb.tearsCount)
	specWarnSummonTears:Play("killmob")
	timerSummonTearsCD:Start(40, self.vb.tearsCount + 1)
	self:Schedule(40, summonTears, self)
end

function mod:OnLimitedCombatStart(delay)
	self.vb.powerCount = 0
	self.vb.floodCount = 0
	self.vb.tearsCount = 0
	timerPowerOverwhelmingCD:Start(10.5 - delay, 1)
	self:Schedule(10.5 - delay, powerOverwhelming, self)
	timerMercilessFloodCD:Start(floodTimes[1] - delay, 1)
	self:Schedule(floodTimes[1] - delay, mercilessFlood, self)
	timerSummonTearsCD:Start(30 - delay, 1)
	self:Schedule(30 - delay, summonTears, self)
	timerBerserk:Start(240 - delay)
end
