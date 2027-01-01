local mod	= DBM:NewMod("SonyaDarkhallow", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetEncounterID(3490)
mod:SetCreatureID(259912)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--4 pulls (wipes at 308, 195, 288 and 314 s). Her casts are on her nameplate; spell IDs and cast times are secret.
--Forceful Kick (0.5 s, knocks the victim back) and 0.5-1.2 later Shadow Strike (0.5 s, DoT and armor reduction): 15.7 after the pull, 15.7-15.8
--apart before the first Enveloping Shadows, 20.5-21.9 apart after it, first 40.2-41.1 after an Enveloping Shadows' start.
--Blink, then 0.5 later Fan of Knives (0.5 s, raid-wide bleed): 20.8-21.1 after the pull, 25.5-26.0 later, then 30.1-30.6 apart, first 45.6-46.5
--after an Enveloping Shadows' start. A short cast start 0.4-1.5 after a Kick is a Strike; otherwise it's the one of Kick and Fan whose expected
--time is nearer (a Kick can start 0.8 after a Fan).
--Enveloping Shadows (3.0 s) at 75% and 50%: she yells 0.21-0.25 after its start (the only cast with a yell), so the Fan announce waits 0.3 s.
--Deepening Shadows (the dark phase, on everyone) lands 3.6-3.7 after its start and lasts 22.0 (ends 25.6-25.7 after the start).
--Her visibility is reduced and she casts Shadow Barrage (3.0 s, knives toward a player's location that leave Shadow Pools) 7.2-7.3,
--13.3 and 19.3-19.4 after its start. Only a Barrage cast close enough to have a nameplate is warned (1 of 6 per pull).
--Regular Warnings
local warnFanofKnives				= mod:Warning({type = "spell", spellId = 1292396, color = 1, legacyOption = "announce1292396spell"})

--Special Warnings
local warnEnvelopingShadows		= mod:Warning({type = "spell", spellId = 1292989, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1292989spell"})
local warnShadowBarrage			= mod:Warning({type = "dodge", spellId = 1305053, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1305053dodge"})

local timerForcefulKickCD			= mod:NewVarTimer("v20.5-21.9", 1292753, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerFanofKnivesCD			= mod:NewVarTimer("v30.1-30.6", 1292396, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
local timerDeepeningShadows			= mod:NewBuffActiveTimer(22, 1293002, nil, nil, nil, 6)
local timerShadowBarrageCD			= mod:NewNextCountTimer(6.0, 1305053, nil, nil, nil, 3)

mod:AddAuraSoundOption(1305343, true, 1305053, 1, 2, "watchfeet", 8, 0)--Shadow Pool GTFO

mod.vb.barrageCount = 0

local lastKick -- GetTime() of the last Kick's start
local kickDue, fanDue -- GetTime() the next Kick and Fan are expected
local kickGap -- "v15.7-15.8" before the first Enveloping Shadows, then "v20.5-21.9"
local fanGap -- "v25.5-26.0" after the pull's first Fan, then "v30.1-30.6"
local castStart -- GetTime() of the last cast start, to pair Enveloping Shadows with its yell
local darkUntil -- GetTime() the Barrages of the current Enveloping Shadows are over

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

local function fanAnnounce()
	warnFanofKnives:Show()
end

---@param self DBMMod
local function nextBarrage(self)
	self.vb.barrageCount = self.vb.barrageCount + 1
	if self.vb.barrageCount < 3 then
		timerShadowBarrageCD:Start(6.05, self.vb.barrageCount + 1)
		self:Schedule(6.05, nextBarrage, self)
	end
end

---@param self DBMMod
local function envelopingShadows(self, start)
	castStart = nil
	self:Unschedule(fanAnnounce)
	warnEnvelopingShadows:Show()
	warnEnvelopingShadows:Play("phasechange")
	local now = GetTime()
	darkUntil = start + 25.65
	timerDeepeningShadows:Start(start + 25.65 - now)
	self.vb.barrageCount = 0
	self:Unschedule(nextBarrage)
	timerShadowBarrageCD:Start(start + 7.25 - now, 1)
	self:Schedule(start + 7.25 - now, nextBarrage, self)
	lastKick, kickGap, fanGap = nil, "v20.5-21.9", "v30.1-30.6"
	kickDue, fanDue = start + 40.65, start + 46.05
	timerForcefulKickCD:Stop()
	timerFanofKnivesCD:Stop()
	timerForcefulKickCD:Start(("v%.1f-%.1f"):format(start + 40.2 - now, start + 41.1 - now))
	timerFanofKnivesCD:Start(("v%.1f-%.1f"):format(start + 45.6 - now, start + 46.5 - now))
end

function mod:OnLimitedCombatStart(delay)
	local now = GetTime()
	self.vb.barrageCount = 0
	lastKick, castStart, darkUntil, kickGap, fanGap = nil, nil, nil, "v15.7-15.8", "v25.5-26.0"
	kickDue, fanDue = now - delay + 15.7, now - delay + 21.0
	timerForcefulKickCD:Start(15.7 - delay)
	timerFanofKnivesCD:Start("v20.8-21.1")
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_START_UNFILTERED", "CHAT_MSG_MONSTER_YELL")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

-- Every token showing her gets the cast in the same frame
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not isBoss(uId) or not self:AntiSpam(0.3, 1) then return end
	local now = GetTime()
	castStart = now
	if darkUntil and now < darkUntil then
		-- She's close enough to have a nameplate
		warnShadowBarrage:Show()
		warnShadowBarrage:Play("watchstep")
		return
	end
	if lastKick and now - lastKick > 0.4 and now - lastKick < 1.5 then
		lastKick = nil
		return -- Shadow Strike
	end
	if math.abs(now - fanDue) < math.abs(now - kickDue) then
		local gap = fanGap
		fanDue, fanGap = now + 30.25, "v30.1-30.6"
		if gap == "v25.5-26.0" then fanDue = now + 25.55 end
		self:Schedule(0.3, fanAnnounce)
		timerFanofKnivesCD:Stop()
		timerFanofKnivesCD:Start(gap)
	else
		lastKick = now
		kickDue = now + (kickGap == "v15.7-15.8" and 15.75 or 21.2)
		timerForcefulKickCD:Stop()
		timerForcefulKickCD:Start(kickGap)
	end
end

function mod:CHAT_MSG_MONSTER_YELL()
	if castStart and GetTime() - castStart < 0.5 then
		envelopingShadows(self, castStart)
	end
end
