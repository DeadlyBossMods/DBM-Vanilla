if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("AkumaiSoD", "DBM-Raids-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(213334)
mod:SetEncounterID(2891)--2767 is likely 5 man version in instance type 201
mod:SetHotfixNoticeRev(20231201000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(48)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 429168",
		"SPELL_CAST_SUCCESS 429207 429541 429359 429353",
		"SPELL_AURA_APPLIED 427625 428482",
		"SPELL_AURA_APPLIED_DOSE 427625 428482",
		"SPELL_AURA_REMOVED 429541"
	)

	--NOTE, corrosive blast is random target, but bosses target nils out so can't target scan
	--TODO, Shadowbolt Volley ability from elemental adds? blue post mentions such an ability but no such ability exists in logs
	--Regular Warnings
	local warnCorrosion				= mod:Warning({type = "stack", spellId = 427625, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce427625stack"})
	local warnDarkProtection		= mod:Warning({type = "spell", spellId = 429541, color = 2, legacyOption = "announce429541spell"})
	local warnDarkProtectionOver	= mod:Warning({type = "ends", spellId = 429541, color = 2, legacyOption = "announce429541ends"})
	local warnShadowSeep			= mod:Warning({type = "stack", spellId = 428482, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce428482stack"})

	--Special Warnings
	local warnCorrosiveBlast	= mod:Warning({type = "dodge", spellId = 429168, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn429168dodge"})
	local warnVoidBlast			= mod:Warning({type = "dodge", spellId = 429359, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn429359dodge"})

	local timerCorrosiveBlastCD		= mod:NewCDTimer(21, 429168, nil, nil, nil, 3)
	local timerCorrosiveBiteCD		= mod:NewCDTimer(6.5, 429207, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerVoidBlastCD			= mod:NewCDTimer(21, 429359, nil, nil, nil, 3)
	local timerVoidFangCD			= mod:NewCDTimer(6.5, 429353, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)


	function mod:OnCombatStart(delay)
		self:SetStage(1)
		timerCorrosiveBiteCD:Start(3-delay)
		timerCorrosiveBlastCD:Start(21.2-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(429168) then
			warnCorrosiveBlast:Show()
			warnCorrosiveBlast:Play("breathsoon")
			timerCorrosiveBlastCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(429207) then
			timerCorrosiveBiteCD:Start()
		elseif args:IsSpell(429541) then
			self:SetStage(2)
			timerCorrosiveBiteCD:Stop()
			timerCorrosiveBlastCD:Stop()
			warnDarkProtection:Show()
		elseif args:IsSpell(429359) then
			warnVoidBlast:Show()
			warnVoidBlast:Play("breathsoon")
			timerVoidBlastCD:Start()
		elseif args:IsSpell(429353) then
			timerVoidFangCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(427625) then
			local amount = args.amount or 1
			if amount >= 3 then
				warnCorrosion:Show(args.destName, amount)
			end
		elseif args:IsSpell(428482) then
			local amount = args.amount or 1
			if amount >= 3 then
				warnShadowSeep:Show(args.destName, amount)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(429541) then
			warnDarkProtectionOver:Show()
			timerVoidFangCD:Start(3.7)
			timerVoidBlastCD:Start()--21
		end
	end
end
