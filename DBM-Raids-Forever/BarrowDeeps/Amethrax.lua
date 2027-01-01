local mod	= DBM:NewMod("Amethrax", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetEncounterID(3484)
mod:SetCreatureID(259907)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--Fixed 60.7 s cycle (1 pull): Geode Pulse (1.9 s cast, raid DoT) twice 12.1 apart, Amethyst Attunement (3.0 s), Crystal Breaker (1.0 s, tank frontal)
--three times 9.7 apart (the third is sometimes skipped), Amethyst Expulsion (3.0 s). Unstable Amethyst hits players 3.9-4.5 after each 3 s cast ends.
--Spell IDs and cast times are secret, so each cast start is named by its place in the cycle, counted from the end of the last 3 s cast, and checked
--by its length when it succeeds. The boss yells 0.2 after each 3 s cast ends (also when a player dies, so only a yell at the expected time counts);
--that, and failing it a timed fallback, keeps the cycle going while no unit shows the boss.
--Regular Warnings
local warnGeodePulse				= mod:Warning({type = "count", spellId = 1305867, color = 1, legacyOption = "announce1305867count"})
local warnAttunement				= mod:Warning({type = "cast", spellId = 1304518, color = 2, legacyOption = "announce1304518cast"})
local warnExpulsion					= mod:Warning({type = "cast", spellId = 1305127, color = 2, legacyOption = "announce1305127cast"})

--Special Warnings
local warnCrystalBreaker		= mod:Warning({type = "defensive", spellId = 1322304, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, legacyOption = "SpecWarn1322304defensive"})
local warnUnstableAmethyst		= mod:Warning({type = "dodge", spellId = 1306262, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1306262dodge"})

local timerGeodePulseCD				= mod:NewCDCountTimer(12.1, 1305867, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerAttunementCD				= mod:NewCDCountTimer(27.3, 1304518, nil, nil, nil, 3)
local timerCrystalBreakerCD			= mod:NewCDCountTimer(9.7, 1322304, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerExpulsionCD				= mod:NewCDCountTimer(27.3, 1305127, nil, nil, nil, 3)
local timerUnstableAmethyst			= mod:NewNextTimer(3.9, 1306262, nil, nil, nil, 3)

mod:AddAuraSoundOption(1303673, "Tank", 1322304, 1, 1, "tauntboss", 12, 0, nil, nil, "cotank")--Jagged Wounds (debuff from Crystal Breaker)
mod:AddAuraSoundOption(1306262, true, 1306262, 1, 2, "watchfeet", 8, 0)--Unstable Amethyst

mod.vb.pulseCount = 0
mod.vb.attunementCount = 0
mod.vb.breakerCount = 0
mod.vb.expulsionCount = 0

-- After the pull or Expulsion the boss casts Pulses, then Attunement; after Attunement, Breakers, then Expulsion.
-- A cast starting this long after the last anchor is the 3 s cast (last Pulse/Breaker 26.1-26.2, Attunement/Expulsion 27.3-27.4).
local lateCastThreshold = 26.8
local anchorKind, anchorTime -- "pull", "attunement" or "expulsion"; GetTime() of the pull or the 3 s cast's end
local castStart, castKind, lastShortKind
local pulseInHalf, breakerInHalf = 0, 0

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

local anchorFallback

-- The end of a 3 s cast (or the pull) starts the next half cycle. late: seconds since it really happened
---@param self DBMMod
local function anchor(self, kind, late)
	anchorKind, anchorTime = kind, GetTime() - late
	pulseInHalf, breakerInHalf = 0, 0
	self:Unschedule(anchorFallback)
	if kind ~= "pull" then
		warnUnstableAmethyst:Show()
		warnUnstableAmethyst:Play("watchstep")
		timerUnstableAmethyst:Start(3.9 - late)
	end
	if kind == "attunement" then
		timerCrystalBreakerCD:Start(6.7 - late, self.vb.breakerCount + 1)
		timerExpulsionCD:Start(27.3 - late, self.vb.expulsionCount + 1)
		self:Schedule(30.4 + 1.5 - late, anchorFallback, self, "expulsion", 1.5)
	elseif kind == "expulsion" then
		timerGeodePulseCD:Start(6.7 - late, self.vb.pulseCount + 1)
		timerAttunementCD:Start(27.3 - late, self.vb.attunementCount + 1)
		self:Schedule(30.4 + 1.5 - late, anchorFallback, self, "attunement", 1.5)
	else
		self:Schedule(33.2 + 1.5 - late, anchorFallback, self, "attunement", 1.5)
	end
end

-- Neither the cast nor the yell was seen in time
---@param self DBMMod
anchorFallback = function(self, kind, late)
	DBM:Debug("Amethrax: " .. kind .. " not seen, continuing on time", 2)
	anchor(self, kind, late)
end

-- Expected end of the next 3 s cast, for accepting a yell
local function expectedAnchorTime()
	if not anchorTime then return end
	return anchorTime + (anchorKind == "pull" and 33.2 or 30.4)
end

function mod:OnLimitedCombatStart(delay)
	self.vb.pulseCount = 0
	self.vb.attunementCount = 0
	self.vb.breakerCount = 0
	self.vb.expulsionCount = 0
	castStart, castKind, lastShortKind = nil, nil, nil
	anchor(self, "pull", delay)
	timerGeodePulseCD:Start(5.9 - delay, 1)
	timerAttunementCD:Start(30.2 - delay, 1)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
		"UNIT_SPELLCAST_STOP_UNFILTERED", "CHAT_MSG_MONSTER_YELL")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
	anchorKind, anchorTime, castStart, castKind = nil, nil, nil, nil
end

--The same cast arrives on every token showing the boss (nameplate, target, focus, targettarget) in the same frame,
--and sometimes restarts mid-cast with new cast bars and no STOP (Attunement 2.6 s in), so a start while a cast runs is ignored
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not isBoss(uId) or not anchorTime then return end
	if castStart and GetTime() - castStart < 3.5 then return end
	castStart = GetTime()
	local late = GetTime() - anchorTime >= lateCastThreshold
	if anchorKind == "attunement" then
		castKind = late and "expulsion" or "breaker"
	else
		castKind = late and "attunement" or "pulse"
	end
	if castKind == "pulse" then
		self.vb.pulseCount = self.vb.pulseCount + 1
		pulseInHalf = pulseInHalf + 1
		warnGeodePulse:Show(self.vb.pulseCount)
		timerGeodePulseCD:Stop()
		if pulseInHalf == 1 then
			timerGeodePulseCD:Start(12.1, self.vb.pulseCount + 1)
		end
	elseif castKind == "attunement" then
		self.vb.attunementCount = self.vb.attunementCount + 1
		warnAttunement:Show()
		timerAttunementCD:Stop()
	elseif castKind == "breaker" then
		self.vb.breakerCount = self.vb.breakerCount + 1
		breakerInHalf = breakerInHalf + 1
		warnCrystalBreaker:Show()
		warnCrystalBreaker:Play("defensive")
		timerCrystalBreakerCD:Stop()
		if breakerInHalf < 3 then
			timerCrystalBreakerCD:Start(9.7, self.vb.breakerCount + 1)
		end
	else
		self.vb.expulsionCount = self.vb.expulsionCount + 1
		warnExpulsion:Show()
		timerExpulsionCD:Stop()
		timerCrystalBreakerCD:Stop()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId)
	if not isBoss(uId) or not castStart then return end
	local castTime = GetTime() - castStart
	local kind = castKind
	castStart, castKind = nil, nil
	-- Breaker 1.0, Pulse 1.9, Attunement and Expulsion 3.0
	local measured = castTime > 2.5 and "long" or castTime > 1.45 and "pulse" or "breaker"
	if measured == "long" then
		if kind ~= "attunement" and kind ~= "expulsion" then
			-- named wrong (missed casts): the 3 s cast after Pulses is Attunement, after Breakers Expulsion
			kind = lastShortKind == "breaker" and "expulsion" or "attunement"
		end
		anchor(self, kind, 0)
	else
		lastShortKind = measured
	end
	local expected = (kind == "attunement" or kind == "expulsion") and "long" or kind
	if measured ~= expected then
		DBM:Debug(("Amethrax: cast named %s at its start took %.2f s (%s)"):format(tostring(kind), castTime, measured), 2)
	end
end

--Cast ended without succeeding; SUCCEEDED (when it comes) arrives first
function mod:UNIT_SPELLCAST_STOP_UNFILTERED(uId)
	if isBoss(uId) and castStart and GetTime() - castStart > 0.2 then
		castStart, castKind = nil, nil
	end
end

--Text and sender are secret. A yell 0.2 after the expected end of a 3 s cast stands in for the cast when no unit showed it;
--death yells (0.2 after a player dies) are ignored unless they happen to land within 1.5 of that time.
function mod:CHAT_MSG_MONSTER_YELL()
	local expected = expectedAnchorTime()
	if not expected then return end
	local castEnd = GetTime() - 0.2
	if math.abs(castEnd - expected) > 1.5 then return end
	DBM:Debug("Amethrax: yell at the expected end of a 3 s cast, cast not seen", 2)
	local kind = anchorKind == "attunement" and "expulsion" or "attunement"
	if kind == "attunement" then
		self.vb.attunementCount = self.vb.attunementCount + 1
	else
		self.vb.expulsionCount = self.vb.expulsionCount + 1
	end
	anchor(self, kind, 0.2)
end
