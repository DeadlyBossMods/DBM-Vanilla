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
local mod	= DBM:NewMod("Gehennas", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(DBM:IsSeasonal("SeasonOfDiscovery") and 228431 or 12259)--, 11661
mod:SetEncounterID(665)
mod:SetModelID(13030)
mod:SetHotfixNoticeRev(20240724000000)
mod:SetZone(409)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:AddAuraSoundOption(19717, true, 19717, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 19716 19717 461232",
		"SPELL_SUMMON 365100",
		"SPELL_AURA_APPLIED 20277",
		"UNIT_DIED"
	)

	--[[
	(ability.id = 19716 or ability.id = 19717 or ability.id = 461232) and type = "cast"
	 or ability.id = 365100 and type = "summon"
	--]]
	--Regular Warnings
	local warnCurse			= mod:Warning({type = "spell", spellId = 19716, color = 2, optionDefault = "RemoveCurse|Healer", legacyOption = "announce19716spell"})
	local warnRainFire		= mod:Warning({type = "spell", spellId = 19717, color = 1, optionDefault = false, legacyOption = "announce19717spell"})
	local warnFist			= mod:Warning({type = "target", spellId = 20277, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce20277target2"})
	local warnGuardDied		= mod:Warning({type = "text", text = "WarnGuardDied", color = 0, icon = "132093"})

	--Special Warnings
	local warnGTFO		= mod:Warning({type = "gtfo", spellId = 19717, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn19717gtfo"})

	local timerCurseCD		= mod:NewVarTimer("v25.9-35.6", 19716, nil, "RemoveCurse|Healer", nil, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.CURSE_ICON)
	local timerRoF			= mod:NewCDTimer(4.8, 19717, nil, false, nil, 3)
	--local timerFist		= mod:NewBuffActiveTimer(4, 20277, nil, false, 2, 3)

	local guardsGuidCheck = {}

	mod.vb.guardsRemaining = 2
	mod.vb.guardsTotal = 2

	function mod:OnCombatStart()
		self.vb.guardsTotal = DBM:IsSeasonal("SeasonOfDiscovery") and 4 or 2
		self.vb.guardsRemaining = self.vb.guardsTotal
		table.wipe(guardsGuidCheck)
		timerCurseCD:Start("v6.4-14.5")
		if self:IsEvent() or not self:IsTrivial() then
			self:RegisterShortTermEvents(
				"SPELL_PERIODIC_DAMAGE 19717",
				"SPELL_PERIODIC_MISSED 19717"
			)
		end
	end

	function mod:OnCombatEnd()
		table.wipe(guardsGuidCheck)
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(19716, 461232) and args:IsSrcTypeHostile() then
			warnCurse:Show()
			timerCurseCD:Start()
		--Classic Era and retail version (this ID on SoD fires on players getting hit by it for some reason, so we MUST ignore it)
		elseif args:IsSpell(19717) and args:IsSrcTypeHostile() and not DBM:IsSeasonal("SeasonOfDiscovery") then
			warnRainFire:Show()
			timerRoF:Start()
		end
	end

	function mod:SPELL_SUMMON(args)
		--Season of Mastery and Season of Discovery version
		if args.spellId == 365100 then
			warnRainFire:Show()
			timerRoF:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(20277) and args:IsDestTypePlayer() then
			warnFist:CombinedShow(0.3, args.destName)
		end
	end

	function mod:UNIT_DIED(args)
		local guid = args.destGUID
		local cid = self:GetCIDFromGUID(guid)
		if cid == 11661 or (DBM:IsSeasonal("SeasonOfDiscovery") and cid == 228833) then -- Flamewaker
			if not guardsGuidCheck[guid] then
				guardsGuidCheck[guid] = true
				self.vb.guardsRemaining = self.vb.guardsRemaining - 1
				warnGuardDied:Show(self.vb.guardsRemaining, self.vb.guardsTotal)
			end
		end
	end

	do
		local RainofFire = DBM:GetSpellName(19717)--Classic Note
		function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, destName, _, _, spellId, spellName)
			if (spellId == 19717 or spellName == RainofFire) and destGUID == UnitGUID("player") and self:AntiSpam() then
				warnGTFO:Show(spellName)
				warnGTFO:Play("watchfeet")
			end
		end
		mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
	end
end
