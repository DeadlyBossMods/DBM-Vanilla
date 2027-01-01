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
local mod	= DBM:NewMod("Firemaw", "DBM-Raids-Vanilla", catID)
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
mod:SetCreatureID(11983)
mod:SetEncounterID(613)
mod:SetZone(469)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:SetModelID(6377)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 23339 22539",
		"SPELL_AURA_APPLIED_DOSE 23341 366305",
		"SPELL_AURA_APPLIED 366305"
	)

	--(ability.id = 23339 or ability.id = 22539) and type = "begincast" or ability.id = 23341 and type = "cast"
	--Regular Warnings
	local warnWingBuffet		= mod:Warning({type = "cast", spellId = 23339, color = 1, optionDefault = "Tank", legacyOption = "announce23339cast"})
	local warnShadowFlame		= mod:Warning({type = "cast", spellId = 22539, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce22539cast"})
	local warnFlameBuffet		= mod:Warning({type = "stack", spellId = 23341, color = 2, legacyOption = "announce23341stack"})
	--Special Warnings
	local warnWingBuffetSpell	= mod:Warning({type = "spell", spellId = 23339, color = 1, special = true, optionDefault = "Tank", legacyOption = "SpecWarn23339spell"})

	local timerWingBuffetCD		= mod:NewVarTimer("v31.6-42.1", 23339, nil, "Tank", nil, 2)
	local timerShadowFlameCD	= mod:NewVarTimer("v13-25.9", 22539, nil, false)

	local warnStatic, yellStaticHigh
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		warnStatic		= mod:Warning({type = "moveaway", spellId = 366305, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn366305moveaway"})
		yellStaticHigh		= mod:NewCountYell(366305)
	end

	function mod:OnCombatStart()
		timerShadowFlameCD:Start("v11.3-24.3")
		timerWingBuffetCD:Start("v30.6-40.4")
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(23339) then
			if not self.Options[warnWingBuffetSpell.option] then -- Don't show warning as both normal and special
				warnWingBuffet:Show()
			end
			timerWingBuffetCD:Start()
			warnWingBuffetSpell:Show()
		elseif args:IsSpell(22539) then
			warnShadowFlame:Show()
			timerShadowFlameCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED_DOSE(args)
		if args:IsSpell(23341) and args:IsPlayer() then
			local amount = args.amount or 1
			if (amount >= 4) and (amount % 2 == 0) then--Starting at 4, every even amount warn stack
				warnFlameBuffet:Show(args.destName, amount)
			end
		elseif args:IsSpell(366305) then -- Stacks up to 10 then explode, good idea to spread at ~7
			local amount = args.amount or 1
			if (amount == 7 or amount == 9) and args:IsPlayer() then
				warnStatic:Show()
				warnStatic:Play("runout")
			end
			if amount >= 7 and args:IsPlayer() then
				yellStaticHigh:Show(amount)
			end
		end
	end

	mod.SPELL_AURA_APPLIED = mod.SPELL_AURA_APPLIED_DOSE
end
