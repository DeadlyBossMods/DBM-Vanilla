local mod	= DBM:NewMod("NothVanilla", "DBM-Raids-Vanilla", 1)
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
mod:SetMinSyncRevision(20260828000000) -- 2026, August 28th
mod:SetCreatureID(15954)
mod:SetEncounterID(1117)
mod:SetModelID(16590)
mod:SetZone(533)

mod:RegisterCombat("combat_yell", L.Pull1, L.Pull2, L.Pull3)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 29213 29212 29208",
		"SPELL_AURA_APPLIED 29213",
		"SPELL_AURA_REMOVED 29213",
		"UNIT_TARGETABLE_CHANGED",
		"CHAT_MSG_MONSTER_YELL"
	)

	--[[
	source.id = 15954 and (type = "begincast" or type = "cast")
	 or (source.type = "NPC" and source.firstSeen = timestamp) or (target.type = "NPC" and target.firstSeen = timestamp)
	--]]
	--Regular Warnings
	local warnTeleportNow	= mod:Warning({type = "text", text = "WarningTeleportNow", color = 2, icon = "135736"})
	local warnTeleportSoon	= mod:Warning({type = "text", text = "WarningTeleportSoon", color = 1, icon = "135736"})
	local warnBlink			= mod:Warning({type = "spell", spellId = 29208, color = 2, legacyOption = "announce29208spell"})
	local warnCurse			= mod:Warning({type = "spell", spellId = 29213, color = 1, legacyOption = "announce29213spell"})

	--Special Warnings
	local warnAdds		= mod:Warning({type = "adds", spellId = 29252, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, iconOverride = "136187", voice = "killmob", legacyOption = "SpecWarn29252adds"})
	local warnCurseDispel 	= mod:Warning({type = "dispel", spellId = 29213, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn29213dispel"})

	local timerTeleport		= mod:NewTimer(90, "TimerTeleport", "135736", nil, nil, 6)
	local timerTeleportBack	= mod:NewTimer(70, "TimerTeleportBack", "135736", nil, nil, 6)
	local timerCurse       	= mod:NewBuffFadesTimer(10, 29213, nil, "RemoveCurse", nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerCurseCD		= mod:NewVarTimer("v51.8-66.8", 29213, nil, "RemoveCurse", nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerAddsCD		= mod:NewAddsCountTimer(30, 29252, nil, "-Healer", nil, 1, "136187")

	mod:AddInfoFrameOption(29213, "RemoveCurse")

	local twipe = table.wipe
	local lines, sortedLines = {}, {}
	local curseTargets = {}
	local function updateInfoFrame()
		twipe(lines)
		twipe(sortedLines)

		for name in pairs(curseTargets) do
			sortedLines[#sortedLines + 1] = name
			lines[name] = ""
		end

		return lines, sortedLines
	end

	mod.vb.teleCount = 0
	mod.vb.addsCount = 0

	function mod:OnCombatStart()
		table.wipe(curseTargets)
		self.vb.teleCount = 0
		self.vb.addsCount = 0
		warnTeleportSoon:Schedule(70.6)
		timerAddsCD:Start("v6.5-22.7", self.vb.addsCount + 1)
		timerCurseCD:Start("v6.5-25.9")
		timerTeleport:Start(90.6)
		self:ScheduleMethod(90.6, "Balcony")
	end

	function mod:OnCombatEnd()
		table.wipe(curseTargets)
	end

	function mod:UNIT_TARGETABLE_CHANGED()
		if self:LatencyCheck() then
			self:SendSync("TeleportBalcony")
		end
	end

	function mod:Balcony()
		self.vb.teleCount = self.vb.teleCount + 1
		self.vb.addsCount = 0
		warnTeleportSoon:Cancel()
		timerAddsCD:Stop()
		timerCurseCD:Stop()
		timerTeleport:Stop()
		local timer
		if self.vb.teleCount == 1 then
			timer = 72.8 -- Variation 72.8-74.8, but cannot schedule a string
			timerAddsCD:Start(3, self.vb.addsCount + 1)
		elseif self.vb.teleCount == 2 then
			timer = 97--Unknown in Classic
			timerAddsCD:Start(3, self.vb.addsCount + 1)
		elseif self.vb.teleCount == 3 then
			timer = 126--Unknown in Classic
			timerAddsCD:Start(3, self.vb.addsCount + 1)
		else
			timer = 55--Unknown in Classic
		end
		timerTeleportBack:Start(timer)
		warnTeleportSoon:Schedule(timer - 20)
		warnTeleportNow:Show()
		self:ScheduleMethod(timer, "BackInRoom")
	end

	function mod:BackInRoom()
		self.vb.addsCount = 0
		warnTeleportSoon:Cancel()
		timerAddsCD:Stop()
		timerTeleportBack:Stop()
		local timer
		if self.vb.teleCount == 1 then
			timer = 109--Unknown in Classic
			timerAddsCD:Start("v3.4-7.8", self.vb.addsCount + 1)
		elseif self.vb.teleCount == 2 then
			timer = 173--Unknown in Classic
			timerAddsCD:Start(17, self.vb.addsCount + 1)
		elseif self.vb.teleCount == 3 then
			timer = 93--Unknown in Classic
		else
			timer = 35--Unknown in Classic
		end
		timerTeleport:Start(timer)
		warnTeleportSoon:Schedule(timer - 20)
		warnTeleportNow:Show()
		if self.vb.teleCount == 4 then--11-12 except after 4th return it's 17
			timerCurseCD:Start(17)--verify consistency though
		else
			timerCurseCD:Start(10)--11 in wrath, 9 or 10 in classic, well based off numpty POV
		end
		self:ScheduleMethod(timer, "Balcony")
	end

	local function UpdateCurseFrame()
		if not mod.Options.InfoFrame then return end
		if next(curseTargets) then
			if not DBM.InfoFrame:IsShown() then
				DBM.InfoFrame:SetHeader(DBM:GetSpellInfo(29213))
				DBM.InfoFrame:Show(20, "function", updateInfoFrame)
			else
				DBM.InfoFrame:UpdateTable(updateInfoFrame)
			end
		else
			DBM.InfoFrame:Hide()
			timerCurse:Stop()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(29213) and args:IsDestTypePlayer() then
			curseTargets[args.destName] = true
			UpdateCurseFrame()
			if (warnCurseDispel.option and self.Options[warnCurseDispel.option]) then
				warnCurseDispel:CombinedShow(0.5, args.destName)
				warnCurseDispel:ScheduleVoice(0.5, "dispelnow")
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(29213) and args:IsDestTypePlayer() then
			curseTargets[args.destName] = nil
			UpdateCurseFrame()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(29213) then
			if not (warnCurseDispel.option and self.Options[warnCurseDispel.option]) then
				warnCurse:Show()
			end
			timerCurse:Start()
			timerCurseCD:Start()
		elseif args:IsSpell(29208) and args:IsSrcTypeHostile() then
			warnBlink:Show()
		end
	end

	function mod:CHAT_MSG_MONSTER_YELL(msg)
		if msg == L.AddsYell or msg:find(L.AddsYell) then
			self:SendSync("Adds")
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "TeleportBalcony" then
			self:UnscheduleMethod("Balcony")
			self:Balcony()
		elseif msg == "Adds" then
			self.vb.addsCount = self.vb.addsCount + 1
			warnAdds:Show()
			warnAdds:Play("killmob")
			if self.vb.teleCount == 0 then
				if self.vb.addsCount < 3 then
					timerAddsCD:Start("v25.9-42", self.vb.addsCount + 1)
				else
					timerAddsCD:Stop()
				end
			elseif self.vb.teleCount == 1 then
				if self.vb.addsCount == 1 then
					timerAddsCD:Start(33.9, self.vb.addsCount + 1)
				elseif self.vb.addsCount == 2 then
					timerAddsCD:Start(30, self.vb.addsCount + 1)
				end
			elseif self.vb.teleCount == 2 then--30, 32, 32, 30
				if self.vb.addsCount == 1 or self.vb.addsCount == 4 then
					timerAddsCD:Start(30, self.vb.addsCount + 1)
				elseif self.vb.addsCount == 2 or self.vb.addsCount == 3 then
					timerAddsCD:Start(32, self.vb.addsCount + 1)
				end
			end
		end
	end
end
