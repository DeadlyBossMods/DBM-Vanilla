local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 3
else--retail or wrath classic and later
	catID = 2
end
local mod	= DBM:NewMod("Ossirian", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15339)
mod:SetEncounterID(723)
mod:SetModelID(15432)
mod:SetZone(509)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 25195",
		"SPELL_AURA_APPLIED 25176 25189 25177 25178 25180 25181 25183",
		"SPELL_AURA_REMOVED 25189"
	)

	local warnSupreme			= mod:Warning({type = "spell", spellId = 25176, color = 2, legacyOption = "announce25176spell"})
	local warnCyclone			= mod:Warning({type = "target", spellId = 25189, color = 3, legacyOption = "announce25189target"})
	local warnFireWeakness		= mod:Warning({type = "spell", spellId = 25177, color = 0, optionDefault = "CasterDps", legacyOption = "announce25177spell"})
	local warnFrostWeakness		= mod:Warning({type = "spell", spellId = 25178, color = 0, optionDefault = "CasterDps", legacyOption = "announce25178spell"})
	local warnNatureWeakness	= mod:Warning({type = "spell", spellId = 25180, color = 0, optionDefault = "CasterDps", legacyOption = "announce25180spell"})
	local warnArcaneWeakness	= mod:Warning({type = "spell", spellId = 25181, color = 0, optionDefault = "CasterDps", legacyOption = "announce25181spell"})
	local warnShadowWeakness	= mod:Warning({type = "spell", spellId = 25183, color = 0, optionDefault = "CasterDps", legacyOption = "announce25183spell"})
	local warnCurseOfTongues	= mod:Warning({type = "spell", spellId = 25195, color = 1, optionDefault = "SpellCaster", legacyOption = "announce25195spell"})

	local timerCyclone			= mod:NewTargetTimer(10, 25189, nil, nil, nil, 3)
	local timerFireWeakness		= mod:NewBuffActiveTimer(45, 25177, nil, "CasterDps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerFrostWeakness	= mod:NewBuffActiveTimer(45, 25178, nil, "CasterDps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerNatureWeakness	= mod:NewBuffActiveTimer(45, 25180, nil, "CasterDps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerArcaneWeakness	= mod:NewBuffActiveTimer(45, 25181, nil, "CasterDps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerShadowWeakness	= mod:NewBuffActiveTimer(45, 25183, nil, "CasterDps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerCurseOfTongues	= mod:NewVarTimer("v21-43.7", 25195, nil, "RemoveCurse", nil, 3, nil, DBM_COMMON_L.CURSE_ICON)

	function mod:OnCombatStart()
		timerCurseOfTongues:Start("v17.8-50.2")
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(25195) then
			warnCurseOfTongues:Show()
			timerCurseOfTongues:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(25176) then
			warnSupreme:Show()
		elseif args:IsSpell(25189) then
			warnCyclone:Show(args.destName)
			timerCyclone:Start(args.destName)
		elseif args:IsSpell(25177) then
			warnFireWeakness:Show()
			timerFireWeakness:Start()
		elseif args:IsSpell(25178) then
			warnFrostWeakness:Show()
			timerFrostWeakness:Start()
		elseif args:IsSpell(25180) then
			warnNatureWeakness:Show()
			timerNatureWeakness:Start()
		elseif args:IsSpell(25181) then
			warnArcaneWeakness:Show()
			timerArcaneWeakness:Start()
		elseif args:IsSpell(25183) then
			warnShadowWeakness:Show()
			timerShadowWeakness:Start()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(25189) then
			timerCyclone:Stop(args.destName)
		end
	end
end
