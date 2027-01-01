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
local mod	= DBM:NewMod("Venoxis", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(14507)
mod:SetEncounterID(784)
mod:SetModelID(15217)
mod:SetHotfixNoticeRev(20200724000000)--2020, 7, 24
mod:SetMinSyncRevision(20260522000000) -- 2026, May 22nd
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 23861",
		"SPELL_AURA_APPLIED 23895 23860 23865",
		"SPELL_AURA_REMOVED 23895 23860",
		"UNIT_SPELLCAST_SUCCEEDED"
	)

	--Regular Warnings
	local warnSerpent		= mod:Warning({type = "target", spellId = 23865, color = 1, noFilter = true, legacyOption = "announce23865target"})
	local warnCloud			= mod:Warning({type = "spell", spellId = 23861, color = 1, legacyOption = "announce23861spell"})
	local warnRenew			= mod:Warning({type = "target", spellId = 23895, color = 2, optionDefault = "MagicDispeller", noFilter = true, legacyOption = "announce23895target"})
	local warnFire			= mod:Warning({type = "target", spellId = 23860, color = 1, optionDefault = "RemoveMagic|Healer", noFilter = true, legacyOption = "announce23860target"})
	local warnPhase2Soon	= mod:Warning({type = "prestage", spellId = 2, color = 1, legacyOption = "announce2prestage"})
	local warnPhase 		= mod:Warning({type = "stagechange", spellId = 0, color = 1, voiceVersion = 2, legacyOption = "announce0stagechange"})

	--Special Warnings
	local warnRenewDispel		= mod:Warning({type = "dispel", spellId = 23895, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn23895dispel"})

	local timerCloud		= mod:NewBuffActiveTimer(10, 23861, nil, nil, nil, 3)
	local timerRenew		= mod:NewTargetTimer(15, 23895, nil, "MagicDispeller", nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerFire			= mod:NewTargetTimer(8, 23860, nil, "RemoveMagic|Healer", nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)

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

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(23861) then
			warnCloud:Show()
			timerCloud:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(23895) and args:IsDestTypeHostile() then
			if (warnRenewDispel.option and self.Options[warnRenewDispel.option]) then
				warnRenewDispel:Show(args.destName)
				warnRenewDispel:Play("dispelboss")
			else
				warnRenew:Show(args.destName)
			end
			timerRenew:Start(args.destName)
		elseif args:IsSpell(23860) and args:IsDestTypePlayer() then
			warnFire:Show(args.destName)
			timerFire:Start(args.destName)
		elseif args:IsSpell(23865) then
			warnSerpent:Show(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(23895) and args:IsDestTypeHostile() then
			timerRenew:Stop(args.destName)
		elseif args:IsSpell(23860) and args:IsDestTypePlayer() then
			timerFire:Stop(args.destName)
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetStage(1) and self:GetUnitCreatureId(uId) == 14507 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.55 then
			self:SendSync("Phase", 1.5)
			self:UnregisterShortTermEvents()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
	   if self:GetStage(1.5) and spellId == 23849 then
			self:SendSync("Phase", 2)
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
				elseif phase == 2 then
					warnPhase:Play("ptwo")
				end
			end
		end
	end
end
