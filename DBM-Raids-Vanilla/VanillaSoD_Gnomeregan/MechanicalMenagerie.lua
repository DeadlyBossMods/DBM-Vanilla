if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("MechanicalMenagerieSoD", "DBM-Raids-Vanilla", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(218245, 218244, 218243, 218242)--https://www.wowhead.com/classic/npc=218344/explosive-egg
mod:SetEncounterID(2935)
mod:SetBossHPInfoToHighest()
mod:SetHotfixNoticeRev(20240209000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(90)

--[[
STX-37/CN 218245 (Chicken)
STX-25/NB 218244 (Squirrel)
STX-13/LL 218243 (sheep)
STX-04/BD 218242 (whelp)
--]]

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 436692 440073 436833 436836 436824 436816 436695",
		"SPELL_CAST_SUCCESS 436570",
		"SPELL_SUMMON 436692",
		"SPELL_AURA_APPLIED 436837 436828 436825 436741",
	--	"SPELL_AURA_APPLIED_DOSE",
		"SPELL_AURA_REMOVED 436825"
	)

	--NOTE: All 4 must die within 20 seconds due to Self Repair
	--NOTE: Cluck is 50% attack speed to all, maybe normalize text for it?
	--NOTE: Overload is damage bonus to targets, also maybe normalize text?
	--TODO: add https://www.wowhead.com/classic/spell=436691/peck ? seems like just standard tank damage attack
	--TODO: 2 person or 3 person interrupt rotation, if count is added to it. Or maybe a dropdown to choose which?
	--[[
	(ability.id = 436692 or ability.id = 440073 or ability.id = 436833 or ability.id = 436836 or ability.id = 436824 or ability.id = 436816 or ability.id = 436695) and type = "begincast"
	 or (ability.id = 436828 or ability.id = 436570) and type = "cast"
	--]]
	DBM:RegisterAltSpellName(436816, 18351)--Sprocketfire Breath -> Breath
	DBM:RegisterAltSpellName(436825, 27564)--Frayed Wiring -> Reflection

	mod:AddInfoFrameOption()

	--General
	local warnSelfRepair				= mod:Warning({type = "spell", spellId = 440073, color = 3, special = true, legacyOption = "SpecWarn440073spell"})

	local timerSelfRepair				= mod:NewCastSourceTimer(20, 440073, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	--STX-37/CN
	--Regular Warnings
	--local warnCorrosion				= mod:Warning({type = "stack", spellId = 427625, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce427625stack"})
	local warnCluck						= mod:Warning({type = "spell", spellId = 436570, color = 2, legacyOption = "announce436570spell"})

	--Special Warnings
	local warnExplosiveEgg			= mod:Warning({type = "switch", spellId = 436692, color = 1, special = true, optionDefault = "Ranged", voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn436692switch"})

	local timerExplosiveEggCD			= mod:NewCDTimer(21, 436692, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)--21-39 (pretty gross, but consistent min window)

	mod:AddSetIconOption("SetIconOnEgg", 436692, true, 5, {8})
	--STX-25/NB
	--Regular Warnings
	local warnWidgetFortress			= mod:Warning({type = "cast", spellId = 436836, color = 3, legacyOption = "announce436836cast"})

	--Special Warnings
	local warnWidgetVolley			= mod:Warning({type = "interrupt", spellId = 436833, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn436833interrupt"})
	local warnWidgetFortressMove		= mod:Warning({type = "move", spellId = 436836, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn436836move"})
	--local yellDepthCharge				= mod:NewYell(404806)

	--local timerWidgetFortressCD		= mod:NewCDTimer(6.5, 436836, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--50-89 so no timer for now
	-- STX-13/LL
	--Regular Warnings
	local warnBinaryBleat				= mod:Warning({type = "target", spellId = 436828, color = 2, optionDefault = false, noFilter = true, legacyOption = "announce436828target"})--off by default optioanl announce for anyone who gets silenced for 10 seconds. ALso, no timer since 11-21 variation
	local warnFrayedOver				= mod:Warning({type = "fades", spellId = 436825, color = 0, legacyOption = "announce436825fades"})

	--Special Warnings
	local warnFrayedWiring			= mod:Warning({type = "reflect", spellId = 436825, color = 1, special = true, voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn436825reflect"})--Short name "Reflection"

	mod:AddNamePlateOption("NPAuraOnFrayed", 436825)
	--STX-04/BD
	--Regular Warnings
	local warnOverheat						= mod:Warning({type = "cast", spellId = 436741, color = 0, castTime = 3, legacyOption = "announce436741cast"})

	--Special Warnings
	local warnSprocketfireBreath		= mod:Warning({type = "spell", spellId = 436816, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn436816spell"})--Short name "Breath"

	local timerOverheat						= mod:NewBuffActiveTimer(15, 436741, nil, nil, nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerSprocketfireBreathCD			= mod:NewCDTimer(21, 436816, nil, nil, nil, 3)--21-26, first timer that's not too radically variable and we can include

	local bossRenames = {
		[218245] = L.Chicken,
		[218244] = L.Squirrel,
		[218243] = L.Sheep,
		[218242] = L.Whelp
	}

	function mod:OnCombatStart(delay)
	--	timerWidgetFortressCD:Start(1)
		timerSprocketfireBreathCD:Start(13)--13-23 (gross)
	--	timerExplosiveEggCD:Start(3.2)--3.2-31, yeah, nope
		if self.Options.NPAuraOnFrayed then
			DBM:FireEvent("BossMod_EnableHostileNameplates")
		end
		if self.Options.InfoFrame then
			DBM.InfoFrame:Show(10, "bosshealth", bossRenames)
			self.bossHealthUpdateTime = 0.5
		end
	end

	function mod:OnCombatEnd()
		if self.Options.NPAuraOnFrayed then
			DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(436692) then
			warnExplosiveEgg:Show()
			warnExplosiveEgg:Play("targetchange")
			timerExplosiveEggCD:Start()
		elseif args:IsSpell(440073) then
			local cid = self:GetCIDFromGUID(args.sourceGUID)
			local bossName = bossRenames[cid] or args.sourceName
			timerSelfRepair:Start(20, bossName)
			if self:AntiSpam(10, 1) then
				warnSelfRepair:Show()
			end
			if cid == 218242 then--STX-04/BD
				--20 second channel, safe to assume any existing breath timer is delayed
				timerSprocketfireBreathCD:Stop()
			end
		elseif args:IsSpell(436833) then
	--		timerPetrifyCD:Start()
			local cid = self:GetCIDFromGUID(args.sourceGUID)
			local bossName = bossRenames[cid] or args.sourceName
			if self:CheckInterruptFilter(args.sourceGUID, false, true, true) then--Since it's council boss, target/focus filter is disabled for now.
				---@diagnostic disable-next-line: param-type-mismatch
				warnWidgetVolley:Show(bossName or args.sourceName)
				warnWidgetVolley:Play("kickcast")
			end
		elseif args:IsSpell(436836) then
			warnWidgetFortress:Show()
	--		timerWidgetFortressCD:Start()
		elseif args:IsSpell(436824) then
			local cid = self:GetCIDFromGUID(args.sourceGUID)
			local bossName = bossRenames[cid] or args.sourceName
			---@diagnostic disable-next-line: param-type-mismatch
			warnFrayedWiring:Show(bossName)
			warnFrayedWiring:Play("stopattack")
		elseif args:IsSpell(436816) then
			warnSprocketfireBreath:Show()
			warnSprocketfireBreath:Play("breathsoon")
			timerSprocketfireBreathCD:Start()
		elseif args:IsSpell(436695) then
			warnOverheat:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(436570) then
			warnCluck:Show()
		end
	end

	function mod:SPELL_SUMMON(args)
		local spellId = args.spellId
		if spellId == 436692 then
			if self.Options.SetIconOnEgg then
				self:ScanForMobs(args.destGUID, 2, 8, 1, nil, 12, "SetIconOnEgg")
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(436837) and self:AntiSpam(3, 2) then
			warnWidgetFortressMove:Show()
			warnWidgetFortressMove:Play("moveboss")
		elseif args:IsSpell(436828) then
			local cid = self:GetCIDFromGUID(args.destGUID)
			local bossName = bossRenames[cid] or args.destName
			warnBinaryBleat:CombinedShow(0.3, bossName)
		elseif args:IsSpell(436825) then
			if self.Options.NPAuraOnFrayed then
				DBM.Nameplate:Show(true, args.destGUID, 436825, nil, 15)
			end
		elseif args:IsSpell(436741) and self:AntiSpam(3, 3) then
			timerOverheat:Start()
		end
	end
	--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(436825) then
			if self:AntiSpam(3, 4) then
				warnFrayedOver:Show()
			end
			if self.Options.NPAuraOnFrayed then
				DBM.Nameplate:Hide(true, args.destGUID, 436825)
			end
		end
	end

	--[[
	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 411583 then--Replace Stand with Swim
			self:SendSync("PhaseChange")
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "PhaseChange" and self:AntiSpam(30, 2) then

		end
	end
	--]]
end
