local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 2
else--retail or wrath classic and later
	catID = 1
end
local mod	= DBM:NewMod("Sartura", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetMinSyncRevision(20260522000000) -- 2026, May 22nd
mod:SetCreatureID(15516)
mod:SetEncounterID(711)
mod:SetModelID(15583)
mod:SetZone(531)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 26083 8269",
		"UNIT_DIED"
	)

	mod:NewGtfo{spell = 26084, spellAura = false, spellPeriodicDamage = false}

	--Add sundering cleave?
	--Regular Warnings
	local warnEnrageSoon	= mod:Warning({type = "soon", spellId = 8269, color = 1, legacyOption = "announce8269soon"})
	local warnEnrage		= mod:Warning({type = "spell", spellId = 8269, color = 3, legacyOption = "announce8269spell"})
	local warnWhirlwind		= mod:Warning({type = "spell", spellId = 26083, color = 2, legacyOption = "announce26083spell"})
	local warnGuardDied		= mod:Warning({type = "text", text = "WarnGuardDied", color = 0, icon = "133572"})

	--Special Warnings
	local warnWhirlwindRun	= mod:Warning({type = "run", spellId = 26083, color = 4, special = true, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn26083run2"})
	local addsGuidCheck = {}

	mod.vb.prewarn_enrage = false
	mod.vb.guardsRemaining = 3

	function mod:OnCombatStart()
		table.wipe(addsGuidCheck)
		self.vb.guardsRemaining = 3
		self.vb.prewarn_enrage = false
		self:RegisterShortTermEvents(
			"UNIT_HEALTH"
		)
	end

	function mod:OnCombatEnd()
		table.wipe(addsGuidCheck)
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(26083) and args:IsSrcTypeHostile() and self:AntiSpam(4, 1) then
			if self:CheckInterruptFilter(args.sourceGUID, true) and warnWhirlwindRun.option and self.Options[warnWhirlwindRun.option] then
				warnWhirlwindRun:Show()
				warnWhirlwindRun:Play("justrun")
			else
				warnWhirlwind:Show()
			end
		elseif args:IsSpell(8269) and args:IsSrcTypeHostile() then
			warnEnrage:Show()
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetUnitCreatureId(uId) == 15516 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.35 then
			self:SendSync("EnrageSoon")
			self:UnregisterShortTermEvents()
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "EnrageSoon" and not self.vb.prewarn_enrage then
			self.vb.prewarn_enrage = true
			warnEnrageSoon:Show()
		end
	end

	function mod:UNIT_DIED(args)
	    local guid = args.destGUID
	    local cid = self:GetCIDFromGUID(guid)

	    if cid == 15984 then -- Sartura's Royal Guard
	        if not addsGuidCheck[guid] then
	            addsGuidCheck[guid] = true
	            self.vb.guardsRemaining = self.vb.guardsRemaining - 1
	            warnGuardDied:Show(self.vb.guardsRemaining, 3)
	        end
	    end
	end
end
