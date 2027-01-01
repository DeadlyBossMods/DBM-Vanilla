local mod	= DBM:NewMod("TrackerStillwind", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3343)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Spell IDs are secret; her casts differ in length and in what she does with her target (2 pulls):
-- - Multi-Shot: 0.5 s cast, then a barrage in a cone toward a player's location, hitting every second from 2.2 s after the start.
--   She drops her target 0.4 s in; Serrated Barb (also 0.5 s) keeps or gains it. The first comes 7.2-11.0 s after the pull (with
--   her target, unlike a Barb then), the second 20.6-20.7 s later, the next pair 70.8-71.6 s after that (a 92.3 s cycle in the kill),
--   so all but the first get a pre-warning
-- - Howling Wind: 3.0 s cast, the only one still running 1.2 s in (Freezing Arrow 1.0 s); the winds appear at its end
local warnMultiShot				= mod:Warning({type = "prewarn", spellId = 1288961, color = 2, special = true, preWarnTime = 3, voiceVersion = 2, voice = "frontal", legacyOption = "SpecWarn1288961prewarn"})
local warnHowlingWind			= mod:Warning({type = "dodge", spellId = 1285990, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1285990dodge"})

local timerMultiShotCD			= mod:NewVarTimer("v20.6-20.7", 1288961, nil, nil, nil, 3)

mod:AddAuraSoundOption(1288908, true, 1288908, 1, 1, "debuffyou", 17, 0)--Pierce Armor on player
mod:AddAuraSoundOption(1288908, "Tank", 1288908, 1, 1, "tauntboss", 2, 0, nil, nil, "cotank", "cotank")--Pierce Armor on cotank

local castStart, castHadTarget, castLostTarget
local pullTime, lastMultiShot, multiShotSecond

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

---@param self DBMMod
local function multiShotPreWarn(self)
	warnMultiShot:Show()
	warnMultiShot:Play("frontal")
end

local multiShotFallback

---A Multi-Shot started at `started` (GetTime); schedules the next one
---@param self DBMMod
local function multiShot(self, started)
	if lastMultiShot then
		--Its place in the pair follows from the gap to the last one; a whole cycle in between (one missed) keeps the place
		local gap = (started - lastMultiShot) % 92.3
		if gap > 17 and gap < 24 then
			multiShotSecond = true
		elseif gap > 67 and gap < 75 then
			multiShotSecond = false
		end
	else
		multiShotSecond = started - pullTime > 20
	end
	lastMultiShot = started
	local low, high = 20.6, 20.7
	if multiShotSecond then
		low, high = 70.8, 71.6
	end
	local elapsed = GetTime() - started
	timerMultiShotCD:Start(("v%.1f-%.1f"):format(low - elapsed, high - elapsed))
	self:Unschedule(multiShotPreWarn)
	self:Unschedule(multiShotFallback)
	self:Schedule(low - 3 - elapsed, multiShotPreWarn, self)
	self:Schedule(high + 1.5 - elapsed, multiShotFallback, self, started + (low + high) / 2)
end

--Runs when the next Multi-Shot wasn't seen in time (no nameplate); the shared throttle keeps a late detection from counting twice
---@param self DBMMod
multiShotFallback = function(self, predicted)
	if self:AntiSpam(5, 1) then
		multiShot(self, predicted)
	end
end

---@param self DBMMod
local function checkHowlingWind(self, started)
	if castStart == started and self:AntiSpam(10, 2) then
		warnHowlingWind:Show()
		warnHowlingWind:Play("watchstep")
	end
end

function mod:OnLimitedCombatStart(delay)
	castStart, lastMultiShot, multiShotSecond = nil, nil, false
	pullTime = GetTime() - delay
	timerMultiShotCD:Start("v7.2-11.0")
	self:Schedule(12.5 - delay, multiShotFallback, self, pullTime + 9.1)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_SUCCEEDED_UNFILTERED", "UNIT_SPELLCAST_STOP_UNFILTERED",
		"UNIT_TARGET_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--The same cast arrives on every token showing her; a cast counts from its first START until her STOP. A start older than
--5 s is stale: the end of that cast was missed.
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if castStart and GetTime() - castStart < 5 or not isBoss(uId) then return end
	castStart = GetTime()
	castHadTarget = UnitExists(uId .. "target")
	castLostTarget = false
	self:Schedule(1.2, checkHowlingWind, self, castStart)
end

function mod:UNIT_TARGET_UNFILTERED(uId)
	if castStart and not UnitExists(uId .. "target") and isBoss(uId) then
		castLostTarget = true
	end
end

--SUCCEEDED comes before STOP
function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId)
	if not castStart or not isBoss(uId) then return end
	local castTime = GetTime() - castStart
	if castTime > 0.3 and castTime < 0.8 and (castLostTarget or not lastMultiShot and castHadTarget and castStart - pullTime < 14) and self:AntiSpam(5, 1) then
		multiShot(self, castStart)
	end
end

function mod:UNIT_SPELLCAST_STOP_UNFILTERED(uId)
	if castStart and isBoss(uId) then
		castStart = nil
	end
end
