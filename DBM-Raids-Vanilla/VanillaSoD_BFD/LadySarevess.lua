if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("LadySarevessSoD", "DBM-Raids-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(204068)
mod:SetEncounterID(2699)--2762 is likely 5 man version in instance type 201
mod:SetHotfixNoticeRev(20231208000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(48)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 407568",
		"SPELL_CAST_SUCCESS 407794 407653",
		"SPELL_AURA_APPLIED 407791 407653 407548 407546",
		"UNIT_DIED"
	)

	--TODO, add spawns/timings?
	--TODO, tank stack/swap alerts?
	--TODO, add cleave at all? 407811
	--Regular Warnings
	local warningAkumaisRage		= mod:Warning({type = "target", spellId = 407791, color = 2, optionDefault = "Healer|Tank|RemoveEnrage", noFilter = true, legacyOption = "announce407791target"})
	local warningForkedLightning	= mod:Warning({type = "target", spellId = 407653, color = 2, noFilter = true, legacyOption = "announce407653target"})
	local warningFreezingArrowStun	= mod:Warning({type = "target", spellId = 407546, color = 1, noFilter = true, legacyOption = "announce407546target"})

	--Special Warnings
	local warnForkedLightning	= mod:Warning({type = "moveaway", spellId = 407653, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn407653moveaway"})
	local yellnForkedLightning		= mod:NewYell(407653)
	local warnFreezingArrow		= mod:Warning({type = "gtfo", spellId = 407568, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn407568gtfo"})

	local timerForkedLightningCD	= mod:NewCDTimer(20.6, 407653, nil, nil, nil, 3)
	local timerFreezingArrowCD		= mod:NewCDTimer(22.9, 407568, nil, nil, nil, 3)
	local timerTriplePunctureCD		= mod:NewCDNPTimer(10.9, 407794, nil, nil, nil, 5)

	function mod:OnCombatStart(delay)
		timerFreezingArrowCD:Start(5-delay)
		timerForkedLightningCD:Start(15-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(407568) then
			timerFreezingArrowCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(407794) then
			timerTriplePunctureCD:Start(nil, args.sourceGUID)
		elseif args:IsSpell(407653) then
			timerForkedLightningCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(407791) then
			warningAkumaisRage:Show(args.destName)
		elseif args:IsSpell(407653) then
			if args:IsPlayer() then
				warnForkedLightning:Show()
				warnForkedLightning:Play("scatter")
				yellnForkedLightning:Yell()
			else
				warningForkedLightning:Show(args.destName)
			end
		elseif args:IsSpell(407548) then
			if args:IsPlayer() and self:AntiSpam(3, 2) then
				warnFreezingArrow:Show(args.spellName)
				warnFreezingArrow:Play("watchfeet")
			end
		elseif args:IsSpell(407546) then
			if args:IsDestTypeHostile() then--Add, without aggregation
				warningFreezingArrowStun:Show(args.destName)
			elseif args:IsDestTypePlayer() then--Players with 1 sec agggregation
				warningFreezingArrowStun:CombinedShow(1, args.destName)
			end
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 204645 or cid == 204091 or cid == 209209 then--Blackfathom Elites
			timerTriplePunctureCD:Stop(args.destGUID)
		end
	end
end
