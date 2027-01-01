local mod	= DBM:NewMod("PriestessoftheEclipse", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3341)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--2 pulls (one kill). Lunar phase, then at ~64% Astral Bulwark (2 s cast, effect unknown) and Lunar Cascade (1 s cast, then a
--channel; knockback stars at her location 5, 8 and 11 s after the start), umbral phase, then at ~30% Singularity (2 s cast;
--pulls everyone in from 3 s after the start for 8 s, the centre kills), lunar phase again. Health or time: unclear, and boss
--health is secret anyway, so phases follow the transition casts.
--Lunar/Umbral Fire: 1.5 s cast on the tank. Lunar/Umbral Mark: 1.5 s cast, 3 players, ticking. All four are magic and get
--dispelled (21 of 21 marks, 4 of 4 fires in the kill, 4.7-8 s after landing); a dispelled Fire explodes (Lunar/Umbral
--Expulsion) around its target: 20 players hit when cleansed in the group 2 s in, 1 when the tank had left. A lunar mark leaves
--Collapsing Star where it ends. So: the targets run out (aura sounds, they only play for them), magic dispellers then dispel.
--Starfall: 2.5 s cast, then 3.0 s after it ends stars land on random players' spots and hit everyone within 3 yd (spell data),
--so: spread. Stacked, one Starfall hit 14-15 players (a wipe); spread out, 0-5 (3 pulls).
--Spell IDs and cast times are secret; how a cast starts tells them apart:
-- - Fire: the only casts with a cast target (UnitSpellTargetName isn't nil; the name is secret, whether there is one isn't)
-- - Mark: no cast target, and she drops her target 0.1-0.4 s in
-- - Starfall: no cast target, and she has her target 0.5 s in (right after a Mark she gets it back 0.1 s in)
-- - Lunar Cascade, Singularity: no target at all for the first 0.5 s; the first is Cascade (also her only channel)
-- - Astral Bulwark looks like Starfall but came 6.1 s after one (Starfall 18.2-19.5 apart), so a match within 15 s of
--   the last Starfall is ignored
--Timers start to start (1 kill, plus a 44 s pull): Lunar Fire 31.6-32.4, Lunar Mark 21.8-24.2, Starfall 18.2-19.5,
--Umbral Fire and Umbral Mark 31.6 (one interval each). Lunar Venting (16 hits at 188.7) isn't visible and its trigger unknown.
local warnStarfall			= mod:Warning({type = "moveaway", spellId = 1286114, color = 2, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn1286114moveaway"})
local warnLunarFireDispel	= mod:Warning({type = "dispel", spellId = 1270650, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn1270650dispel"})
local warnUmbralFireDispel	= mod:Warning({type = "dispel", spellId = 1270651, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn1270651dispel"})
local warnLunarMarkDispel	= mod:Warning({type = "dispel", spellId = 1271351, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn1271351dispel"})
local warnUmbralMarkDispel	= mod:Warning({type = "dispel", spellId = 1271352, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, legacyOption = "SpecWarn1271352dispel"})
local warnLunarCascade		= mod:Warning({type = "run", spellId = 1288388, color = 4, special = true, voiceVersion = 2, legacyOption = "SpecWarn1288388run"})
local warnSingularity		= mod:Warning({type = "run", spellId = 1293989, color = 4, special = true, voiceVersion = 2, legacyOption = "SpecWarn1293989run"})

local timerStarfall				= mod:NewCastTimer(5.5, 1286114, nil, nil, nil, 2)--from the cast start until the stars land
local timerStarfallCD			= mod:NewVarTimer("v18.2-19.5", 1286114, nil, nil, nil, 2)
local timerLunarFireCD			= mod:NewVarTimer("v31.6-32.4", 1270650, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerLunarMarkCD			= mod:NewVarTimer("v21.8-24.2", 1271351, nil, nil, nil, 3)
local timerUmbralFireCD			= mod:NewCDTimer(31.6, 1270651, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerUmbralMarkCD			= mod:NewCDTimer(31.6, 1271352, nil, nil, nil, 3)
local timerLunarCascade			= mod:NewCastTimer(5, 1288388, nil, nil, nil, 2)--from the cast start until the first stars
local timerSingularity			= mod:NewCastTimer(3, 1293989, nil, nil, nil, 2)--from the cast start until the pull

--TODO: Add custom audio to one or both marks if instruction is to "find other pooltype" and stack them
mod:AddAuraSoundOption(1271351, true, 1271351, 1, 1, "runout", 2, 0)--Lunar Mark (star): run out before the dispel
mod:AddAuraSoundOption(1271414, true, 1271351, 1, 2, "watchfeet", 8, 0)--Collapsing Star GTFO (left by lunar mark)
mod:AddAuraSoundOption(1271352, true, 1271352, 1, 1, "runout", 2, 0)--Umbral Mark (void pool): run out before the dispel
mod:AddAuraSoundOption(1270650, true, 1270650, 1, 1, "runout", 2, 0)--Lunar Fire on Player
mod:AddAuraSoundOption(1270650, "Tank", 1270650, 1, 1, "tauntboss", 2, 0, nil, nil, "cotank", "cotank")--Lunar Fire on CoTank
mod:AddAuraSoundOption(1270651, true, 1270651, 1, 1, "runout", 2, 0)--Umbral Fire on Player
mod:AddAuraSoundOption(1270651, "Tank", 1270651, 1, 1, "tauntboss", 2, 0, nil, nil, "cotank", "cotank")--Umbral Fire on CoTank

local castStart, castHasTarget, castBossTarget, castLostTarget, castKind, castTargetName
local lastStarfall, umbral, cascadeSeen, singularitySeen

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

--A variance timer started late: the range of the next cast's start, measured from this cast's start
local function startVar(timer, low, high, elapsed)
	timer:Start(("v%.1f-%.1f"):format(low - elapsed, high - elapsed))
end

--How long the targets get to run out before the dispel warning, from the end of the cast. Our dispels (2 pulls) came after
--Fire: median 3.6 s, p90 7.9 (the tank was out after 2.1 s); Mark: median 5.6 s, p10 3.9, p90 9.1. Dispellers need time too.
local DISPEL_DELAY = 1

---@param self DBMMod
local function lunarCascade(self, elapsed)
	cascadeSeen, umbral = true, true
	warnLunarCascade:Show()
	warnLunarCascade:Play("runaway")
	timerLunarCascade:Start(5 - elapsed)
	timerStarfallCD:Stop()
	timerLunarFireCD:Stop()
	timerLunarMarkCD:Stop()
	timerUmbralMarkCD:Start(17 - elapsed)
	timerUmbralFireCD:Start(26.7 - elapsed)
end

---@param self DBMMod
local function singularity(self, elapsed)
	singularitySeen, umbral, lastStarfall = true, false, nil
	warnSingularity:Show()
	warnSingularity:Play("pullin")
	timerSingularity:Start(3 - elapsed)
	timerUmbralMarkCD:Stop()
	timerUmbralFireCD:Stop()
	timerLunarFireCD:Start(10.9 - elapsed)
	timerLunarMarkCD:Start(14.6 - elapsed)
	timerStarfallCD:Start(20.6 - elapsed)
end

---Half a second into a cast without a cast target: Starfall, or a transition cast
---@param self DBMMod
local function checkCast(self, started)
	if castStart ~= started or castHasTarget or castKind then return end
	local elapsed = GetTime() - started
	if not castBossTarget then
		if not cascadeSeen then
			castKind = "cascade"
			lunarCascade(self, elapsed)
		elseif not singularitySeen then
			castKind = "singularity"
			singularity(self, elapsed)
		end
	elseif not castLostTarget and not umbral and (not lastStarfall or GetTime() - lastStarfall > 15) then
		castKind = "starfall"
		lastStarfall = GetTime()
		warnStarfall:Show()
		warnStarfall:Play("scatter")
		timerStarfall:Start(5.5 - elapsed)
		startVar(timerStarfallCD, 18.2, 19.5, elapsed)
	end
end

function mod:OnLimitedCombatStart(delay)
	castStart, lastStarfall, umbral, cascadeSeen, singularitySeen = nil, nil, false, false, false
	timerLunarFireCD:Start("v8.3-8.7")
	timerLunarMarkCD:Start("v12.6-13.2")
	timerStarfallCD:Start(18 - delay)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_SUCCEEDED_UNFILTERED", "UNIT_SPELLCAST_STOP_UNFILTERED",
		"UNIT_SPELLCAST_CHANNEL_START_UNFILTERED", "UNIT_TARGET_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--The same cast arrives on every token showing her, and a running cast can get a second START; a cast counts from its
--first START until her STOP. A start older than 5 s is stale: the end of that cast was missed.
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if castStart and GetTime() - castStart < 5 or not isBoss(uId) then return end
	castStart = GetTime()
	castTargetName = UnitSpellTargetName(uId)--secret: only stored and shown
	castHasTarget = castTargetName ~= nil
	castBossTarget = UnitExists(uId .. "target")
	castLostTarget, castKind = false, nil
	if castHasTarget then--Lunar or Umbral Fire on the tank
		castKind = "fire"
		if umbral then
			timerUmbralFireCD:Start()
		else
			timerLunarFireCD:Start()
		end
	else
		self:Schedule(0.5, checkCast, self, castStart)
	end
end

--SUCCEEDED comes before STOP: a Fire or Mark has landed
function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId)
	if not castStart or not isBoss(uId) or not self:AntiSpam(3, 2) then return end
	if castKind == "fire" then
		local warning, name = umbral and warnUmbralFireDispel or warnLunarFireDispel, castTargetName
		--the secret name stays in this closure's upvalue, never in a table, and goes through the secret display path
		self:Schedule(DISPEL_DELAY, function()
			warning:SecretShowByGUID(false, name)
			warning:Play("helpdispel")
		end)
	elseif castKind == "mark" then
		local warning = umbral and warnUmbralMarkDispel or warnLunarMarkDispel
		self:Schedule(DISPEL_DELAY, function()
			warning:Show(DBM_COMMON_L.ALLIES)
			warning:Play("helpdispel")
		end)
	end
end

function mod:UNIT_SPELLCAST_STOP_UNFILTERED(uId)
	if castStart and isBoss(uId) then
		castStart = nil
	end
end

--Lunar Cascade turns into her only channel 1 s in; a fallback in case its start wasn't seen
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if not cascadeSeen and isBoss(uId) then
		lunarCascade(self, 1)
	end
end

function mod:UNIT_TARGET_UNFILTERED(uId)
	if not castStart or not isBoss(uId) then return end
	if UnitExists(uId .. "target") then
		castBossTarget = true
	elseif castBossTarget then
		castLostTarget = true
		if not castKind and not castHasTarget then--Lunar or Umbral Mark
			castKind = "mark"
			local elapsed = GetTime() - castStart
			if umbral then
				timerUmbralMarkCD:Start(31.6 - elapsed)
			else
				startVar(timerLunarMarkCD, 21.8, 24.2, elapsed)
			end
		end
	end
end
