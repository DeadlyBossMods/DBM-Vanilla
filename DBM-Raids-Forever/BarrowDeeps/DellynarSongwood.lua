local mod	= DBM:NewMod("DellynarSongwood", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetEncounterID(3487)
mod:SetCreatureID(259911)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--3 pulls (wipes at 106 and 343 s, a kill at 217 s). Arcane Orb (3.5 s cast, the boss's only cast bar) comes in pairs 20.7-23.0 apart. Runic Tempest (instant) follows
--the first Orb of a pair 6.0-8.5 after its start. Inexorable Advance (instant) follows the second 6.1 after its start, or 12.2 when a Tempest comes
--first (6.1 after the Orb, 2 of 6 pairs). The next pair starts 31.3-33.9 after the Advance. Tempest and Advance are invisible to addons, but the
--four Arcane Images (skull-level like the boss, they only channel) end their Arcane Cascade channel with both: after a Tempest they start it again
--1.0 later, after an Advance 17.8-18.0 later, so a channel end with no new start within 1.4 s was an Advance. After 2 of 6 Advances the images
--started again 1.0 later and ended 4.9-5.0 after the Advance; after a Tempest that came first the next end (the Advance) was 6.1 later.
--The boss yells (text secret) 0.2 after every Advance and Orb start, never at a Tempest; other yells come with player deaths. So a yell 5 s or
--more after the second Orb is the Advance. The images' channel ends back that up; their nameplates often go away as they move to the boss for
--the Advance (3 of 5 had no channel end), and with neither the Advance is assumed 6.1 after the second Orb or after the Tempest seen in between.
--At 10% the boss casts Time Stop (instant: the images end their channel, he yells 0.45 later, the images go away), then Open Portal (5.0 s cast,
--3.7 after) and the encounter ends 8.5 after that: a cast start shortly after a channel end and yell with no Advance due isn't an Orb.
--Arcane Orb flies to the boss's target; every player it hits takes a charge (and Arcane Vulnerability), the remaining charges hit the raid.
--Runic Tempest: a 12 s rune on one player that damages everyone near them. Inexorable Advance: blasts near the boss and the images (at 0.3, 5.1,
--7.6, 10.0), each leaving an Overflowing Mana pool. Arcane Cascade: each image blasts the players near it every 2 s while it channels
--(hits 2.0 after a start): everyone dodges, the tank moves the boss away from the images.
--Arcane Vulnerability lasts 30.0 s and the Orbs of a pair are 20.7-23.0 apart, so soakers alternate: group 1 takes odd Orbs, group 2 even ones
--(the next Orb of the same group is 38.6 s or more later). Each group has its own option.
local warnArcaneOrbGroup1		= mod:Warning({type = "text", text = "SpecWarnOrbGroup1", color = 2, special = true, voiceVersion = 2, spellId = 1295752, icon = 1295752})
local warnArcaneOrbGroup2		= mod:Warning({type = "text", text = "SpecWarnOrbGroup2", color = 2, special = true, voiceVersion = 2, spellId = 1295752, icon = 1295752})
local warnInexorableAdvance		= mod:Warning({type = "moveto", spellId = 1296945, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1296945moveto"})
local warnArcaneCascade			= mod:Warning({type = "dodge", spellId = 1295636, color = 2, special = true, optionDefault = "-Tank", voiceVersion = 2, legacyOption = "SpecWarn1295636dodge"})
local warnArcaneCascadeTank		= mod:Warning({type = "move", spellId = 1295636, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn1295636move"})

local timerArcaneOrbCD				= mod:NewVarCountTimer("v20.7-23.0", 1295752, nil, nil, nil, 5)
local timerArcaneOrb				= mod:NewCastTimer(3.5, 1295752, nil, nil, nil, 5)
local timerRunicTempestCD			= mod:NewVarTimer("v6.0-8.5", 1296873, nil, nil, nil, 3)
local timerInexorableAdvanceCD		= mod:NewVarTimer("v6.1-12.2", 1296945, nil, nil, nil, 2)
local timerArcaneCascadeCD			= mod:NewNextTimer(17.9, 1295636, nil, nil, nil, 2)

mod:AddAuraSoundOption(1295651, true, 1296873, 1, 1, "runout", 2, 0)--Runic Tempest rune on you
mod:AddAuraSoundOption(1297904, true, 1296945, 1, 2, "watchfeet", 8, 0)--Overflowing Mana pool GTFO

mod.vb.orbCount = 0

local lastOrb -- GetTime() of the last Orb's start
local advanceDue -- the second Orb of a pair started and its Advance hasn't been seen
local channelEnd -- GetTime() the images' channel ended, until it's known whether that was a Tempest or an Advance
local restartedEnd -- GetTime() of a channel end the images started again after while the Advance was due: a Tempest, or the Advance itself
local lastChannelEnd -- GetTime() of the images' last channel end
local timeStop -- GetTime() of Time Stop
local advanceFallback

local function isSkull(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

---@param self DBMMod
local function advanceSeen(self, t)
	advanceDue, restartedEnd = false, nil
	self:Unschedule(advanceFallback)
	local since = GetTime() - t
	warnInexorableAdvance:Show(DBM_COMMON_L.BACK)
	warnInexorableAdvance:Play("movesoon")
	timerInexorableAdvanceCD:Stop()
	timerArcaneOrbCD:Stop()
	timerArcaneOrbCD:Start(("v%.1f-%.1f"):format(31.3 - since, 33.9 - since), self.vb.orbCount + 1)
	timerRunicTempestCD:Start(("v%.1f-%.1f"):format(38.6 - since, 41.3 - since))
	timerArcaneCascadeCD:Start(17.9 - since)
end

-- No image was seen ending its channel at the Advance: it's assumed at the expected time
---@param self DBMMod
advanceFallback = function(self, t)
	if advanceDue then
		advanceSeen(self, t)
	end
end

---@param self DBMMod
local function expectAdvance(self, t)
	self:Unschedule(advanceFallback)
	self:Schedule(t + 1.6 - GetTime(), advanceFallback, self, t)
end

---@param self DBMMod
local function channelEndCheck(self)
	if channelEnd then
		local t = channelEnd
		channelEnd = nil
		-- Only an Advance ends the channel for good; a Tempest whose restart wasn't seen is skipped
		if not advanceDue then return end
		-- An end 4.9-5.0 after the restarted one is the Advance's second blast: the restarted end was the Advance
		if restartedEnd and t - restartedEnd < 5.5 then
			t = restartedEnd
		end
		advanceSeen(self, t)
	end
end

function mod:OnLimitedCombatStart()
	self.vb.orbCount = 0
	lastOrb, advanceDue, channelEnd, restartedEnd, lastChannelEnd, timeStop = nil, false, nil, nil, nil, nil
	timerArcaneOrbCD:Start("v19.6-20.5", 1)
	timerRunicTempestCD:Start("v25.7-26.6")
	timerInexorableAdvanceCD:Start("v46.4-54.5")
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED",
		"UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED", "CHAT_MSG_MONSTER_YELL")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

-- Only the boss has cast bars: every start is an Orb. Every token showing the boss (nameplate, target, targettarget) gets it in the same frame.
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not isSkull(uId) or not self:AntiSpam(10, 1) then return end
	local now = GetTime()
	if timeStop and now - timeStop < 8 then
		DBM:Debug("Del'lynar: Open Portal, not an Orb", 2)
		return
	end
	local first = not lastOrb or now - lastOrb > 30
	lastOrb = now
	self.vb.orbCount = self.vb.orbCount + 1
	if self.vb.orbCount % 2 == 1 then
		warnArcaneOrbGroup1:Show(self.vb.orbCount)
		warnArcaneOrbGroup1:Play("shareone")
	else
		warnArcaneOrbGroup2:Show(self.vb.orbCount)
		warnArcaneOrbGroup2:Play("sharetwo")
	end
	timerArcaneOrb:Start()
	timerArcaneOrbCD:Stop()
	restartedEnd = nil
	if first then
		advanceDue = false
		timerArcaneOrbCD:Start(nil, self.vb.orbCount + 1)
		timerRunicTempestCD:Stop()
		timerRunicTempestCD:Start()
		timerInexorableAdvanceCD:Stop()
		timerInexorableAdvanceCD:Start("v26.8-34.0")
	else
		advanceDue = true
		timerInexorableAdvanceCD:Stop()
		timerInexorableAdvanceCD:Start()
		expectAdvance(self, now + 6.1)
	end
end

-- Only the images channel; all four start and end together
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if not isSkull(uId) then return end
	if not self:AntiSpam(2, 2) then return end
	local now = GetTime()
	if self:IsTank() then
		warnArcaneCascadeTank:Show()
		warnArcaneCascadeTank:Play("moveboss")
	else
		warnArcaneCascade:Show()
		warnArcaneCascade:Play("watchstep")
	end
	timerArcaneCascadeCD:Stop()
	if channelEnd and now - channelEnd < 1.4 then
		-- A Tempest ended the channel; one after the second Orb delays the Advance to 6.1 after it (or it was the Advance, see channelEndCheck)
		local t = channelEnd
		channelEnd = nil
		self:Unschedule(channelEndCheck)
		timerRunicTempestCD:Stop()
		if advanceDue then
			restartedEnd = t
			expectAdvance(self, t + 6.1)
			timerInexorableAdvanceCD:Stop()
			timerInexorableAdvanceCD:Start(6.1 - (now - t))
		end
	end
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP_UNFILTERED(uId)
	if not isSkull(uId) or not self:AntiSpam(2, 3) then return end
	channelEnd, lastChannelEnd = GetTime(), GetTime()
	self:Schedule(1.4, channelEndCheck, self)
end

function mod:CHAT_MSG_MONSTER_YELL()
	local now = GetTime()
	if advanceDue and lastOrb and now - lastOrb > 5 then
		channelEnd = nil
		self:Unschedule(channelEndCheck)
		advanceSeen(self, now - 0.2)
	elseif not advanceDue and lastChannelEnd and now - lastChannelEnd > 0.3 and now - lastChannelEnd < 0.7 then
		timeStop = now
		DBM:Debug("Del'lynar: Time Stop", 2)
		timerArcaneOrbCD:Stop()
		timerRunicTempestCD:Stop()
		timerInexorableAdvanceCD:Stop()
		timerArcaneCascadeCD:Stop()
	end
end
