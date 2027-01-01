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
local mod	= DBM:NewMod("Jeklik", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(14517)
mod:SetEncounterID(785)
mod:SetModelID(15219)
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 23954",
		"SPELL_CAST_SUCCESS 23918 22884",
		"SPELL_AURA_APPLIED 23952",
		"SPELL_AURA_REMOVED 23952"
	)

	--Regular Warnings
	local warnSonicBurst	= mod:Warning({type = "spell", spellId = 23918, color = 2, legacyOption = "announce23918spell"})
	local warnScream		= mod:Warning({type = "spell", spellId = 22884, color = 2, legacyOption = "announce22884spell"})
	local warnPain			= mod:Warning({type = "target", spellId = 23952, color = 1, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce23952target"})

	--Special Warnings
	local warnHeal		= mod:Warning({type = "interrupt", spellId = 23954, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn23954interrupt"})

	local timerSonicBurst	= mod:NewBuffFadesTimer(10, 23918, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerScream		= mod:NewBuffFadesTimer(4, 22884, nil, nil, nil, 3)
	local timerPain			= mod:NewTargetTimer(18, 23952, nil, "RemoveMagic", nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerHealCD		= mod:NewNextTimer(20, 23954, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(23954) and args:IsSrcTypeHostile() then
			timerHealCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHeal:Show(args.sourceName)
				warnHeal:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(23918) then
			timerSonicBurst:Start()
			warnSonicBurst:Show()
		elseif args:IsSpell(22884) and args:IsSrcTypeHostile() then
			timerScream:Start()
			warnScream:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(23952) and args:IsDestTypePlayer() then
			timerPain:Start(args.destName)
			warnPain:Show(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(23952) and args:IsDestTypePlayer() then
			timerPain:Stop(args.destName)
		end
	end
end
