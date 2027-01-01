local mod	= DBM:NewMod("OldGloomlurker", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(250070)
mod:SetEncounterID(3338)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Beseech the Mists (3 s cast) summons a Mist-Forgotten Horror (257495) that pulses Writhing Agony on the raid until it dies; a separate group handles it.
--Its cast start isn't a reliable trigger (a Horror's cast looks the same to addons), so it runs on time from the pull: 30.3, then 43.1-43.7 apart (3 pulls; 43.7 in all 8 of the kill).
--Gruesome Wail (raid damage) and Mournful Blow (tank) are instant and invisible to addons. Blow is regular (35.2, then 35.1-36.3 apart) and runs on time;
--Wail is 15.8-36.4 apart, only the first is timed.
local warnBeseechTheMists		= mod:Warning({type = "prewarn", spellId = 1315307, color = 1, special = true, preWarnTime = 3, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn1315307prewarn"})--at the cast start, the Horror spawns 3.0 s later

local timerBeseechTheMistsCD	= mod:NewCDCountTimer(43.7, 1315307, nil, nil, nil, 1)--ends when the Horror spawns, 3 s after the cast start
local timerMournfulBlowCD		= mod:NewCDCountTimer(35.2, 1306438, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerGruesomeWailCD		= mod:NewVarTimer("v15.8-19.4", 1271848, nil, "Healer", nil, 2, nil, DBM_COMMON_L.HEALER_ICON)

mod.vb.beseechCount = 0
mod.vb.blowCount = 0

--The next bar starts when the current one ends, at the Horror's spawn
---@param self DBMMod
local function beseechTheMistsTimer(self)
	timerBeseechTheMistsCD:Start(43.7, self.vb.beseechCount + 1)
end

---@param self DBMMod
local function beseechTheMists(self)
	self.vb.beseechCount = self.vb.beseechCount + 1
	warnBeseechTheMists:Show()
	warnBeseechTheMists:Play("mobsoon")
	self:Schedule(3, beseechTheMistsTimer, self)
	self:Schedule(43.7, beseechTheMists, self)
end

---@param self DBMMod
local function mournfulBlow(self)
	self.vb.blowCount = self.vb.blowCount + 1
	timerMournfulBlowCD:Start(35.2, self.vb.blowCount + 1)
	self:Schedule(35.2, mournfulBlow, self)
end

function mod:OnLimitedCombatStart(delay)
	self.vb.beseechCount = 0
	self.vb.blowCount = 0
	timerGruesomeWailCD:Start("v15.8-19.4")
	timerMournfulBlowCD:Start(35.2 - delay, 1)
	self:Schedule(35.2 - delay, mournfulBlow, self)
	timerBeseechTheMistsCD:Start(30.3 + 3 - delay, 1)
	self:Schedule(30.3 - delay, beseechTheMists, self)
end
