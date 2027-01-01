if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("DreamscytheAndWeaverSoD", "DBM-Raids-Vanilla", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(220833, 220864)--Dreamscythe, Weaver
mod:SetEncounterID(2955)
mod:SetBossHPInfoToHighest()
--mod:SetUsedIcons(8)
mod:SetHotfixNoticeRev(20240405000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(109)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 443766 443830 443793 443827",
		"SPELL_CAST_SUCCESS 442620",
		"SPELL_AURA_APPLIED 443302 442622",
		"SPELL_AURA_APPLIED_DOSE 442622",
		"SPELL_AURA_REMOVED 443302"
	)

	--[[
	(ability.id = 443766 or ability.id = 443830 or ability.id = 443793 or ability.id = 443827) and type = "begincast"
	 or (ability.id = 442622 or ability.id = 442620) and type = "cast"
	 or ability.id = 443302
	--]]
	--Once again, timers are too variable across board for acid breath and wing flap, especially when both out. Wing buffet has problem too in stage 3 but a bit more consistent in stage 1 and 2
	--Regular Warnings
	local warnPhase						= mod:Warning({type = "stagechange", spellId = 0, color = 1, noFilter = true, legacyOption = "announce0stagechange"})
	--local warnTheClaw					= mod:Warning({type = "target", spellId = 432062, color = 2, noFilter = true, legacyOption = "announce432062target"})
	local warnAcidBreath				= mod:Warning({type = "stack", spellId = 442622, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce442622stack"})--Used by both
	local warnWingFlap					= mod:Warning({type = "spell", spellId = 442620, color = 2, legacyOption = "announce442620spell"})--Used by both

	--Special Warnings
	local warnWingBuffet			= mod:Warning({type = "spell", spellId = 443766, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn443766spell"})
	local warnDelayedWingBuffet		= mod:Warning({type = "spell", spellId = 443830, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn443830spell"})

	--local timerAcidBreathCD			= mod:NewAITimer(11.3, 442622, nil, "Healer|Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Far to variable
	--local timerTheClawCD				= mod:NewAITimer(15.2, 432062, nil, nil, nil, 3)
	local timerWingBuffetCD				= mod:NewCDTimer(22.6, 443766, nil, nil, nil, 3)--22.6-70 (they have same variable timer, only need one object

	function mod:OnCombatStart(delay)
		self:SetStage(1)
		timerWingBuffetCD:Start(19.4-delay)--19-26
	end


	function mod:SPELL_CAST_START(args)
		if args:IsSpell(443766, 443793) then--Diff Ids based on which side boss goes to
			if self:AntiSpam(3, 1) then--Aggregate warnings when both dragons are out, they're cast at same time
				warnWingBuffet:Show()
				warnWingBuffet:Play("carefly")
				timerWingBuffetCD:Start()
			end
		elseif args:IsSpell(443830, 443827) then--Diff Ids based on which side boss goes to
			if self:AntiSpam(3, 1) then--Aggregate warnings when both dragons are out, they're cast at same time
				warnDelayedWingBuffet:Show()
				warnDelayedWingBuffet:Play("carefly")
				timerWingBuffetCD:Start()
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(442620) then
			warnWingFlap:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 443302 and args:GetDestCreatureID() == 220833 then--Emerald Ward on Dreamscythe
			self:SetStage(2)
			warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(2))
			warnPhase:Play("ptwo")
			timerWingBuffetCD:Stop()
			timerWingBuffetCD:Start(5)
		elseif spellId == 442622 then
			local uId = DBM:GetRaidUnitId(args.destName, true)
			--Makes sure the target of the debuff, is highest threat of the caster
			--(basically filters everyone who's not actively tanking mob such as melee in wrong place)
			if self:IsTanking(uId, nil, nil, false, args.sourceGUID) then--playerUnitID, enemyUnitID, isName, onlyRequested, enemyGUID
				local amount = args.amount or 1
				warnAcidBreath:Show(args.destName, amount)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 443302 and args:GetDestCreatureID() == 220833 then--Emerald Ward removed from Dreamscythe
			self:SetStage(3)
			warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(3))
			warnPhase:Play("pthree")
			timerWingBuffetCD:Stop()
			timerWingBuffetCD:Start(3)--Can be as early as 3 or delayed quite a bit
		end
	end
end
