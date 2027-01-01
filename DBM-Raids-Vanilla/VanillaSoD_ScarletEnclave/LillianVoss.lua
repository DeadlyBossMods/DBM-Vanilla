if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("LillianVoss", "DBM-Raids-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")

mod:SetZone(2856)
mod:SetEncounterID(3190)
mod:SetCreatureID(243021)
mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:SetUsedIcons(1, 2, 3, 4, 5, 6, 7, 8)

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 1233883 1232192 1233901 1233849",
		"SPELL_AURA_APPLIED_DOSE 1233883 1232192",
		"SPELL_AURA_REMOVED 1233883 1233901 1233849",
		"SPELL_CAST_START 1233847",
		"SPELL_CAST_SUCCESS 1234540"
	)

	local warnMove		= mod:Warning({type = "you", spellId = 1233883, color = 2, special = true, voiceVersion = 2, voice = "keepmove", legacyOption = "SpecWarn1233883you"})

	-- Ignite goes on everyone and does a ton of damage, TODO: timer/trigger is unclear, sometimes happens after 15 sec, sometimes only after minutes
	local warnIgnite = mod:Warning({type = "spell", spellId = 1234540, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn1234540spell"})

	-- Scarlet Grasp seems to be on a consistent timer
	-- Long cast time of 4 sec, so using a timer that indicates actual cast instead of start (similar to Harbinger in Karazhan)
	local timerScarletGrasp = mod:NewNextTimer(30.75, 1233847)
	local warnScarletGrasp = mod:Warning({type = "soon", spellId = 1233847, color = 1, special = true, legacyOption = "SpecWarn1233847soon"})

	-- Debilitate has multiple casts and IDs, but 1232192 is the debuff that stacks
	local warnDebilitate		= mod:Warning({type = "target", spellId = 1232192, color = 2, noFilter = true, legacyOption = "announce1232192target"})
	local yellDebilitate		= mod:NewYell(1232192)
	local warnDebilitateTaunt	= mod:Warning({type = "taunt", spellId = 1232192, color = 1, special = true, voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn1232192taunt"})

	local timerDebilitate = mod:NewVarTimer("v17-21", 1232192)

	local berserkTimer = mod:NewBerserkTimer(600)

	-- Poison, like Grobbulus, unfortunately the timer seems to be quite random with times between 40 and 80 seconds :/
	local timerPoisonFades	= mod:NewBuffFadesTimer(8, 1233901)
	--Regular Warnings
	local warnPoison		= mod:Warning({type = "target", spellId = 1233901, color = 2, noFilter = true, legacyOption = "announce1233901target"})
	--Special Warnings
	local warnPoisonYou	= mod:Warning({type = "you", spellId = 1233901, color = 1, special = true, voiceVersion = 2, voice = "safenow", legacyOption = "SpecWarn1233901you"})
	local yellPoison		= mod:NewIconTargetYell(1233901)
	local yellPoisonFades	= mod:NewIconFadesYell(1233901)


	-- Unstable Concoction, 7 sec bomb
	local timerconcoction		= mod:NewNextTimer(30.5, 1233849)
	local timerconcoctionFades	= mod:NewBuffFadesTimer(7, 1233849)
	--Regular Warnings
	local warnconcoction		= mod:Warning({type = "target", spellId = 1233849, color = 2, noFilter = true, legacyOption = "announce1233849target"})
	--Special Warnings
	local warnconcoctionYou	= mod:Warning({type = "you", spellId = 1233849, color = 1, special = true, voiceVersion = 2, voice = "safenow", legacyOption = "SpecWarn1233849you"})
	local yellconcoction		= mod:NewIconTargetYell(1233849)
	local yellconcoctionFades	= mod:NewIconFadesYell(1233849)

	mod:AddSetIconOption("SetIconOnPoisonTarget", 1233901, true, 0, {8, 7, 6, 5, 4}) -- these shouldn't happen at the same time, so the overlap should be okay, worst case it's 1 missing icon
	mod:AddSetIconOption("SetIconOnConcoctionTarget", 1233849, true, 0, {1, 2, 3, 4})


	mod:NewGtfo{antiSpam = 5, spell = 1234708, spellAura = 1234708, spellPeriodicDamage = 1234708}

	local poisonTargetIcon = 8
	local concoctionTargetIcon = 4

	local function resetPoisonTargetIcon()
		poisonTargetIcon = 8
	end

	local function resetconcoctionTargetIcon()
		concoctionTargetIcon = 4
	end

	function mod:OnCombatStart(delay)
		berserkTimer:Start(-delay)
		timerScarletGrasp:Start(34.75 - delay)
		timerconcoction:Start(30.5 - delay)
		resetPoisonTargetIcon()
		resetconcoctionTargetIcon()
	end


	function mod:KeepMovingYou(amount)
		if self:AntiSpam(amount >= 4 and 1 or amount >= 2 and 2 or 3, "KeepmovingHigh") then
			warnMove:Show()
			if amount >= 3 then
				warnMove:Play("stackhigh")
			else
				warnMove:Play("keepmove")
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(1233883) and args:IsPlayer() then
			self:KeepMovingYou(args.amount or 1)
		elseif args:IsSpell(1232192) then
			-- This one works in an odd way: it triggers with 20k stacks (corresponding to the 20k heal it absorbs) on SPELL_AURA_APPLIED
			-- And less than a second later there's an SPELL_AURA_APPLIED_DOSE with 2 stacks... anyhow, just announce the target with a special warn for tanks to taunt
			if self:AntiSpam(2, "Debilitate", args.destName) then
				warnDebilitate:Show(args.destName)
				timerDebilitate:Start()
				if args:IsPlayer() then
					yellDebilitate:Show()
				elseif self:IsTank() or not DBM.Options.FilterTankSpec then
					warnDebilitateTaunt:Show(args.sourceName)
					warnDebilitateTaunt:Play("tauntboss")
				end
			end
		elseif args:IsSpell(1233901) then
			if args:IsPlayer() then
				warnPoisonYou:Show()
				warnPoisonYou:Play("runout")
				yellPoison:Show(4) -- Green triangle to distinguish from the other bomb
				yellPoisonFades:Countdown(8, 4, 4)
			end
			timerPoisonFades:Start()
			warnPoison:CombinedShow(0.1, args.destName)
			if self.Options.SetIconOnPoisonTarget then
				self:SetIcon(args.destName, poisonTargetIcon, 8)
				poisonTargetIcon = poisonTargetIcon - 1
				self:Schedule(2, resetPoisonTargetIcon)
			end
		elseif args:IsSpell(1233849) then
			if args:IsPlayer() then
				warnconcoctionYou:Show()
				warnconcoctionYou:Play("runout")
				yellconcoction:Show(8)
				yellconcoctionFades:Countdown(7, 4, 8)
			end
			timerconcoctionFades:Start()
			timerconcoction:Start()
			warnconcoction:CombinedShow(0.1, args.destName)
			if self.Options.SetIconOnConcoctionTarget then -- TODO: can someone get both bombs at the same time? then the icon resetting logic is messed up
				self:SetIcon(args.destName, concoctionTargetIcon, 7)
				concoctionTargetIcon = concoctionTargetIcon - 1
				self:Schedule(2, resetconcoctionTargetIcon)
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(1233883) and args:IsPlayer() then
			--warnMove:Play("safenow") -- TODO: does this get re-applied during some time? better not warn for now
		elseif args:IsSpell(1233901) and args:IsPlayer() then
			if not UnitIsDeadOrGhost("player") then
				warnPoisonYou:Play("safenow")
			end
			yellPoison:Cancel()
		elseif args:IsSpell(1233849) and args:IsPlayer() and not UnitIsDeadOrGhost("player") then
			warnconcoctionYou:Play("safenow")
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(1233847) then
			timerScarletGrasp:Schedule(4, -4)
			warnScarletGrasp:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(1234540) then
			warnIgnite:Show()
			warnIgnite:Play("scatter")
		end
	end
end
