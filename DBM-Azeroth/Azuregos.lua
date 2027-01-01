local mod	= DBM:NewMod("AzuregosVanilla", "DBM-Azeroth")
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(6109)--121820 TW ID, 6109 classic and SoD ID
mod:SetEncounterID(3027)--Sod Encounter ID
mod:EnableWBEngageSync()--Enable syncing engage in outdoors

mod:RegisterCombat("combat_yell", L.Pull)
if DBM:IsRestricted() then
	mod:SetModelID(11460)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 21099",
		"SPELL_CAST_SUCCESS 22067 21147"
	)

	--Regular Warnings
	local warningFrostBreath		= mod:Warning({type = "spell", spellId = 21099, color = 2, legacyOption = "announce21099spell"})

	--Special Warnings
	local warnArcaneVacuum		= mod:Warning({type = "spell", spellId = 21147, color = 2, special = true, voiceVersion = 5, voice = "teleyou", legacyOption = "SpecWarn21147spell"})
	local warnReflection		= mod:Warning({type = "spell", spellId = 22067, color = 1, special = true, optionDefault = "CasterDps", voiceVersion = 2, voice = "stilldanger", legacyOption = "SpecWarn22067spell"})

	--Timers too variable, if the max is more than double the min time, a timer for min time is more misleading than helpful
	--local timerReflectionCD		= mod:NewCDTimer(15.7, 22067, nil, "CasterDps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)--15.7-33
	--local timerFrostBreathCD		= mod:NewCDTimer(10, 21099, nil, nil, nil, 3)--10-40 (lovely)
	--local timerArcaneVacuumCD		= mod:NewCDTimer(16, 21147, nil, nil, nil, 2)--16-35

	--mod:AddReadyCheckOption(48620, false)

	function mod:OnCombatStart(delay, yellTriggered)
		if yellTriggered then
			--timerFrostBreathCD:Start(5.8-delay)
			--timerArcaneVacuumCD:Start(5.7-delay)--5.7-12
			--timerReflectionCD:Start(24.4-delay)--Recheck
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(21099) and self:AntiSpam(3, 2) then
			warningFrostBreath:Show()
			--timerFrostBreathCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(22067) then
			warnReflection:Show()
			warnReflection:Play("stilldanger")
			--pull:176.7, 31.3, 23.1, 20.8, 30.6, 26.2, 25.5, 15.7, 33.1, 30.1
			--timerReflectionCD:Start()
		elseif args:IsSpell(21147) and self:AntiSpam(5, 1) then
			warnArcaneVacuum:Show()
			warnArcaneVacuum:Play("teleyou")
			--timerArcaneVacuumCD:Start()
		end
	end
end
