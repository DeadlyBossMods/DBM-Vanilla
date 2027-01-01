if DBM:IsSeasonal("SeasonOfDiscovery") then return end--If SoM/SoD, this is handled by combo mod
local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local isWrath = DBM:IsWrath()
local catID
if isWrath then
	catID = 4
elseif isBCC or isClassic then
	catID = 5
else--retail or cataclysm classic and later
	catID = 3
end
local mod	= DBM:NewMod("Ebonroc", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(14601)
mod:SetEncounterID(614)
mod:SetZone(469)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:SetModelID(6377)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 23339 22539",
		"SPELL_AURA_APPLIED 23340",
		"SPELL_AURA_REMOVED 23340"
	)

	--(ability.id = 23339 or ability.id = 22539) and type = "begincast"
	--Regular Warnings
	local warnWingBuffet	= mod:Warning({type = "cast", spellId = 23339, color = 1, optionDefault = "Tank", legacyOption = "announce23339cast"})
	local warnShadowFlame	= mod:Warning({type = "cast", spellId = 22539, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce22539cast"})
	local warnShadow		= mod:Warning({type = "target", spellId = 23340, color = 3, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce23340target"})

	--Special Warnings
	local warnShadowYou		= mod:Warning({type = "you", spellId = 23340, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn23340you"})
	local warnShadowTaunt	= mod:Warning({type = "taunt", spellId = 23340, color = 3, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn23340taunt"})

	local timerWingBuffetCD	= mod:NewVarTimer("v31.1-36", 23339, nil, "Tank", nil, 2)
	local timerShadowFlameCD= mod:NewVarTimer("v12.9-23.4", 22539, nil, false)
	local timerShadow		= mod:NewTargetTimer(8, 23340, nil, "Tank", 2, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart()
		timerShadowFlameCD:Start("v11.3-21.1")
		timerWingBuffetCD:Start("v30.2-35.6")
	end

	function mod:SPELL_CAST_START(args)--did not see ebon use any of these abilities
		if args:IsSpell(23339) then
			warnWingBuffet:Show()
			timerWingBuffetCD:Start()
		elseif args:IsSpell(22539) then
			warnShadowFlame:Show()
			timerShadowFlameCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(23340) then
			if args:IsPlayer() then
				warnShadowYou:Show()
				warnShadowYou:Play("targetyou")
			else
				if warnShadowTaunt.option and self.Options[warnShadowTaunt.option] and (self:IsTank() or not DBM.Options.FilterTankSpec) then
					warnShadowTaunt:Show(args.destName)
					warnShadowTaunt:Play("tauntboss")
				else
					warnShadow:Show(args.destName)
				end
			end
			timerShadow:Start(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(23340) then
			timerShadow:Stop(args.destName)
		end
	end
end
