local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 3
else--retail or wrath classic and later
	catID = 2
end
local mod	= DBM:NewMod("Kurinnaxx", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15348)
mod:SetEncounterID(718)
mod:SetModelID(15742)
mod:SetZone(509)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CREATE 25648",
		"SPELL_AURA_APPLIED 25646 26527",
		"SPELL_AURA_APPLIED_DOSE 25646",
		"SPELL_AURA_REMOVED 25646"
	)

	--Regular Warnings
	local warnWound			= mod:Warning({type = "stack", spellId = 25646, color = 1, optionDefault = "Tank", legacyOption = "announce25646stack"})
	local warnSandTrap		= mod:Warning({type = "target", spellId = 25656, color = 2, noFilter = true, legacyOption = "announce25656target"})
	local warnFrenzy		= mod:Warning({type = "spell", spellId = 26527, color = 2, legacyOption = "announce26527spell"})

	--Special Warnings
	local warnSandTrapYou	= mod:Warning({type = "you", spellId = 25656, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn25656you"})
	local yellSandTrap		= mod:NewYell(25656)
	local warnWoundStack		= mod:Warning({type = "stackyou", spellId = 25646, color = 1, special = true, optionDefault = "Tank", stacks = 5, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn25646stack"})
	local warnWoundTaunt= mod:Warning({type = "taunt", spellId = 25646, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn25646taunt"})

	local timerWound		= mod:NewTargetTimer(15, 25646, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerSandTrapCD	= mod:NewCDTimer(8, 25656, nil, nil, nil, 3)

	function mod:OnCombatStart()
		timerSandTrapCD:Start()
	end

	function mod:SPELL_CREATE(args)
		if args:IsSpell(25648) then
			timerSandTrapCD:Start()
			if args:IsPlayerSource() then
				warnSandTrapYou:Show()
				warnSandTrapYou:Play("targetyou")
				yellSandTrap:Yell()
			else
				warnSandTrap:Show(args.sourceName)
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(25646) and not self:IsTrivial() then
			local amount = args.amount or 1
			timerWound:Start(args.destName)
			if amount >= 5 then
				if args:IsPlayer() then
					warnWoundStack:Show(amount)
					warnWoundStack:Play("stackhigh")
				elseif not DBM:UnitDebuff("player", args.spellName) and not UnitIsDeadOrGhost("player") then
					warnWoundTaunt:Show(args.destName)
					warnWoundTaunt:Play("tauntboss")
				else
					warnWound:Show(args.destName, amount)
				end
			else
				warnWound:Show(args.destName, amount)
			end
		elseif args:IsSpell(26527) then
			warnFrenzy:Show()
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(25646) then
			timerWound:Stop(args.destName)
		end
	end
end
