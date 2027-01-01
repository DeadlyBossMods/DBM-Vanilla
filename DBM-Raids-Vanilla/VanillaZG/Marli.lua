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
local mod	= DBM:NewMod("Marli", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(14510)
mod:SetEncounterID(786)
mod:SetModelID(15220)
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 24111 24300 24109",
		"SPELL_AURA_REMOVED 24111 24300",
		"SPELL_CAST_SUCCESS 24083 24099"
	)

	--TODO, enlarge dispel warning valid?
	--Regular Warnings
	local warnSpiders		= mod:Warning({type = "spell", spellId = 24083, color = 1, legacyOption = "announce24083spell"})
	local warnPoisonVolley 	= mod:Warning({type = "spell", spellId = 24099, color = 1, optionDefault = "RemovePoison", legacyOption = "announce24099spell"})
	local warnDrain			= mod:Warning({type = "target", spellId = 24300, color = 1, optionDefault = "RemoveMagic|Healer", noFilter = true, legacyOption = "announce24300target"})
	local warnCorrosive		= mod:Warning({type = "target", spellId = 24111, color = 1, optionDefault = "RemovePoison", noFilter = true, legacyOption = "announce24111target"})
	local warnEnlarge		= mod:Warning({type = "target", spellId = 24109, color = 2, noFilter = true, legacyOption = "announce24109target"})

	--Special Warnings
	local warnEnlargeDispel	= mod:Warning({type = "dispel", spellId = 24109, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn24109dispel"})

	local timerDrain		= mod:NewTargetTimer(7, 24300, nil, "RemoveMagic|Healer", nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerCorrosive	= mod:NewTargetTimer(30, 24111, nil, "RemovePoison", nil, 5, nil, DBM_COMMON_L.POISON_ICON)

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(24111) then
			warnCorrosive:Show(args.destName)
			timerCorrosive:Start(args.destName)
		elseif args:IsSpell(24300) and args:IsDestTypePlayer() then
			warnDrain:Show(args.destName)
			timerDrain:Start(args.destName)
		elseif args:IsSpell(24109) then
			if (warnEnlargeDispel.option and self.Options[warnEnlargeDispel.option]) then
				warnEnlargeDispel:Show(args.destName)
				warnEnlargeDispel:Play("dispelboss")
			else
				warnEnlarge:Show(args.destName)
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(24111) then
			timerCorrosive:Stop(args.destName)
		elseif args:IsSpell(24300) and args:IsDestTypePlayer() then
			timerDrain:Stop(args.destName)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(24083) then
			warnSpiders:Show()
		elseif args:IsSpell(24099) then
			warnPoisonVolley:Show()
		end
	end
end
