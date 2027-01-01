local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 2
else--retail or wrath classic and later
	catID = 1
end
local mod	= DBM:NewMod("Huhuran", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetMinSyncRevision(20260522000000) -- 2026, May 22nd
mod:SetCreatureID(15509)
mod:SetEncounterID(714)
mod:SetModelID(15739)
mod:SetZone(531)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 26180 26053 26051 26068 26050 1215757 1215752 1215753 1215755 1215885",
		"SPELL_AURA_APPLIED_DOSE 26050 1215757",
		"SPELL_AURA_REMOVED 26180 26053 26050 1215757 1215752 1215753 26051 1215755",
		"SPELL_CAST_SUCCESS 26051 26053 1215752 1215755"
	)

	--Regular Warnings
	local warnSting			= mod:Warning({type = "target", spellId = 26180, color = 1, legacyOption = "announce26180target"})
	local warnAcid			= mod:Warning({type = "stack", spellId = 26050, color = 2, optionDefault = "Tank", optionVersion = 2, legacyOption = "announce26050stack2"})
	local warnPoison		= mod:Warning({type = "spell", spellId = 26053, color = 2, legacyOption = "announce26053spell"})
	local warnFrenzy		= mod:Warning({type = "spell", spellId = 26051, color = 2, optionDefault = "Tank|RemoveEnrage|Healer", legacyOption = "announce26051spell"})
	local warnBerserk		= mod:Warning({type = "spell", spellId = 26068, color = 2, legacyOption = "announce26068spell"})
	local warnBerserkSoon	= mod:Warning({type = "soon", spellId = 26068, color = 1, legacyOption = "announce26068soon"})

	--Special Warnings
	local warnAcidStack		= mod:Warning({type = "stackyou", spellId = 26050, color = 1, special = true, optionDefault = "Tank", stacks = 10, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn26050stack"})
	local warnAcidTaunt	= mod:Warning({type = "taunt", spellId = 26050, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn26050taunt"})
	local warnFrenzyDispel	= mod:Warning({type = "dispel", spellId = 26051, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 6, voice = "trannow", legacyOption = "SpecWarn26051dispel"})


	local timerSting		= mod:NewBuffFadesTimer(12, 26180, nil, nil, nil, 3, nil, DBM_COMMON_L.POISON_ICON..DBM_COMMON_L.DEADLY_ICON)
	local timerStingCD		= mod:NewVarTimer("v25.9-59.2", 26180, nil, nil, nil, 3, nil, DBM_COMMON_L.POISON_ICON..DBM_COMMON_L.DEADLY_ICON)
	local timerPoisonCD		= mod:NewVarTimer("v11.3-37.6", 26053, nil, nil, nil, 3)
	local timerPoison		= mod:NewBuffFadesTimer(8, 26053)
	local timerFrenzyCD		= mod:NewVarTimer("v11.3-25.9", 26051, nil, "RemoveEnrage", 3, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
	local timerFrenzy		= mod:NewBuffActiveTimer(8, 26051, nil, "Tank|RemoveEnrage|Healer", 3, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
	local timerAcid			= mod:NewTargetTimer(30, 26050, nil, "Tank", 2, 5, nil, DBM_COMMON_L.TANK_ICON)


	mod.vb.prewarn_berserk = false
	local StingTargets = {}

	function mod:OnCombatStart()
		self.vb.prewarn_berserk = false
		table.wipe(StingTargets)
		timerStingCD:Start("v6.8-43.7")
		timerPoisonCD:Start("v11.3-38.8")
		timerFrenzyCD:Start("v6.5-25.9")
		self:RegisterShortTermEvents(
			"UNIT_HEALTH"
		)
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	local function warnStingTargets()
		warnSting:Show(table.concat(StingTargets, "<, >"))
		timerStingCD:Start()
		table.wipe(StingTargets)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(26051) then
			timerFrenzyCD:Start()
		elseif args:IsSpell(26053, 1215752) then
			warnPoison:Show()
			timerPoisonCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(26180, 1215753) then
			StingTargets[#StingTargets + 1] = args.destName
			self:Unschedule(warnStingTargets)
			self:Schedule(1, warnStingTargets)
			if args:IsPlayer() then
				timerSting:Start()
			end
		elseif args:IsSpell(26053, 1215752) and args:IsPlayer() then
			timerPoison:Start()
		elseif args:IsSpell(26051, 1215755) then
			timerFrenzy:Start()
			if (warnFrenzyDispel.option and self.Options[warnFrenzyDispel.option]) then
				warnFrenzyDispel:Show(args.destName)
				warnFrenzyDispel:Play("trannow")
			else
				warnFrenzy:Show()
			end
		elseif args:IsSpell(26068, 1215885) then
			warnBerserk:Show()
			timerStingCD:Stop()
			timerFrenzyCD:Stop()
			timerPoisonCD:Stop()
		elseif args:IsSpell(26050, 1215757) and not self:IsTrivial() then
			local amount = args.amount or 1
			timerAcid:Start(args.destName)
			if amount >= 10 then
				if args:IsPlayer() then
					warnAcidStack:Show(amount)
					warnAcidStack:Play("stackhigh")
				elseif not DBM:UnitDebuff("player", args.spellName) and not UnitIsDeadOrGhost("player") then
					warnAcidTaunt:Show(args.destName)
					warnAcidTaunt:Play("tauntboss")
				else
					warnAcid:Show(args.destName, amount)
				end
			else
				warnAcid:Show(args.destName, amount)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(26180, 1215753) and args:IsPlayer() then
			timerSting:Stop()
		elseif args:IsSpell(26053, 1215752) and args:IsPlayer() then
			timerPoison:Stop()
		elseif args:IsSpell(26050, 1215757) then
			timerAcid:Stop(args.destName)
		elseif args:IsSpell(26051, 1215755) then
			timerFrenzy:Stop()
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetUnitCreatureId(uId) == 15509 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.35 then
			self:SendSync("BerserkSoon")
			self:UnregisterShortTermEvents()
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "BerserkSoon" and not self.vb.prewarn_berserk then
			self.vb.prewarn_berserk = true
			warnBerserkSoon:Show()
		end
	end
end
