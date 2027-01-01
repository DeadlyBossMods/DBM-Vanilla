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
local mod	= DBM:NewMod("Sulfuron", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(DBM:IsSeasonal("SeasonOfDiscovery") and 228436 or 12098)--, 11662
mod:SetEncounterID(669)
mod:SetModelID(13030)
mod:SetHotfixNoticeRev(20240724000000)
mod:SetZone(409)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 19779 19780 19776 20294 461103",
		"SPELL_PERIODIC_DAMAGE 461103",
		"SPELL_PERIODIC_MISSED 461103",
		"SPELL_AURA_REMOVED 19779",
		"SPELL_CAST_START 19775",
		"SPELL_INTERRUPT",
		"UNIT_DIED"
	)

	--Regular Warnings
	local warnShadowPain	= mod:Warning({type = "target", spellId = 19776, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce19776target2"})
	local warnInspire		= mod:Warning({type = "target", spellId = 19779, color = 1, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce19779target"})
	local warnHandRagnaros	= mod:Warning({type = "target", spellId = 19780, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce19780target2"})
	local warnImmolate		= mod:Warning({type = "target", spellId = 20294, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce20294target2"})
	local warnGuardDied		= mod:Warning({type = "text", text = "WarnGuardDied", color = 0, icon = "626004"})

	--Special Warnings
	local warnHeal		= mod:Warning({type = "interrupt", spellId = 19775, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn19775interrupt"})

	local timerHeal			= mod:NewCastNPTimer(2, 19775, nil, "HasInterrupt", 2, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerInspire		= mod:NewTargetTimer(10, 19779, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.HEALER_ICON)

	local warnGTFO
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		warnGTFO		= mod:Warning({type = "gtfo", spellId = 461103, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn461103gtfo"})
	end

	mod.vb.guardsRemaining = 4
	local guardsGuidCheck = {}

	function mod:OnCombatStart()
		self.vb.guardsRemaining = 4
		table.wipe(guardsGuidCheck)
	end

	function mod:OnCombatEnd()
		table.wipe(guardsGuidCheck)
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(19779) then
			warnInspire:Show(args.destName)
			timerInspire:Start(args.destName)
		elseif args:IsSpell(19780) and args:IsDestTypePlayer() then
			warnHandRagnaros:CombinedShow(0.3, args.destName)
		elseif args:IsSpell(19776) and args:IsDestTypePlayer() then
			warnShadowPain:CombinedShow(0.3, args.destName)
		elseif args:IsSpell(20294) and args:IsDestTypePlayer() then
			warnImmolate:CombinedShow(0.3, args.destName)
		elseif args:IsSpell(461103) and args:IsPlayer() and self:AntiSpam(3, "gtfo") and warnGTFO then
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 461103 and destGUID == UnitGUID("player") and self:AntiSpam(3, "gtfo") and warnGTFO then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(19779) then
			timerInspire:Stop(args.destName)
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(19775) and args:IsSrcTypeHostile() then--Only show warning/timer for your own target.
			timerHeal:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHeal:Show(args.sourceName)
				warnHeal:Play("kickcast")
			end
		end
	end

	function mod:SPELL_INTERRUPT(args)
		if type(args.extraSpellId) ~= "number" then return end
		if args.extraSpellId == 19775 then
			timerHeal:Stop(args.destGUID)
		end
	end

	function mod:UNIT_DIED(args)
		local guid = args.destGUID
		local cid = self:GetCIDFromGUID(guid)
		if cid == 11662 or (DBM:IsSeasonal("SeasonOfDiscovery") and cid == 228838) then -- Flamewaker Priest
			if not guardsGuidCheck[guid] then
				guardsGuidCheck[guid] = true
				self.vb.guardsRemaining = self.vb.guardsRemaining - 1
				warnGuardDied:Show(self.vb.guardsRemaining, 4)
			end
		end
	end
end
