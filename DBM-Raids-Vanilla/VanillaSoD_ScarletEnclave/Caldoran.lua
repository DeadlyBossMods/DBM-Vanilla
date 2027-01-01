if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("Caldoran", "DBM-Raids-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")

mod:SetZone(2856)
mod:SetEncounterID(3189)
mod:SetCreatureID(241006)
mod:DisableRegenDetection()
mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 1229226 1230908 1229714 1230697 1231651 1229236 1231618 1231654 1230271 1231027 1229114",
		"SPELL_CAST_SUCCESS 1230137 1230125",
		"SPELL_AURA_APPLIED 1229272 1229503",
		"UNIT_HEALTH"
	)

	-- FIXME: this should be in core
	local function castTime(spellId)
		local timer = select(4, DBM:GetSpellInfo(spellId)) or 1000 -- GetSpellInfo takes YOUR spell haste into account...WTF?
		local spellHaste = select(4, DBM:GetSpellInfo(10059)) / 10000 -- 10059 = Stormwind Portal, should have 10000 ms cast time
		return timer / spellHaste / 1000
	end

	-- blessed feather: 5:51 1230276, 6:20 1230333 portal, 6:11 dying light 1231582, 5:59 1230268 dying light twice, 5:51 1230271 dying light again, 6:12 collapse cathedral 675770

	-- Not 100% sure about the phases and triggers, but looks health based, not sure about good names and what is phase 2 vs. phase 1.5 maybe?
	local timerDyingLightCast	= mod:NewStageCountTimer(1230271)
	local warnPhase2Soon		= mod:Warning({type = "prestage", spellId = 2, color = 1, legacyOption = "announce2prestage"})
	local warnPhase4Soon		= mod:Warning({type = "prestage", spellId = 4, color = 1, legacyOption = "announce4prestage"})
	local warnPhase2			= mod:Warning({type = "stage", spellId = 2, color = 1, legacyOption = "announce2stage"})
	local warnPhase3			= mod:Warning({type = "stage", spellId = 3, color = 1, legacyOption = "announce3stage"})
	local warnPhase4			= mod:Warning({type = "stage", spellId = 4, color = 1, legacyOption = "announce4stage"})

	-- Execution Sentence: Not exactly sure about timer
	local warnExecutionSentence		= mod:Warning({type = "target", spellId = 1229503, color = 2, noFilter = true, legacyOption = "announce1229503target"})
	local timerExecutionSentence	= mod:NewVarTimer("v117-130", 1229503)


	-- Quietus: phase 3 only, somewhat exact timer
	local timerQuietus = mod:NewVarTimer("v24.5-29", 1231651)
	local warnQuietus = mod:Warning({type = "cast", spellId = 1231651, color = 2, legacyOption = "announce1231651cast"})

	-- Blinding Flare
	local timerFlare = mod:NewVarTimer("v29-34", 1229714)
	local timerFlareCast = mod:NewCastTimer(1229714)
	local warnFlare = mod:Warning({type = "spell", spellId = 1229714, color = 2, special = true, voiceVersion = 8, voice = "turnaway", legacyOption = "SpecWarn1229714spell"})

	-- Conflagration: timer seems very random and cast often, nothing for now
	local warnConflag = mod:Warning({type = "target", spellId = 1229272, color = 2, noFilter = true, legacyOption = "announce1229272target"})
	local yellConflag = mod:NewYell(1229272)

	-- Shattered Onslaught: only last phase, cast quite often, nothing for now

	-- Wake of Ashes: phase 1 id 1231618, last phase id 1231654
	local timerWake1 = mod:NewVarTimer("v25-33", 1231618)
	local warnWake1 = mod:Warning({type = "cast", spellId = 1231618, color = 2, legacyOption = "announce1231618cast"})
	local timerWake2 = mod:NewVarTimer("v19-22", 1231654)
	local warnWake2 = mod:Warning({type = "cast", spellId = 1231654, color = 2, legacyOption = "announce1231654cast"})

	-- Reclamation: Rare, not sure about trigger, seems to be every ~2 minutes but +/- 10 sec
	local warnReclamation = mod:Warning({type = "cast", spellId = 1229236, color = 2, legacyOption = "announce1229236cast"})

	-- Cessation: rare, not sure about importance
	local warnCessation = mod:Warning({type = "cast", spellId = 1230697, color = 2, legacyOption = "announce1230697cast"})

	-- Righteous Flame: cast by adds and interruptible
	local warnFlame		= mod:Warning({type = "interrupt", spellId = 1229226, color = 1, special = true, voiceVersion = 2, voice = "kickcast"})
	local castNpFlame	= mod:NewCastNPTimer(castTime(1229226), 1229226)

	local warnDevotedOffering		= mod:Warning({type = "interrupt", spellId = 1229114, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1229114interrupt"})
	local castNpDevotedOffering		= mod:NewCastNPTimer(castTime(1229114), 1229114)

	-- Judge Unworthy: cast by boss (rare, later phases only) and interruptible
	local warnJudge		= mod:Warning({type = "interrupt", spellId = 1230908, color = 1, special = true, voiceVersion = 2, voice = "kickcast"})
	local castNpJudge	= mod:NewCastNPTimer(castTime(1230908), 1230908)

	-- Ghosts in last phase, they just follow a player around, no good detection except when they hit players
	--Regular Warnings
	local warnGhost			= mod:Warning({type = "target", spellId = 1222773, color = 2, noFilter = true, legacyOption = "announce1222773target"}) -- Generic "Ghost" spell with no further description or tooltip
	--Special Warnings
	local warnGhostYou		= mod:Warning({type = "move", spellId = 1222773, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn1222773move"})

	local berserkTimer = mod:NewBerserkTimer(360)

	mod:NewGtfo{spell = 1230809, spellDamage = false, spellPeriodicDamage = false}
	mod:NewGtfo{spell = 1229397, spellDamage = false, spellPeriodicDamage = false}

	local p2WarnShown = false
	local p4WarnShown = false
	local berserkTimerStarted = false

	function mod:OnCombatStart(delay)
		p2WarnShown = false
		p4WarnShown = false
		berserkTimerStarted = false
		timerFlare:Start()
		self:SetStage(1)
		-- timerWakeP1:Start() -- TODO: inaccurate on pull
		timerExecutionSentence:Start("v32-48") -- terribly inaccurate, but it's either ~29-32 seconds or 40-48, never anything in between
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(1229226) then
			if self:CheckInterruptFilter(args.sourceGUID, true, true) then -- 1 sec cast, you're not gonna interrupt it unless you are targeting it
				warnFlame:Show(args.sourceName)
				warnFlame:Play("kickcast")
			end
			castNpFlame:Start(args.sourceGUID)
		elseif args:IsSpell(1230908) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnJudge:Show(args.sourceName)
				warnJudge:Play("kickcast")
			end
			castNpJudge:Start(args.sourceGUID)
		elseif args:IsSpell(1229114) then
			-- don't check for CD or can interrupt, can use stun etc here
			-- always show warning if you are targeting the add casting it, but heavily anti-spam it if you aren't
			-- multiple adds cast this at the same time and repeat it pretty soon after an interrupt
			local interruptFilterTarget = self:CheckInterruptFilter(args.sourceGUID, true, false)
			local interruptFilter = self:CheckInterruptFilter(args.sourceGUID, false, false)
			if interruptFilter and (interruptFilterTarget or self:AntiSpam(20, "Interrupt")) then
				warnDevotedOffering:Show(args.sourceName)
				warnDevotedOffering:Play("kickcast")
			end
			castNpDevotedOffering:Start(args.sourceGUID)
		elseif args:IsSpell(1229714) then
			timerFlare:Start()
			timerFlareCast:Start()
			warnFlare:Show()
			warnFlare:Play("turnaway")
			warnFlare:ScheduleVoice(3, "safenow")
		elseif args:IsSpell(1230697) then
			warnCessation:Show()
		elseif args:IsSpell(1231651) then
			timerQuietus:Start()
			warnQuietus:Show()
		elseif args:IsSpell(1229236) then
			warnReclamation:Show()
		elseif args:IsSpell(1231618) then
			warnWake1:Show()
			timerWake1:Start()
		elseif args:IsSpell(1231654) then
			warnWake2:Show()
			timerWake2:Start()
		elseif args:IsSpell(1230271) then
			timerDyingLightCast:Start(20, 3)
			warnPhase3:Show()
			timerFlare:Stop()
			timerWake1:Stop()
			self:SetStage(3)
			-- The phase actually only starts once you "engage" him again outside which is a bit annoying to detect
			self:RegisterShortTermEvents("SWING_DAMAGE", "SWING_MISSED")
		elseif args:IsSpell(1231027) then
			warnPhase4:Show()
			self:SetStage(4)
			timerWake2:Stop()
			timerQuietus:Stop()
			timerExecutionSentence:Stop()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(1230137, 1230125) then
			if self:AntiSpam(10, "Phase2") then
				warnPhase2:Show()
				self:SetStage(2)
				timerExecutionSentence:Stop()
				timerWake1:Stop()
				timerFlare:Stop()
			end
		end
	end

	function mod:SWING_DAMAGE(srcGuid, _, _, _, dstGuid, dstName)
		local cid = DBM:GetCIDFromGUID(srcGuid)
		if cid == 241006 and not berserkTimerStarted and not berserkTimer.bar:IsStarted() then -- Check both the timer and variable to handle reload/timer recovery during P3+
			berserkTimer:Start()
			berserkTimerStarted = true
		elseif cid == 242557 or cid == 242564 then
			if self:AntiSpam(10, "Ghost", dstName) then
				warnGhost:Show(dstName)
			end
			if dstGuid == UnitGUID("player") and self:AntiSpam(5, "GhostYou") then
				warnGhostYou:Show()
				warnGhostYou:Play("runaway")
			end
		end
	end
	mod.SWING_MISSED = mod.SWING_DAMAGE

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(1229272) and DBM:GetCIDFromGUID(args.sourceGUID) == 241006 then
			-- TODO: there's also 1229397 which comes from the environment, how are these two related? spread? for now just a yell
			warnConflag:Show(args.destName)
			if args:IsPlayer() then
				yellConflag:Show()
			end
		elseif args:IsSpell(1229503) then
			warnExecutionSentence:Show(args.destName)
			timerExecutionSentence:Start()
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetUnitCreatureId(uId) == 241006 then
			local hp = UnitHealth(uId) / UnitHealthMax(uId)
			if hp <= 0.59 and hp >= 0.55 and not p2WarnShown then -- triggers at ~55%?
				p2WarnShown = true
				warnPhase2Soon:Show()
			elseif hp <= 0.15 and hp >= 0.10 and not p4WarnShown then -- triggers at ~10.5%?
				p4WarnShown = true
				warnPhase4Soon:Show()
			end
		end
	end
end
