local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 3
else--retail or wrath classic and later
	catID = 2
end
local mod	= DBM:NewMod("Ayamiss", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetMinSyncRevision(20260522000000) -- 2026, May 22nd
mod:SetCreatureID(15369)
mod:SetEncounterID(722)
mod:SetModelID(15431)
mod:SetZone(509)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 25725",
		"SPELL_AURA_REMOVED 25725"
	)
	local warnPhase 		= mod:Warning({type = "stagechange", spellId = 0, color = 1, voiceVersion = 2, legacyOption = "announce0stagechange"})
	local warnParalyze		= mod:Warning({type = "target", spellId = 25725, color = 2, legacyOption = "announce25725target"})
	local warnPhase2Soon	= mod:Warning({type = "prestage", spellId = 2, color = 1, legacyOption = "announce2prestage"})

	local timerParalyze		= mod:NewTargetTimer(10, 25725, nil, nil, nil, 3)

	function mod:OnCombatStart()
		self:SetStage(1)
		warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(1))
		self:RegisterShortTermEvents(
			"UNIT_HEALTH"
		)
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(25725) then
			warnParalyze:Show(args.destName)
			timerParalyze:Start(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(25725) then
			timerParalyze:Stop(args.destName)
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetStage(1) and self:GetUnitCreatureId(uId) == 15369 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.75 then
			self:SendSync("Phase", 1.5)
		elseif self:GetStage(1.5) and self:GetUnitCreatureId(uId) == 15369 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.70 then
			self:SendSync("Phase", 2)
			self:UnregisterShortTermEvents()
		end
	end

	function mod:OnSync(msg, arg)
		if not self:IsInCombat() then return end
		if msg == "Phase" then
			local phase = tonumber(arg)
			if not phase then return end
			if self:GetStage(phase, 1) then
				self:SetStage(phase)
				if phase % 1 == 0 then
					warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(phase))
				end
				if phase == 1.5 then
					warnPhase2Soon:Show()
				end
			end
		end
	end
end
