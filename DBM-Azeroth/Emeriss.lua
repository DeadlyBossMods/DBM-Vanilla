local mod	= DBM:NewMod("EmerissVanilla", "DBM-Azeroth")
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod:SetCreatureID(234880)
	mod:SetEncounterID(3111)--Sod Encounter ID
	mod:RegisterCombat("combat")
else
	mod:SetCreatureID(14889)--121913 TW ID, 14889 classic ID
	mod:RegisterCombat("combat_yell", L.Pull)
end

mod:EnableWBEngageSync()--Enable syncing engage in outdoors
if DBM:IsRestricted() then
	mod:SetModelID(15366)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 24813 24814 24818 24910 24928",
		"SPELL_AURA_APPLIED 24818 24928",
		"SPELL_AURA_REMOVED 24928",
		"SPELL_AURA_APPLIED_DOSE 24818"
	)

	--Regular Warnings
	local warnNoxiousBreath			= mod:Warning({type = "stack", spellId = 24818, color = 1, optionDefault = "Tank", optionVersion = 2, legacyOption = "announce24818stack2"})
	local warnVolatileInfection		= mod:Warning({type = "target", spellId = 24928, color = 1, noFilter = true, legacyOption = "announce24928target"})

	--Special Warnings
	local warnCorruption		= mod:Warning({type = "spell", spellId = 24910, color = 1, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "healall", legacyOption = "SpecWarn24910spell"})
	local warnSleepingFog		= mod:Warning({type = "dodge", spellId = 24814, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn24814dodge"})
	local warnVolatileInfectionYou	= mod:Warning({type = "you", spellId = 24928, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn24928you"})

	local timerNoxiousBreathCD		= mod:NewVarTimer("v9.6-11.4", 24818, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerVolatileInfectionCD	= mod:NewVarTimer("v6.5-19.5", 24928, nil, "RemoveDisease", nil, 3, nil, DBM_COMMON_L.DISEASE_ICON)
	local timerSleepingFogCD		= mod:NewVarTimer("v60.0-61.6", 24814, nil, nil, nil, 3)

	mod:AddSetIconOption("SetIconOnVolatileInfection", 24928, true, 0, {8})

	function mod:OnCombatStart(_, yellTriggered)
		if yellTriggered then
			timerNoxiousBreathCD:Start(11.0)
			timerVolatileInfectionCD:Start(9.4)
			timerSleepingFogCD:Start(30.4)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(24818) then
			timerNoxiousBreathCD:Start()
		elseif args:IsSpell(24928) then
			timerVolatileInfectionCD:Start()
		elseif args:IsSpell(24910) then
			warnCorruption:Show()
			warnCorruption:Play("healall")
		elseif args:IsSpell(24813, 24814) then
			if self:AntiSpam(600, "SpecWarnFog") then -- It's more active than inactive, only warn for the initial one
				warnSleepingFog:Show()
				warnSleepingFog:Play("watchstep")
			end
			timerSleepingFogCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(24818) then
			if self:IsTanking(nil, nil, args.destName, nil, args.sourceGUID) then
				warnNoxiousBreath:Show(args.destName, args.amount or 1)
			end
		elseif args:IsSpell(24928) then
			if args:IsPlayer() then
				warnVolatileInfectionYou:Show()
				warnVolatileInfectionYou:Play("targetyou")
			else
				warnVolatileInfection:Show(args.destName)
			end
			if self.Options.SetIconOnVolatileInfection then
				self:SetIcon(args.destName, 8)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(24928) then
			if self.Options.SetIconOnVolatileInfection then
				self:SetIcon(args.destName, 0)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
end
