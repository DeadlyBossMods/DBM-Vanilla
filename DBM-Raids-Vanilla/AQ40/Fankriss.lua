local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 2
else--retail or wrath classic and later
	catID = 1
end
local mod	= DBM:NewMod("Fankriss", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15510)
mod:SetEncounterID(712)
mod:SetModelID(15743)
mod:SetMinSyncRevision(20260609000000) -- 2026, June 9th
mod:SetZone(531)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_SUMMON 518 25832 25831",
		"UNIT_SPELLCAST_SUCCEEDED"
	)

	--Regular Warnings
	local warnEntangle			= mod:Warning({type = "target", spellId = 720, color = 1, noFilter = true, legacyOption = "announce720target"})
	local warnWound				= mod:Warning({type = "stack", spellId = 25646, color = 2, optionDefault = "Tank", optionVersion = 2, legacyOption = "announce25646stack2"})
	local warnWorm				= mod:Warning({type = "spell", spellId = 25831, color = 2, icon = "133973", legacyOption = "announce25831spell"}) -- Using the icon added in TBC for this spell since Era icon is default Samwise
	local warnSpawns			= mod:Warning({type = "spell", spellId = 26631, color = 2, icon = "132195", legacyOption = "announce26631spell"})

	--Special Warnings
	local warnWoundStack			= mod:Warning({type = "stackyou", spellId = 25646, color = 1, special = true, optionDefault = "Tank", stacks = 5, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn25646stack"})
	local warnWoundTaunt	= mod:Warning({type = "taunt", spellId = 25646, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn25646taunt"})
	local warnSpawnsAdds		= mod:Warning({type = "adds", spellId = 26631, color = 2, special = true, optionDefault = "Dps", voiceVersion = 2, iconOverride = "132195", voice = "killmob", legacyOption = "SpecWarn26631adds"})

	local timerWound			= mod:NewTargetTimer(20, 25646, nil, "Tank", 2, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerEntangle			= mod:NewTargetTimer(8, 720, nil, nil, nil, 3)

	function mod:OnCombatStart()
		if not self:IsTrivial() then
			self:RegisterShortTermEvents(
				"SPELL_AURA_APPLIED 720 731 1121 25646",
				"SPELL_AURA_APPLIED_DOSE 25646",
				"SPELL_AURA_REMOVED 720 731 1121 25646"
			)
		end
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(720, 731, 1121) then
			warnEntangle:Show(args.destName)
			timerEntangle:Start(args.destName)
		elseif args:IsSpell(25646) then
			local amount = args.amount or 1
			timerWound:Show(args.destName)
			if amount >= 5 then
				if args:IsPlayer() then
					warnWoundStack:Show(amount)
					warnWoundStack:Play("stackhigh")
				elseif not DBM:UnitDebuff("player", args.spellName) and not UnitIsDeadOrGhost("player") then
					warnWoundTaunt:Show(args.destName)
					warnWoundTaunt:Play("tauntboss")
				else
					warnWound:Show(args.destName, amount)
				end
			else
				warnWound:Show(args.destName, amount)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(25646) then
			timerWound:Stop(args.destName)
		elseif args:IsSpell(720, 731, 1121) then
			timerEntangle:Stop(args.destName)
		end
	end

	function mod:SPELL_SUMMON(args)
		if args:IsSpell(518, 25832, 25831) and self:AntiSpam(3, "SummonWorm") then
			warnWorm:Show()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 26630 or spellId == 26631 or spellId == 26632 then
			self:SendSync("Spawns")
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "Spawns" then
			if (warnSpawnsAdds.option and self.Options[warnSpawnsAdds.option]) then
				warnSpawnsAdds:Show()
				warnSpawnsAdds:Play("killmob")
			else
				warnSpawns:Show()
			end
		end
	end
end
