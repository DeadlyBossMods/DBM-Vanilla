local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 3
else--retail or wrath classic and later
	catID = 2
end
local mod	= DBM:NewMod("Buru", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15370)
mod:SetEncounterID(721)
mod:SetModelID(15654)
mod:SetZone(509)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"CHAT_MSG_MONSTER_EMOTE"
	)

	--TODO, see if CLASSIC data set has a spellID for pursuit before it can use generic alerts and voice pack suppot
	--Regular Warnings
	local WarnDismember				= mod:Warning({type = "stack", spellId = 96, color = 2, optionDefault = "Tank", optionVersion = 2, legacyOption = "announce96stack2"})
	local warnPursue				= mod:Warning({type = "text", text = "WarnPursue", color = 2, icon = 62374})

	--Special Warnings
	local warnDismember			= mod:Warning({type = "stackyou", spellId = 96, color = 1, special = true, optionDefault = "Tank", stacks = 5, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn96stack"})
	local warnDismemberTaunt	= mod:Warning({type = "taunt", spellId = 96, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn96taunt"})
	local warnPursueSpecial			= mod:Warning({type = "text", text = "SpecWarnPursue", color = 4, special = true, voiceVersion = 2, voice = "justrun"})

	local timerDismember			= mod:NewTargetTimer(10, 96, nil, "Tank", 2, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart()
		if not self:IsTrivial() then
			self:RegisterShortTermEvents(
				"SPELL_AURA_APPLIED 96",
				"SPELL_AURA_APPLIED_DOSE 96",
				"SPELL_AURA_REMOVED 96"
			)
		end
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(96) then
			local amount = args.amount or 1
			timerDismember:Start(args.destName)
			if amount >= 5 then
				if args:IsPlayer() then
					warnDismember:Show(amount)
					warnDismember:Play("stackhigh")
				elseif not DBM:UnitDebuff("player", args.spellName) and not UnitIsDeadOrGhost("player") then
					warnDismemberTaunt:Show(args.destName)
					warnDismemberTaunt:Play("tauntboss")
				else
					WarnDismember:Show(args.destName, amount)
				end
			else
				WarnDismember:Show(args.destName, amount)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(96) then
			timerDismember:Stop(args.destName)
		end
	end

	function mod:CHAT_MSG_MONSTER_EMOTE(msg, _, _, _, target)
		-- "<15.57 22:24:07> [CHAT_MSG_MONSTER_EMOTE] %s sets eyes on Exikør!#Buru the Gorger###Exikør##0#0##0#914#nil#0#false#false#false#false",
		if not msg:find(L.PursueEmote) then return end
		if target then
			target = DBM:GetUnitFullName(target)
			if target == UnitName("player") then
				warnPursueSpecial:Show()
				warnPursueSpecial:Play("justrun")
			else
				warnPursue:Show(target)
			end
		end
	end
end
