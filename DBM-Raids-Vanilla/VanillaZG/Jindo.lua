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
local mod	= DBM:NewMod("Jindo", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(11380)
mod:SetEncounterID(792)
mod:SetModelID(11311)
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 24306 17172 24261",
		"SPELL_AURA_REMOVED 17172 24306",
		"SPELL_CAST_SUCCESS 24466",
		"SPELL_SUMMON 24309 24262"
	)

	--Regular Warnings
	local warnDelusion			= mod:Warning({type = "target", spellId = 24306, color = 1, optionDefault = "RemoveCurse", noFilter = true, legacyOption = "announce24306target"})
	local warnHex				= mod:Warning({type = "target", spellId = 17172, color = 1, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce17172target"})
	local warnBrainWash			= mod:Warning({type = "target", spellId = 24261, color = 3, noFilter = true, legacyOption = "announce24261target"})
	local warnBanish			= mod:Warning({type = "target", spellId = 24466, color = 1, noFilter = true, legacyOption = "announce24466target"})

	--Special Warnings
	local warnHealingWard	= mod:Warning({type = "switch", spellId = 24309, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn24309switch"})
	local warnBrainTotem	= mod:Warning({type = "switch", spellId = 24262, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn24262switch"})
	local warnDelusionTargetChange		= mod:Warning({type = "targetchange", spellId = 24306, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn24306targetchange"})

	local timerHex				= mod:NewTargetTimer(5, 17172, nil, "RemoveMagic", nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerDelusion			= mod:NewTargetTimer(20, 24306, nil, "RemoveCurse", nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerBrainTotemCD		= mod:NewVarTimer("v11.3-26.2", 24262, nil, "Dps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)

	function mod:OnCombatStart()
		timerBrainTotemCD:Start("v11.3-30.9")
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(24306) then
			timerDelusion:Start(args.destName)
			if args:IsPlayer() then
				warnDelusionTargetChange:Show(L.Ghosts)
				warnDelusionTargetChange:Play("targetchange")
			else
				warnDelusion:Show(args.destName)
			end
		elseif args:IsSpell(17172) and args:IsDestTypePlayer() then
			timerHex:Start(args.destName)
			warnHex:Show(args.destName)
		elseif args:IsSpell(24261) then
			warnBrainWash:Show(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(17172) and args:IsDestTypePlayer() then
			timerHex:Stop(args.destName)
		elseif args:IsSpell(24306) then
			timerDelusion:Stop(args.destName)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(24466) and args:IsSrcTypeHostile() then
			warnBanish:Show(args.destName)
		end
	end

	function mod:SPELL_SUMMON(args)
		if args:IsSpell(24309) and args:IsDestTypeHostile() then
			warnHealingWard:Show()
			warnHealingWard:Play("attacktotem")
		elseif args:IsSpell(24262) then
			warnBrainTotem:Show()
			warnBrainTotem:Play("attacktotem")
			timerBrainTotemCD:Start()
		end
	end
end
