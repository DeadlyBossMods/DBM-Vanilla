if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("JammalanAndOgomSoD", "DBM-Raids-Vanilla", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(218721, 218718)--Jammal'an, Ogom
mod:SetEncounterID(2957)
mod:SetBossHPInfoToHighest()
--mod:SetUsedIcons(8)
mod:SetHotfixNoticeRev(20240405000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(109)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 437805 437868 437817 437995 437928 437921 437809 437927 437915 437951 437920",
		"SPELL_CAST_SUCCESS 437847 437930 437915 437884 437920",
		"SPELL_AURA_APPLIED 437809 437847 437927 437930",
		"UNIT_DIED",
		"SPELL_DAMAGE 437887", -- Consecration damage is a different spell ID than consecration cast
		"SPELL_MISSED 437887"
	)

	--[[
	(ability.id = 437995 or ability.id = 437805 or ability.id = 437809 or ability.id = 437868 or ability.id = 437817 or ability.id = 437928 or ability.id = 437927 or ability.id = 437921) and type = "begincast"
	 or (ability.id = 437847 or ability.id = 437930) and type = "cast"
	 or (target.id = 218721 or target.id = 218718) and type = "death"
	--]]
	--Regular Warnings
	local warnPhase2					= mod:Warning({type = "stage", spellId = 2, color = 1, voiceVersion = 2, legacyOption = "announce2stage"})
	local warnHolyFire					= mod:Warning({type = "target", spellId = 437809, color = 1, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce437809target"})
	local warnMortalLash				= mod:Warning({type = "target", spellId = 437847, color = 1, optionDefault = "Healer|Tank", noFilter = true, legacyOption = "announce437847target"})
	local warnAgonizingWeakness			= mod:Warning({type = "spell", spellId = 437868, color = 2, legacyOption = "announce437868spell"})
	local warnShadowSermonPain			= mod:Warning({type = "target", spellId = 437927, color = 1, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce437927target"})
	local warnPowerWordShield			= mod:Warning({type = "target", spellId = 437930, color = 1, noFilter = true, legacyOption = "announce437930target"})
	local warnHammersOfJustice			= mod:Warning({type = "cast", spellId = 437915, color = 2, castTime = 4, legacyOption = "announce437915cast"})
	local warnConsecration				= mod:Warning({type = "spell", spellId = 437884, color = 2, legacyOption = "announce437884spell"})
	local warnDivineStorm				= mod:Warning({type = "cast", spellId = 437920, color = 2, castTime = 1.5, legacyOption = "announce437920cast"})

	--Special Warnings
	local warnSmite					= mod:Warning({type = "interrupt", spellId = 437805, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn437805interrupt"})
	local warnHolyNova				= mod:Warning({type = "dodge", spellId = 437817, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn437817dodge"})
	local warnPsychicScream			= mod:Warning({type = "spell", spellId = 437928, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn437928spell"})
	local warnMassPenance			= mod:Warning({type = "dodge", spellId = 437921, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn437921dodge"})
	local warnGTFO					= mod:Warning({type = "gtfo", spellId = 437884, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn437884gtfo"})
	local warnPowerWordShieldPurge	= mod:Warning({type = "dispel", spellId = 437930, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn437930dispel"})

	local timerHolyFireCD				= mod:NewCDTimer(13.3, 437809, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerHolyNovaCD				= mod:NewCDTimer(14.8, 437817, nil, nil, nil, 3)
	local timerMortalLashCD				= mod:NewCDTimer(25.4, 437847, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerAgonizingWeaknessCD		= mod:NewCDTimer(27.1, 437868, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerShadowSermonPainCD		= mod:NewCDTimer(20.7, 437927, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerPsychicScreamCD			= mod:NewCDTimer(43.7, 437928, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)--Can be delayed by other casts
	local timerMassPenanceCD			= mod:NewCDTimer(21, 437921, nil, nil, nil, 3)
	local timerPWSCD					= mod:NewCDTimer(14.7, 437930, nil, nil, nil, 5)--15.8-23 (lowest spell priority, so gets queued often)
	-- "Hammers of Justice-437915-npc:218718-000016C225 = pull:121.8, 35.5, 35.0"
	local timerHammersOfJustice			= mod:NewNextTimer(35.0, 437915, nil, nil, nil, 3)
	-- "Consecration-437884-npc:218718-000016C225 = pull:103.9, 16.2, 16.2, 15.8, 16.6, 16.2"
	local timerConsecration				= mod:NewCDTimer(15.8, 437884, nil, nil, nil, 3)
	-- "Divine Storm-437920-npc:218718-000016C225 = pull:106.9, 32.7, 32.4"
	local timerDivineStorm				= mod:NewCDTimer(32.4, 437920, nil, nil, nil, 3)

	-- There is some correlation between Divine Storm and Consecration, we could maybe use it to update the timer
	--[[
	"<304.22 20:20:12> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437884#Consecration#nil#nil",
	"<308.64 20:20:16> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437920#Divine Storm#nil#nil", +4.4
	"<336.58 20:20:44> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437884#Consecration#nil#nil",
	"<341.32 20:20:49> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437920#Divine Storm#nil#nil", +4.7
	"<368.93 20:21:16> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437884#Consecration#nil#nil",
	"<373.67 20:21:21> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437920#Divine Storm#nil#nil", +4.7
	]]

	function mod:OnCombatStart(delay)
		self:SetStage(1)
		timerHolyFireCD:Start(7.5-delay)
		timerMortalLashCD:Start(6-delay)
		timerHolyNovaCD:Start(8-delay)
		timerAgonizingWeaknessCD:Start(12.5-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(437805) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnSmite:Show(args.sourceName)
				warnSmite:Play("kickcast")
			end
		elseif args:IsSpell(437868) then
			warnAgonizingWeakness:Show()
			timerAgonizingWeaknessCD:Start()
		elseif args:IsSpell(437817) then
			warnHolyNova:Show()
			warnHolyNova:Play("watchstep")
			timerHolyNovaCD:Start()
		elseif args:IsSpell(437995, 437951) then -- "Draining..."" or "Eating...""
			self:SetStage(2)
			warnPhase2:Show()
			warnPhase2:Play("ptwo")
			--Stop stage 1 timers
			timerHolyFireCD:Stop()
			timerMortalLashCD:Stop()
			timerHolyNovaCD:Stop()
			timerAgonizingWeaknessCD:Stop()
			if args:IsSpell(437995) then -- Jammal'an casting
				timerShadowSermonPainCD:Start(15.7)
				timerHolyNovaCD:Start(17.7)--17.7-19.4
				timerPsychicScreamCD:Start(22.6)
				timerPWSCD:Start(25.4)
				timerMassPenanceCD:Start(28.7)
			elseif args:IsSpell(437951) then -- Ogom casting
				-- "<291.25 20:19:59> [CLEU] SPELL_CAST_START#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437951#Eating...#nil#nil",
				-- "<322.06 20:20:29> [CLEU] SPELL_CAST_START#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437915#Hammers of Justice#nil#nil",
				-- "<326.06 20:20:33> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437915#Hammers of Justice#nil#nil",
				timerHammersOfJustice:Start() -- TODO: was it co-incidence that this was pretty much exactly the usual delay?
				-- "<304.22 20:20:12> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437884#Consecration#nil#nil",
				timerConsecration:Start(13) -- TODO: is this accurate? just based on one log
				-- "<308.64 20:20:16> [CLEU] SPELL_CAST_SUCCESS#Creature-0-5209-109-15379-218718-000016C225#Ogom the Wretched##nil#437920#Divine Storm#nil#nil"
				timerDivineStorm:Start(17.4) -- Seems to be correlated to Consecration in general
			end
		elseif args:IsSpell(437928) then
			warnPsychicScream:Show()
			warnPsychicScream:Play("fearsoon")
			timerPsychicScreamCD:Start()
		elseif args:IsSpell(437921) then
			warnMassPenance:Show()
			warnMassPenance:Play("watchstep")
			timerMassPenanceCD:Start()
		elseif args:IsSpell(437809) then
			timerHolyFireCD:Start()
		elseif args:IsSpell(437927) then
			timerShadowSermonPainCD:Start()
		elseif args:IsSpell(437915) then
			warnHammersOfJustice:Show()
			timerHammersOfJustice:Update(31, 35)
		elseif args:IsSpell(437920) then
			warnDivineStorm:Show()
			timerDivineStorm:Update(32.4 - 1.5, 32.4)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(437847) then
			timerMortalLashCD:Start()
		elseif args:IsSpell(437930) then
			timerPWSCD:Start()
		elseif args:IsSpell(437915) then
			timerHammersOfJustice:Start()
		elseif args:IsSpell(437884) then
			timerConsecration:Start()
			warnConsecration:Show()
		elseif args:IsSpell(437920) then
			timerDivineStorm:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 437809 then
			warnHolyFire:PreciseShow(5, args.destName)
		elseif args.spellId == 437847 then
			warnMortalLash:Show(args.destName)
		elseif args.spellId == 437927 then
			warnShadowSermonPain:PreciseShow(10, args.destName)
		elseif args.spellId == 437930 then
			if not self.Options[warnPowerWordShieldPurge.option] then
				warnPowerWordShield:Show(args.destName)
			end
			warnPowerWordShieldPurge:Show(args.destName)
			warnPowerWordShieldPurge:Play("dispelboss")
		end
	end

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 218718 then
			timerMortalLashCD:Stop()
			timerAgonizingWeaknessCD:Stop()
		elseif cid == 218721 then
			timerHolyFireCD:Stop()
			timerHolyNovaCD:Stop()
		end
	end

	function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 437887 and destGUID == UnitGUID("player") and self:AntiSpam(4, 1) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_MISSED = mod.SPELL_DAMAGE
end
