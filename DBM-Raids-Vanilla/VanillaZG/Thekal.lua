local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local isWrath = DBM:IsWrath()
local catID
if isBCC or isClassic then
	catID = 4
elseif isWrath then--Wrath classic
	catID = 3
else--Cataclysm classic
	catID = 5
end
local mod = DBM:NewMod("Thekal", "DBM-Raids-Vanilla", catID)
local L = mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(14509, 11348, 11347)
mod:SetEncounterID(789)
mod:SetModelID(15216)
mod:SetBossHPInfoToHighest()
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 24208",
		"SPELL_AURA_APPLIED 21060 12540",
		"SPELL_AURA_REMOVED 21060 12540",
		"SPELL_SUMMON 24183",
		"CHAT_MSG_MONSTER_EMOTE",
		"CHAT_MSG_MONSTER_YELL"
	)

	mod:AddInfoFrameOption()

	--Regular Warnings
	local warnSimulKill		= mod:Warning({type = "text", text = "WarnSimulKill", color = 0, icon = 24173})
	local warnBlind			= mod:Warning({type = "target", spellId = 21060, color = 1, legacyOption = "announce21060target"})
	local warnGouge			= mod:Warning({type = "target", spellId = 12540, color = 1, legacyOption = "announce12540target"})
	local warnPhase 		= mod:Warning({type = "stagechange", spellId = 0, color = 1, voiceVersion = 2, legacyOption = "announce0stagechange"})
	local warnAdds			= mod:Warning({type = "spell", spellId = 24183, color = 2, legacyOption = "announce24183spell"})

	--Special Warnings
	local warnHeal		= mod:Warning({type = "interrupt", spellId = 24208, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn24208interrupt"})

	local timerSimulKill	= mod:NewTimer(15, "TimerSimulKill", 24173, nil, nil, 6)
	local timerBlind		= mod:NewTargetTimer(10, 21060, nil, nil, nil, 3)
	local timerGouge		= mod:NewTargetTimer(4, 12540, nil, nil, nil, 3)


	function mod:OnCombatStart()
		self:SetStage(1)
		warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(1))
		if self.Options.InfoFrame then
			DBM.InfoFrame:Show(10, "bosshealth", {
				[11347] = true,
				[11348] = true,
				[14509] = true,
			})
			self.bossHealthUpdateTime = 0.5
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(24208) and args:IsSrcTypeHostile() then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHeal:Show(args.sourceName)
				warnHeal:Play("kickcast")
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(21060) and args:IsDestTypePlayer() then
			warnBlind:Show(args.destName)
			timerBlind:Start(args.destName)
		elseif args:IsSpell(12540) and args:IsDestTypePlayer() then
			warnGouge:Show(args.destName)
			timerGouge:Start(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(21060) and args:IsDestTypePlayer() then
			timerBlind:Stop(args.destName)
		elseif args:IsSpell(12540) and args:IsDestTypePlayer() then
			timerGouge:Stop(args.destName)
		end
	end

	function mod:SPELL_SUMMON(args)
		if args:IsSpell(24183) and self:AntiSpam(3, 1) then
			warnAdds:Show()
		end
	end

	function mod:CHAT_MSG_MONSTER_EMOTE(msg)
		if msg == L.PriestDied or msg:find(L.PriestDied) then -- Starts timer before ressurection of adds.
			self:SendSync("PriestDied")
		end
	end

	function mod:CHAT_MSG_MONSTER_YELL(msg)
		if self:GetStage(1) and (msg == L.YellPhase2 or msg:find(L.YellPhase2)) then
			self:SendSync("Phase2")
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "PriestDied" then
			if self:AntiSpam(20, 2) then
				warnSimulKill:Show()
				timerSimulKill:Start()
			end
		elseif msg == "Phase2" then
			self:SetStage(2)
			warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(2))
			warnPhase:Play("ptwo")
			timerSimulKill:Stop()
			if self.Options.InfoFrame then
				DBM.InfoFrame:Hide()
			end
		end
	end
end
