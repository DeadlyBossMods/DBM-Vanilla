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
local mod	= DBM:NewMod("Geddon", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(DBM:IsSeasonal("SeasonOfDiscovery") and 228433 or 12056)
mod:SetEncounterID(668)
mod:SetModelID(12129)
mod:SetHotfixNoticeRev(20240730000000)
mod:SetZone(409)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:AddAuraSoundOption(20475, true, 20475, 1, 1, "bombyou", 12, 0)--TODO, add SoD spellids?
	mod:AddAuraSoundOption(19659, "ManaUser", 19659, 1, 1, "debuffyou", 17, 0)
	mod:AddAuraSoundOption(19695, "Melee", 19695, 1, 1, "bombyou", 2, 0, nil, nil, "nameplate") -- Iffy, needs testing. Scans nameplates for Inferno aura
else
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		mod:SetUsedIcons(8, 7, 6)
	else
		mod:SetUsedIcons(8)
	end
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 20475 19659 461090 461105 462402 465725",
		"SPELL_AURA_REMOVED 20475 19659 461090 461105 462402 465725",
		"SPELL_CAST_SUCCESS 19695 19659 20478 20475 461090 461105 462402 461110 461121 465725 461087"
	)

	-- 461090 461105 462402 seem to be bombs on SoD (only confirmed first one at heat level 1)

	--[[
	(ability.id = 19695 or ability.id = 19659 or ability.id = 20478 or ability.id = 461090 or ability.id = 461105 or ability.id = 462402 or ability.id = 461110 or ability.id = 461121) and type = "cast"
	--]]
	--Regular Warnings
	local warnIgnite		= mod:Warning({type = "spell", spellId = 19659, color = 2, optionDefault = "ManaUser", legacyOption = "announce19659spell"})
	local warnInferno		= mod:Warning({type = "spell", spellId = 19695, color = 2, legacyOption = "announce19695spell"})
	local warnBomb			= mod:Warning({type = "target", spellId = 20475, color = 3, noFilter = true, legacyOption = "announce20475target"})

	--Special Warnings
	local warnArma		= mod:Warning({type = "spell", spellId = 20478, color = 1, special = true, legacyOption = "SpecWarn20478spell"})
	local warnIgniteDispel	= mod:Warning({type = "dispel", spellId = 19659, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn19659dispel"})
	local warnInfernoRun	= mod:Warning({type = "run", spellId = 19695, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn19695run"})
	local warnBombYou		= mod:Warning({type = "you", spellId = 20475, color = 3, special = true, voiceVersion = 2, voice = "bombyou", legacyOption = "SpecWarn20475you"})
	local yellBomb			= mod:NewYell(20475)
	local yellBombFades		= mod:NewShortFadesYell(20475)

	local timerIgniteManaCD  = mod:NewVarTimer("v25.9-44", 19659, nil, "RemoveMagic", nil, 2)
	local timerInfernoCD     = mod:NewVarTimer("v21-37.2", 19695, nil, "Melee", nil, 2)
	local timerInferno       = mod:NewBuffActiveTimer(8, 19695, nil, "Melee|Healer", nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
	local timerBombCD        = mod:NewVarTimer("v11.3-30.1", 20475, nil, nil, nil, 3)
	local timerBomb          = mod:NewTargetTimer(8, 20475, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
	local timerArmageddon    = mod:NewCastTimer(8, 20478, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON, nil, nil, nil, nil, nil, nil, nil, true)

	mod:AddInfoFrameOption(19659, "RemoveMagic")

	local igniteTargets = {}
	-- Ignite Mana can debuff all classes, but only these are worth tracking for the info frame
	local relevantClasses = {
		PRIEST = true,
		MAGE = true,
		WARLOCK = true,
		PALADIN = true,
		SHAMAN = true,
		DRUID = true,
	}
	local function isIgniteRelevant(args)
		local uId = DBM:GetRaidUnitIdByGuid(args.destGUID)
		if uId then
			local class = mod:UnitClass(uId)
			return not class or relevantClasses[class] ~= nil
		end
		return true--Assume relevant if we can't look the target up (defaults to old behavior)
	end
	local updateIgniteFrame
	do
		local twipe = table.wipe
		local lines, sortedLines = {}, {}
		updateIgniteFrame = function()
			twipe(lines)
			twipe(sortedLines)
			for name in pairs(igniteTargets) do
				sortedLines[#sortedLines + 1] = name
				lines[name] = ""
			end
			return lines, sortedLines
		end
	end

	mod:AddSetIconOption("SetIconOnBombTarget", 20475, false, 0, {8, 7, 6}) -- up to 3 bombs on heat level 3 (TODO: confirm)

	local function shouldShowInfernoGtfo()
		if mod:IsTank() then
			return false
		end
		return mod:IsEvent() or not mod:IsTrivial()
	end

	-- Inferno
	mod:NewGtfo{
		spell = "19698 461088",
		spellAura = "364838 461111",
		spellPeriodicDamage = false,
		filter = shouldShowInfernoGtfo
	}

	-- Bomb residue in SoD
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		mod:NewGtfo{
			spell = 461103,
			spellDamage = false,
		}
	end

	function mod:OnCombatStart()
		table.wipe(igniteTargets)
		timerIgniteManaCD:Start("v6.3-27.5")
		timerInfernoCD:Start("v11.3-33.4")
		timerBombCD:Start("v11.3-30.7")
	end

	function mod:OnCombatEnd()
		table.wipe(igniteTargets)
		if DBM:UnitDebuff("player", 20475) then
			warnBombYou:Show()
			warnBombYou:Play("bombyou")
			yellBomb:Yell()
		end
	end

	local function UpdateIgniteFrame()
		if not mod.Options.InfoFrame then return end
		if next(igniteTargets) then
			if not DBM.InfoFrame:IsShown() then
				DBM.InfoFrame:SetHeader(DBM:GetSpellInfo(19659))
				DBM.InfoFrame:Show(20, "function", updateIgniteFrame)
			else
				DBM.InfoFrame:UpdateTable(updateIgniteFrame)
			end
		else
			DBM.InfoFrame:Hide()
		end
	end

	local bombIcon = 8

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(20475, 461090, 461105, 462402, 465725) then
			timerBomb:Start(args.destName)
			if self.Options.SetIconOnBombTarget then
				self:SetIcon(args.destName, bombIcon)
				bombIcon = bombIcon - 1
			end
			if args:IsPlayer() then
				warnBombYou:Show()
				warnBombYou:Play("bombyou")
				if self:IsEvent() or not self:IsTrivial() then
					yellBomb:Yell()
					yellBombFades:Countdown(8)
				end
			end
			warnBomb:CombinedShow(0.1, args.destName)
		elseif args:IsSpell(19659) and args:IsDestTypePlayer() and isIgniteRelevant(args) then
			igniteTargets[args.destName] = true
			UpdateIgniteFrame()
			if (warnIgniteDispel.option and self.Options[warnIgniteDispel.option]) then
				warnIgniteDispel:CombinedShow(0.5, args.destName)
				warnIgniteDispel:ScheduleVoice(0.5, "dispelnow")
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(20475, 461090, 461105, 462402, 465725) then
			timerBomb:Stop(args.destName)
			if self.Options.SetIconOnBombTarget then
				self:SetIcon(args.destName, 0)
			end
			if args:IsPlayer() then
				yellBombFades:Cancel()
			end
		elseif args:IsSpell(19659) and args:IsDestTypePlayer() then
			igniteTargets[args.destName] = nil
			UpdateIgniteFrame()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(19695, 461110, 461087) then
			if self:IsEvent() or not self:IsTrivial() then
				warnInfernoRun:Show()
				warnInfernoRun:Play("aesoon")
			else
				warnInferno:Show()
			end
			timerInferno:Start()
			timerInfernoCD:Start()
		elseif args:IsSpell(19659) then
			if not (warnIgniteDispel.option and self.Options[warnIgniteDispel.option]) then
				warnIgnite:Show()
			end
			timerIgniteManaCD:Start()
		elseif args:IsSpell(20478, 461121) then
			warnArma:Show()
			timerArmageddon:Start(nil, args.sourceGUID)
		elseif args:IsSpell(20475, 461090, 461105, 462402, 465725) then
			bombIcon = 8
			timerBombCD:Start()
		end
	end
end
