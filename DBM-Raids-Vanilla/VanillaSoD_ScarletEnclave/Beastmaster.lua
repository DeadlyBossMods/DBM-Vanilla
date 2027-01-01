if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("Beastmaster", "DBM-Raids-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")

mod:SetZone(2856)
mod:SetEncounterID(3196)

mod:SetCreatureID(241906, 240794)
mod:SetBossHPInfoToHighest()

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 1230242 1230200",
		"SPELL_AURA_APPLIED_DOSE 1230242 1230200",
		"SPELL_CAST_SUCCESS 1230242 1230200",
		"SPELL_CAST_START 1230105 1230099 1228295"
	)

	-- Two main spells seem to be Enkindle and Enervate, both stack and you probably gotta avoid too high stacks
	-- Lots of people get it, so likely everyone needs to switch. Is 2 a good treshold? Probably
	-- Using "Mark" terminology as people just did Naxx and are used to that from 4HM

	local warnEnkindleStack		= mod:Warning({type = "stackyou", spellId = 1230242, color = 1, special = true, stacks = 2, voiceVersion = 6, voice = "swapsoon", legacyOption = "SpecWarn1230242stack"})
	local warnEnervateStack		= mod:Warning({type = "stackyou", spellId = 1230200, color = 1, special = true, stacks = 2, voiceVersion = 6, voice = "swapsoon", legacyOption = "SpecWarn1230200stack"})
	local timerMark					= mod:NewTimer(16.2, "TimerMark", 1230200, nil, nil, 2)
	--Regular Warnings
	local warnMark					= mod:Warning({type = "text", text = "WarnMark", color = 2, optionDefault = false, icon = 1230200})

	--Special Warnings
	local warnAperture			= mod:Warning({type = "dodge", spellId = 1230105, color = 2, special = true, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn1230105dodge"})
	local timerAperture			= mod:NewVarTimer("v17.4-24.5", 1230105) -- this one sometimes (<10% has huge outliers raning from 27-38 seconds, not clue why and how)

	-- Simple CD abilities
	local timerRendingSlash		= mod:NewCDNPTimer(13.8, 1230099)
	local timerStomp			= mod:NewCDNPTimer(21, 1228295)

	mod.vb.markCount = 0

	local berserkTimer = mod:NewBerserkTimer(600)

	function mod:OnCombatStart(delay)
		berserkTimer:Start(-delay)
		timerAperture:Start("v4-7") -- basically pretty much immediately after pulling
		timerMark:Start("v15.8-16.2", 1)
		self.vb.markCount = 1
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(1230242) then
			local amount = args.amount or 1
			if args:IsPlayer() then
				if amount == 1 then
					warnEnkindleStack:Play("swapsoon")
					warnEnkindleStack:Show(amount)
				else
					warnEnkindleStack:Play("stackhigh")
					warnEnkindleStack:Show(amount)
				end
			end
		elseif args:IsSpell(1230200) then
			local amount = args.amount or 1
			if args:IsPlayer() then
				if amount == 1 then
					warnEnervateStack:Play("swapsoon")
					warnEnervateStack:Show(amount)
				else
					warnEnervateStack:Play("stackhigh")
					warnEnervateStack:Show(amount)
				end
			end
		end
	end

	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(1230242, 1230200) and self:AntiSpam(5, "Mark") then
			warnMark:Show(self.vb.markCount)
			self.vb.markCount = self.vb.markCount + 1
			timerMark:Start(nil, self.vb.markCount)
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(1230105) then
			warnAperture:Show()
			warnAperture:Play("watchfeet")
			timerAperture:Start()
		elseif args:IsSpell(1230099) then
			timerRendingSlash:Start(nil, args.sourceGUID)
		elseif args:IsSpell(1228295) then
			timerStomp:Start(nil, args.sourceGUID)
		end
	end
end
