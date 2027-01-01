local mod	= DBM:NewMod("RestorationofAlaro", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3342)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Heal Ala'ro (friendly bear, skull level; 30% at the pull) while the raid holds off adds and two Huntresses (2 wipes).
--Elder Minderel is the boss; he joins once Ala'ro is fully healed (first cast at 359 s in the 470 s pull). Until then his
--Debilitate on Ala'ro is an instant cast plus a weak DoT (no channel reaches addons). What hurts Ala'ro is the Druids of the Talon: their Debilitate (1.5 s casts, in pairs on a
--29.9 s cycle from 35.7-36.0) did 44% of his maximum health. They're level 62 adds that addons rarely see, so that
--timer runs on time. Druids of the Claw (bears) spawn on a ~60.7 s cycle from ~63.4 (62.8/64.0 in the last 2 pulls, every
--spawn within +-4 s of that cycle). They can't be detected: level 62 elite with rage like the Druids of the Talon, and a
--new nameplate also appears when an add comes into view, so their timer runs on time, on a fixed cycle that doesn't drift.
--Lunar Rage: each Huntress casts it once, at 50% of her own health (48.1-49.9% at all 5 casts, 4 pulls; boss health is
--secret, so no timer or soon warning). A 5 s cast, then a 15 s channel whose
--hits are dodgeable; undodged it does 43-63% of max health and then 22-53% every second. Their other cast, Lucent Beam
--(1 s), has a cast target; Lunar Rage doesn't. In the last phase Elder Minderel casts without a cast target too (Cyclone,
--Prismatic Affliction), but he uses rage and the Huntresses mana (all 3 pulls). Spell IDs are secret.
--Minderel's Cyclone (2 s, every 22.2-25.5, 2 pulls; a Prismatic Affliction in between delays it): he has no target at its
--start or drops it 0.4 s in; during Prismatic Affliction (2 s) he keeps it (11 of 12 Cyclones, both Prismatic Afflictions).
--Timing can't tell them apart: one Prismatic Affliction came 23.1 s after a Cyclone. His other casts are instant.
--Cyclone's effect isn't in the combat log.
local warnLunarRage				= mod:Warning({type = "dodge", spellId = 1306794, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1306794dodge"})
local warnCyclone				= mod:Warning({type = "dodge", spellId = 1289916, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1289916dodge"})

local timerLunarRageCast		= mod:NewCastTimer(5, 1306794, nil, nil, nil, 3)
local timerLunarRage			= mod:NewBuffActiveTimer(15, 1306794, nil, nil, nil, 3)
local timerDebilitateCD			= mod:NewNextCountTimer(29.9, 1307882, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
local timerBearsCD				= mod:NewAddsTimer(60.7, 1289546, nil, nil, nil, 1)
local timerCycloneCD			= mod:NewVarTimer("v22.2-25.5", 1289916, nil, nil, nil, 3)

--TODO add https://www.wowhead.com/forever/spell=1288558/enfeeble aura sound if cast itself can't be disambiguated
mod:AddAuraSoundOption(1288561, true, 1288561, 1, 1, "debuffyou", 17, 0)--Faerie Fire (Tank debuff)
mod:AddAuraSoundOption(1331079, false, 1331079, 1, 1, "dotyou", 19, 0)--Moonfire (hard hitting dot)

mod.vb.debilitateCount = 0
mod.vb.bearCount = 0

local castStart
local minderelCast, minderelHadTarget, minderelLostTarget

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

local function isHuntress(uId)
	return isBoss(uId) and UnitPowerType(uId) == Enum.PowerType.Mana
end

local function isMinderel(uId)
	return isBoss(uId) and UnitPowerType(uId) == Enum.PowerType.Rage
end

---Half a second into a cast of Minderel's without a cast target: Cyclone unless he kept his target (Prismatic Affliction)
---@param self DBMMod
local function checkMinderelCast(self, started)
	if minderelCast ~= started or (minderelHadTarget and not minderelLostTarget) or not self:AntiSpam(15, 3) then return end
	warnCyclone:Show()
	warnCyclone:Play("watchstep")
	local elapsed = GetTime() - started
	timerCycloneCD:Start(("v%.1f-%.1f"):format(22.2 - elapsed, 25.5 - elapsed))
end

---@param self DBMMod
local function debilitate(self)
	self.vb.debilitateCount = self.vb.debilitateCount + 1
	timerDebilitateCD:Start(nil, self.vb.debilitateCount + 1)
	self:Schedule(29.9, debilitate, self)
end

--Every 60.7 s from 63.4 (nominal): each bar shows the spawn window around the next nominal time, wider for later bears
--(the two longest pulls averaged 60.4 and 61.1 s: bear n came within 2 + 0.35 * (n - 1) s of the cycle). 7 bears in each
--of them (470 and 479 s); bars for up to 8.
local MAX_BEARS = 8

---@param self DBMMod
local function bears(self)
	self.vb.bearCount = self.vb.bearCount + 1
	if self.vb.bearCount >= MAX_BEARS then return end
	local window = 2 + 0.35 * self.vb.bearCount--for bear bearCount + 1
	timerBearsCD:Start(("v%.1f-%.1f"):format(60.7 - window, 60.7 + window))
	self:Schedule(60.7, bears, self)
end

---@param self DBMMod
local function lunarRage(self)
	warnLunarRage:Show()
	warnLunarRage:Play("watchstep")
end

function mod:OnLimitedCombatStart(delay)
	self.vb.debilitateCount = 0
	self.vb.bearCount = 0
	castStart, minderelCast = nil, nil
	timerDebilitateCD:Start(35.8 - delay, 1)
	self:Schedule(35.8 - delay, debilitate, self)
	timerBearsCD:Start("v62.8-66.1")
	self:Schedule(63.4 - delay, bears, self)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_STOP_UNFILTERED",
		"UNIT_SPELLCAST_CHANNEL_START_UNFILTERED", "UNIT_TARGET_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--The same cast arrives on every token showing her; a cast counts from its first START until her STOP
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if isMinderel(uId) then
		if minderelCast and GetTime() - minderelCast < 3 or UnitSpellTargetName(uId) ~= nil then return end
		minderelCast = GetTime()
		minderelHadTarget, minderelLostTarget = UnitExists(uId .. "target"), false
		self:Schedule(0.5, checkMinderelCast, self, minderelCast)
		return
	end
	if castStart and GetTime() - castStart < 6 or not isBoss(uId) then return end
	castStart = GetTime()
	--a Huntress' cast without a cast target: Lunar Rage (the name is secret, whether there is one isn't)
	if UnitSpellTargetName(uId) == nil and isHuntress(uId) and self:AntiSpam(20, 1) then
		lunarRage(self)
		timerLunarRageCast:Start()
	end
end

function mod:UNIT_SPELLCAST_STOP_UNFILTERED(uId)
	if isMinderel(uId) then
		minderelCast = nil
	elseif castStart and isBoss(uId) then
		castStart = nil
	end
end

function mod:UNIT_TARGET_UNFILTERED(uId)
	if minderelCast and minderelHadTarget and isMinderel(uId) and not UnitExists(uId .. "target") then
		minderelLostTarget = true
	end
end

--The channel that follows the cast; it can restart once. Warns here too if nobody saw the cast start.
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if not isHuntress(uId) or not self:AntiSpam(20, 2) then return end
	if self:AntiSpam(20, 1) then
		lunarRage(self)
	end
	timerLunarRageCast:Stop()
	timerLunarRage:Start()
end
