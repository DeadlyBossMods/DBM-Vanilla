local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local isWrath = DBM:IsWrath()
local catID
if isWrath then
	catID = 5
elseif isBCC or isClassic then
	catID = 6
else--retail or cataclysm classic and later
	catID = 4
end
local mod	= DBM:NewMod("Shazzrah", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(DBM:IsSeasonal("SeasonOfDiscovery") and 228434 or 12264)
mod:SetEncounterID(667)
mod:SetModelID(13032)
mod:SetHotfixNoticeRev(20240724000000)
mod:SetZone(409)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	if DBM:IsForever() then
		--Deaden can be spell stolen above vanilla/forever, and nameplate can't disambiguate hostile from friendly
		mod:AddAuraSoundOption(19714, "MagicDispeller", 19714, 1, 2, "dispelboss", 8, 0, nil, nil, "nameplate")
	end
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 460856",
		"SPELL_AURA_APPLIED 19714 460856",
		"SPELL_AURA_REMOVED 19714",
		"SPELL_CAST_SUCCESS 19713 19715 23138 461343"
	)

	--[[
	ability.id = 461343 and type = "begincast"
	or (ability.id = 19713 or ability.id = 19715 or ability.id = 23138 or ability.id = 19714) and type = "cast"
	--]]
	--Regular Warnings
	local warnCurse					= mod:Warning({type = "spell", spellId = 19713, color = 2, legacyOption = "announce19713spell"})
	local warnDeadenMagic			= mod:Warning({type = "target", spellId = 19714, color = 1, optionDefault = "CasterDps", optionVersion = 2, noFilter = true, legacyOption = "announce19714target2"})
	local warnCounterSpell			= mod:Warning({type = "spell", spellId = 19715, color = 2, optionDefault = "SpellCaster", optionVersion = 2, legacyOption = "announce19715spell2"})
	local warnGate					= mod:Warning({type = "spell", spellId = 23138, color = 1, legacyOption = "announce23138spell"})

	--Special Warnings
	local warnDeadenMagicDispel		= mod:Warning({type = "dispel", spellId = 19714, color = 1, special = true, optionDefault = "MagicDispeller", optionVersion = 2, voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn19714dispel2"})
	local warnGateTaunt				= mod:Warning({type = "taunt", spellId = 23138, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn23138taunt"})--aggro wipe, needs fresh taunt

	local timerCurseCD           	= mod:NewVarTimer("v21-26.4", 19713, nil, "RemoveCurse", nil, 2, nil, DBM_COMMON_L.CURSE_ICON)
	local timerDeadenMagic       	= mod:NewBuffActiveTimer(30, 19714, nil, "MagicDispeller", 3, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerCounterSpellCD    	= mod:NewVarTimer(DBM:IsSeasonal("SeasonOfDiscovery") and 9.6 or "v15.7-21.1", 19715, nil, "SpellCaster", nil, 2)
	local timerGateCD            	= mod:NewVarTimer(DBM:IsSeasonal("SeasonOfDiscovery") and 25.8 or "v42.1-48.6", 23138, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	local warnReflectMagic, warnReflectMagicDispel, timerReflectMagicCD
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		warnReflectMagic		= mod:Warning({type = "stopcast", spellId = 460856, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn460856cast"})
		warnReflectMagicDispel	= mod:Warning({type = "dispel", spellId = 460856, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn460856dispel2"})
		timerReflectMagicCD			= mod:NewCDTimer(22.6, 460856, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	end

	function mod:OnCombatStart()
		timerCurseCD:Start("v6.1-13")
		timerCounterSpellCD:Start("v8.1-14.5")
		if DBM:IsSeasonal("SeasonOfDiscovery") then
			timerReflectMagicCD:Start(16.1)
			timerGateCD:Start(22.6)--22.6-?
		else
			timerGateCD:Start("v30.3-34.1")
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(460856) then
			warnReflectMagic:Show()
			warnReflectMagic:Play("stopcast")
			timerReflectMagicCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(19714) and not args:IsDestTypePlayer() then
			if (warnDeadenMagicDispel.option and self.Options[warnDeadenMagicDispel.option]) then
				warnDeadenMagicDispel:Show(args.destName)
				warnDeadenMagicDispel:Play("dispelboss")
			else
				warnDeadenMagic:Show(args.destName)
			end
			timerDeadenMagic:Start()
		elseif args:IsSpell(460856) and not args:IsDestTypePlayer() then
			if (warnDeadenMagicDispel.option and self.Options[warnDeadenMagicDispel.option]) then
				warnReflectMagicDispel:Show(args.destName)
				warnReflectMagicDispel:Play("dispelboss")
			end
			timerDeadenMagic:Start()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(19714) then
			timerDeadenMagic:Stop()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(19713, 461343) then
			warnCurse:Show()
			timerCurseCD:Start()
		elseif args:IsSpell(19715) then
			warnCounterSpell:Show()
			timerCounterSpellCD:Start()
		elseif args:IsSpell(23138) then
			if (warnGateTaunt.option and self.Options[warnGateTaunt.option]) then
				warnGateTaunt:Show(args.sourceName)
				warnGateTaunt:Play("tauntboss")
			else
				warnGate:Show()
			end
			timerGateCD:Start()
		end
	end
end
