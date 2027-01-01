local mod	= DBM:NewMod("HeiganVanilla", "DBM-Raids-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod.statTypes = "normal,heroic,mythic"
else
	mod.statTypes = "normal"
end

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetMinSyncRevision(20260824000000) -- 2026, August 24th
mod:SetCreatureID(15936)
mod:SetEncounterID(1112)
mod:SetModelID(16309)
mod:SetZone(533)

mod:RegisterCombat("combat_yell", L.Pull1, L.Pull2, L.Pull3)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 29998",
		"SPELL_AURA_APPLIED 29998",
		"SPELL_AURA_REMOVED 29998",
		"UNIT_SPELLCAST_SUCCEEDED",
		"UNIT_SPELLCAST_CHANNEL_STOP"
	)

	--Regular Warnings
	local warnDance			= mod:Warning({type = "spell", spellId = 29350, color = 2, legacyOption = "announce29350spell"})
	local warnEruptionSoon	= mod:Warning({type = "sooncount", spellId = 29371, color = 2, optionDefault = false, legacyOption = "announce29371sooncount"})
	local warnFever			= mod:Warning({type = "spell", spellId = 29998, color = 1, legacyOption = "announce29998spell"})
	local warnTeleport		= mod:Warning({type = "spell", spellId = 30211, color = 2, icon = "135736", legacyOption = "announce30211spell"})
	local warnTeleportSoon	= mod:Warning({type = "soon", spellId = 30211, color = 1, icon = "135736", legacyOption = "announce30211soon"})

	--Special Warnings
	local warnFeverDispel		= mod:Warning({type = "dispel", spellId = 29998, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn29998dispel"})
	local warnGTFO		= mod:Warning({type = "gtfo", spellId = 29371, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn29371gtfo"})

	local timerEruption		= mod:NewNextCountTimer(3, 29371, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerFever		= mod:NewVarTimer("v21-34", 29998, nil, "RemoveDisease", nil, 3, nil, DBM_COMMON_L.DISEASE_ICON)
	local timerTeleport		= mod:NewNextTimer(90.6, 30211, nil, nil, nil, 6, "135736")
	local timerDance		= mod:NewBuffActiveTimer(45, 29350, nil, nil, nil, 6)

	mod.vb.eruptionCount = 1
	mod.vb.eruptionDirection = 1
	mod.vb.eruptionWave = 1

	mod:AddInfoFrameOption(29998, "RemoveDisease")

	local twipe = table.wipe
	local lines, sortedLines = {}, {}
	local feverTargets = {}
	local function updateInfoFrame()
		twipe(lines)
		twipe(sortedLines)

		for name in pairs(feverTargets) do
			sortedLines[#sortedLines + 1] = name
			lines[name] = ""
		end

		return lines, sortedLines
	end

	function mod:OnCombatStart()
		self.vb.eruptionCount = 1
		self.vb.eruptionDirection = 1
		self.vb.eruptionWave = 1
		table.wipe(feverTargets)
		warnTeleportSoon:Schedule(80.6)
		warnEruptionSoon:Schedule(13.5, self.vb.eruptionCount)
		timerTeleport:Start()
		timerEruption:Start(16.5, self.vb.eruptionCount)
		timerFever:Start("v11.3-25.9")
		self:ScheduleMethod(16.5, "EruptionTick", 10)
		if self:IsEvent() or not self:IsTrivial() then
			self:RegisterShortTermEvents(
				"SPELL_DAMAGE 29371"
			)
		end
	end

	function mod:OnCombatEnd()
		table.wipe(feverTargets)
		self:UnregisterShortTermEvents()
	end

	function mod:EruptionTick(interval)
		self.vb.eruptionWave = self.vb.eruptionWave + 1
		if self.vb.eruptionCount >= 4 then
			self.vb.eruptionDirection = -1
		elseif self.vb.eruptionCount <= 1 then
			self.vb.eruptionDirection = 1
		end
		self.vb.eruptionCount = self.vb.eruptionCount + self.vb.eruptionDirection
		if interval == 10 then
			warnEruptionSoon:Schedule(interval - 3, self.vb.eruptionCount)
		end
		timerEruption:Start(interval, self.vb.eruptionCount)
		if not (interval == 10 and self.vb.eruptionWave >= 8) then
			self:ScheduleMethod(interval, "EruptionTick", interval)
		end
	end

	local function UpdateFeverFrame()
		if not mod.Options.InfoFrame then return end
		if next(feverTargets) then
			if not DBM.InfoFrame:IsShown() then
				DBM.InfoFrame:SetHeader(DBM:GetSpellInfo(29998))
				DBM.InfoFrame:Show(20, "function", updateInfoFrame)
			else
				DBM.InfoFrame:UpdateTable(updateInfoFrame)
			end
		else
			DBM.InfoFrame:Hide()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(29998) and args:IsDestTypePlayer() then
			feverTargets[args.destName] = true
			UpdateFeverFrame()
			if (warnFeverDispel.option and self.Options[warnFeverDispel.option]) then
				warnFeverDispel:CombinedShow(0.5, args.destName)
				warnFeverDispel:ScheduleVoice(0.5, "dispelnow")
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(29998) and args:IsDestTypePlayer() then
			feverTargets[args.destName] = nil
			UpdateFeverFrame()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(29998) then
			if not (warnFeverDispel.option and self.Options[warnFeverDispel.option]) then
				warnFever:Show()
			end
			timerFever:Start()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 30211 then
			self:SendSync("Teleport")
		elseif spellId == 29350 then
			self:SendSync("DancePhase")
		elseif spellId == 29429 then -- Creature Cooldown (10 sec): eruption cadence restarts
			self:SendSync("EruptionStart")
		end
	end

	function mod:UNIT_SPELLCAST_CHANNEL_STOP(_, _, spellId)
		if spellId == 29350 then
			self:SendSync("DancePhaseFinish")
		end
	end

	do
		local Eruption = DBM:GetSpellName(29371)
		function mod:SPELL_DAMAGE(_, _, _, _, destGUID, destName, _, _, spellId, spellName)
			if (spellId == 29371 or spellName == Eruption) and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
				warnGTFO:Show(spellName)
				warnGTFO:Play("watchfeet")
			end
		end
	end

	function mod:OnSync(event)
		if not self:IsInCombat() then return end
	    if event == "Teleport" then
			self.vb.eruptionCount = 1
			self.vb.eruptionDirection = 1
			self.vb.eruptionWave = 1
			warnTeleport:Show()
			warnTeleportSoon:Cancel()
			warnEruptionSoon:Cancel()
			timerTeleport:Stop()
			timerFever:Stop()
			timerEruption:Stop()
			self:UnscheduleMethod("EruptionTick")
			timerEruption:Start(4.6, self.vb.eruptionCount)
			self:ScheduleMethod(4.6, "EruptionTick", 3)
		elseif event == "DancePhase" then
			warnDance:Show()
			timerDance:Start()
		elseif event == "DancePhaseFinish" then
			warnTeleportSoon:Schedule(80.6)
			timerTeleport:Start()
			timerFever:Start("v3.4-10")
			timerDance:Stop()
			timerEruption:Stop()
			self:UnscheduleMethod("EruptionTick")
		elseif event == "EruptionStart" then
			self.vb.eruptionCount = 1
			self.vb.eruptionDirection = 1
			self.vb.eruptionWave = 1
			warnEruptionSoon:Schedule(7, self.vb.eruptionCount)
			timerEruption:Start(10, self.vb.eruptionCount)
			self:ScheduleMethod(10, "EruptionTick", 10)
		end
	end
end
