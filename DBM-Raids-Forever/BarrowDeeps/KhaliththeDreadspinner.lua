local mod	= DBM:NewMod("KhaliththeDreadspinner", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetEncounterID(3489)
mod:SetCreatureID(259902, 271308)--Khalith, Broodweaver Arrax
mod:SetZone(3052)

mod:RegisterCombat("combat")

--Khalith does no damage himself (1 pull, a wipe). Fixate is a 1.0 s cast, then a 20 s channel on a player (his only channel; the channel's spell target
--is the player). If he reaches them he casts Coiled Gallows (4.0 s) on them, a web the raid kills to free them; an escaped Gallows is interrupted
--1.2-2.4 s in. After the channel, a Gallows or an escape he fixates again.
--Broodweaver Arrax (3 pulls): Dreadful Pierce (2.0 s cast, tank) 8.9-10.8 after the pull, then 13.3-17.0 apart. Ruinous Blight (instant, raid-wide
--poison, invisible to addons) lands 9.69 after the first Pierce starts, then 25.4-25.6 apart, unless Arrax is casting Pierce then: it waits for
--the cast to end and lands 0.42 later (26.7 and 27.9 gaps). It's timed from Arrax's Pierces; without a first Pierce, 18.6 after the pull (earliest seen).
--Both are skull-level elites with nothing public to tell them apart, and the nameplate holding each one changes, so casters are told apart by
--unit token: the fixate channel marks Khalith's, a 2.0 s cast Arrax's, and with only the two of them any other skull nameplate is the other one.
--Tokens are forgotten when their nameplate, target or focus changes. A start on an unknown token is Fixate when the channel just ended (20 s, or
--after a Gallows), Pierce when Khalith is mid-channel and the last Pierce was 12 s or more ago (13.3-17.0 apart); otherwise it's ignored.
--Regular Warnings
local warnFixate					= mod:Warning({type = "target", spellId = 1308207, color = 2, noFilter = true, legacyOption = "announce1308207target"})
local warnCoiledGallows				= mod:Warning({type = "target", spellId = 1308194, color = 3, noFilter = true, legacyOption = "announce1308194target"})

--Special Warnings
local warnCoiledGallowsSpell			= mod:Warning({type = "spell", spellId = 1308194, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1308194spell"})
local warnCoiledGallowsSwitch	= mod:Warning({type = "switch", spellId = 1308194, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, legacyOption = "SpecWarn1308194switch"})
local warnDreadfulPierce		= mod:Warning({type = "defensive", spellId = 1292327, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, legacyOption = "SpecWarn1292327defensive"})
local warnRuinousBlight			= mod:Warning({type = "count", spellId = 1292328, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1292328count"})

local timerFixateCD					= mod:NewVarTimer("v21.0-21.9", 1308207, nil, nil, nil, 3)--channel start to the next one
local timerCoiledGallows			= mod:NewCastTimer(4, 1308194, nil, nil, nil, 3)
local timerDreadfulPierceCD			= mod:NewVarTimer("v13.3-17.0", 1292327, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRuinousBlightCD			= mod:NewCDCountTimer(25.5, 1292328, nil, nil, nil, 2, nil, DBM_COMMON_L.POISON_ICON)

mod:AddAuraSoundOption(1308207, nil, 1308207, 1, 1, "fixateyou", 19, 0)

mod.vb.blightCount = 0

local khalithState, stateStart -- "fixate" (1.0 s cast), "channel" (fixated), "gallows" or nil; GetTime() it began
local khalithFree -- GetTime() Khalith's channel or Gallows ended
local lastPierce
local lastOtherStart -- GetTime() of the last cast start not taken as Arrax's (Khalith's or unknown)
local casterOf = {} -- unit token -> "khalith" or "arrax"
local castStartOf = {} -- unit token -> GetTime() of its cast start
local lastStartOf = {} -- caster -> GetTime() of its last cast start; the same cast arrives on every token showing the caster in one frame
local frameTime, frameCaster

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

local blightTime, blightWarned -- GetTime() the next Ruinous Blight lands; whether its warning (1 s before) was shown
local pierceSeen, pullTime -- whether a Pierce was seen this pull; GetTime() of the pull

local blightWarn, blightDone

---@param self DBMMod
local function planBlight(self, t)
	blightTime, blightWarned = t, false
	self:Unschedule(blightWarn)
	self:Unschedule(blightDone)
	local now = GetTime()
	timerRuinousBlightCD:Stop()
	timerRuinousBlightCD:Start(t - now, self.vb.blightCount + 1)
	self:Schedule(math.max(0, t - 1 - now), blightWarn, self)
	self:Schedule(math.max(0, t + 0.3 - now), blightDone, self)
end

---@param self DBMMod
blightWarn = function(self)
	blightWarned = true
	self.vb.blightCount = self.vb.blightCount + 1
	warnRuinousBlight:Show(self.vb.blightCount)
	warnRuinousBlight:Play("aesoon")
end

-- Past the point where a Pierce could still delay it
---@param self DBMMod
blightDone = function(self)
	planBlight(self, blightTime + 25.47)
end

---@param self DBMMod
-- start: GetTime() the Pierce started (it can be recognized only when it succeeds)
local function pierceStarted(self, start)
	local first = not pierceSeen
	pierceSeen = true
	-- Only the pull's first Pierce (8.9-10.9 in) times the first Blight; a later one means the first was missed
	if first and start - pullTime < 13 and not blightWarned then
		planBlight(self, start + 9.69)
	elseif blightTime and start > blightTime - 2 and start < blightTime + 0.3 then
		-- Blight waits for this Pierce to end
		local t = start + 2.42
		if blightWarned then
			local now = GetTime()
			blightTime = t
			self:Unschedule(blightDone)
			self:Schedule(t + 0.3 - now, blightDone, self)
			timerRuinousBlightCD:Stop()
			timerRuinousBlightCD:Start(t - now, self.vb.blightCount)
		else
			planBlight(self, t)
		end
	end
end

local function isTrusted(uId)
	return uId:sub(1, 9) == "nameplate" or uId == "target" or uId == "focus"
end

-- Another skull nameplate known as the given caster
local function otherNameplateIs(uId, caster)
	for token, who in pairs(casterOf) do
		if who == caster and token ~= uId and token:sub(1, 9) == "nameplate" then
			return true
		end
	end
end

local function learn(uId, caster)
	if isTrusted(uId) then
		casterOf[uId] = caster
	end
end

local function identify(uId, now)
	local caster = casterOf[uId]
	if caster then return caster end
	if uId:sub(1, 9) == "nameplate" then
		if otherNameplateIs(uId, "khalith") then
			casterOf[uId] = "arrax"
			return "arrax"
		elseif otherNameplateIs(uId, "arrax") then
			casterOf[uId] = "khalith"
			return "khalith"
		end
	end
	if frameTime and now - frameTime < 0.05 then
		return frameCaster
	end
	if khalithState == "channel" then
		local age = now - stateStart
		if age >= 19.8 and age <= 20.4 then
			return "khalith", "channel ended"
		elseif age < 19.8 and (not lastPierce or now - lastPierce >= 12) then
			return "arrax", "Pierce due"
		end
	elseif not khalithState and khalithFree and now - khalithFree < 1.2 then
		return "khalith", "Gallows ended"
	end
end

function mod:OnLimitedCombatStart(delay)
	self.vb.blightCount = 0
	khalithState, stateStart, khalithFree, lastPierce, lastOtherStart, frameTime, frameCaster = nil, nil, nil, nil, nil, nil, nil
	table.wipe(casterOf)
	table.wipe(castStartOf)
	table.wipe(lastStartOf)
	timerDreadfulPierceCD:Start("v8.9-10.8")
	pierceSeen, pullTime = false, GetTime() - delay
	planBlight(self, pullTime + 18.6)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
		"UNIT_SPELLCAST_INTERRUPTED_UNFILTERED", "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED", "UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED",
		"NAME_PLATE_UNIT_REMOVED", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
	khalithState, stateStart = nil, nil
	table.wipe(casterOf)
	table.wipe(castStartOf)
end

function mod:NAME_PLATE_UNIT_REMOVED(uId)
	casterOf[uId] = nil
	castStartOf[uId] = nil
end

function mod:PLAYER_TARGET_CHANGED()
	casterOf.target = nil
end

function mod:PLAYER_FOCUS_CHANGED()
	casterOf.focus = nil
end

function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not isBoss(uId) then return end
	local now = GetTime()
	castStartOf[uId] = now
	local caster, reason = identify(uId, now)
	if caster ~= "arrax" then
		lastOtherStart = now
	end
	if not caster then
		DBM:Debug("Khalith: cast start on " .. uId .. " from an unknown caster, ignored", 2)
		return
	end
	frameTime, frameCaster = now, caster
	if lastStartOf[caster] and now - lastStartOf[caster] < 0.1 then return end
	lastStartOf[caster] = now
	-- A cast sometimes restarts with new cast bars and no STOP (Pierce 1.3 s in); a start while the caster's cast runs is ignored
	if caster == "arrax" and lastPierce and now - lastPierce < 2.1
		or caster == "khalith" and (khalithState == "fixate" and now - stateStart < 1.1 or khalithState == "gallows" and now - stateStart < 4.1) then
		DBM:Debug("Khalith: " .. caster .. "'s cast restarted, ignored", 2)
		return
	end
	if reason then
		DBM:Debug("Khalith: cast start on " .. uId .. " taken as " .. caster .. "'s (" .. reason .. ")", 2)
	end
	-- A channel can end without a CHANNEL_STOP; it lasts 20 s
	if khalithState == "channel" and now - stateStart > 19.8 then
		khalithState, khalithFree = nil, stateStart + 20
	end
	if caster == "arrax" then
		lastPierce = now
		pierceStarted(self, now)
		warnDreadfulPierce:Show()
		warnDreadfulPierce:Play("defensive")
		timerDreadfulPierceCD:Start()
	elseif khalithState == "channel" then
		khalithState, stateStart = "gallows", now
		timerFixateCD:Stop()
		warnCoiledGallows:SecretShowByUnit(uId)
		warnCoiledGallowsSpell:Show()
		warnCoiledGallowsSpell:Play("targetchange")
		timerCoiledGallows:Start()
	else
		khalithState, stateStart = "fixate", now
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId)
	if not isBoss(uId) or not castStartOf[uId] then return end
	local castTime = GetTime() - castStartOf[uId]
	castStartOf[uId] = nil
	if castTime > 1.8 and castTime < 2.3 then
		learn(uId, "arrax")
		-- Only Pierce lasts 2.0 s: one from a token not identified at its start still times the Blights
		local start = GetTime() - castTime
		if not lastPierce or start - lastPierce > 2.1 then
			lastPierce = start
			pierceStarted(self, start)
			timerDreadfulPierceCD:Start(("v%.1f-%.1f"):format(13.3 - castTime, 17 - castTime))
			DBM:Debug("Khalith: Dreadful Pierce recognized when it succeeded", 2)
		end
	elseif castTime > 3.7 and castTime < 4.4 then
		learn(uId, "khalith")
		if khalithState == "gallows" then
			khalithState, khalithFree = nil, GetTime()
			warnCoiledGallowsSwitch:Show()
			warnCoiledGallowsSwitch:Play("killmob")
		end
	end
end

--Escaped Gallows; Pierce has never been seen interrupted
function mod:UNIT_SPELLCAST_INTERRUPTED_UNFILTERED(uId)
	if isBoss(uId) and khalithState == "gallows" and GetTime() - stateStart > 0.5 then
		khalithState, khalithFree = nil, GetTime()
		timerCoiledGallows:Stop()
	end
end

--Khalith's only channel: Fixate. Its spell target is the fixated player (secret, only displayed).
--The channel sometimes restarts mid-way (12 s in) with no new cast; a new Fixate always follows a cast start that isn't Arrax's.
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if not isBoss(uId) then return end
	learn(uId, "khalith")
	if khalithState == "channel" and GetTime() - stateStart < 19.5 and not (lastOtherStart and lastOtherStart > stateStart) then
		if GetTime() - stateStart >= 0.5 then
			DBM:Debug("Khalith: fixate channel restarted without a new cast, ignored", 2)
		end
		return
	end
	khalithState, stateStart = "channel", GetTime()
	warnFixate:SecretShowByUnit(uId)
	timerFixateCD:Start()
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED(uId)
	if isBoss(uId) and khalithState == "channel" then
		khalithState, khalithFree = nil, GetTime()
	end
end
