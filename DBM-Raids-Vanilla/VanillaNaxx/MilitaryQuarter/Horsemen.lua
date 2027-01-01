local mod	= DBM:NewMod("HorsemenVanilla", "DBM-Raids-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod.statTypes = "normal,heroic,mythic"
else
	mod.statTypes = "normal"
end

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(16062, 16063, 16064, 16065)--30549
mod:SetEncounterID(1121)
mod:SetModelID(10729)
mod:SetBossHPInfoToHighest()
mod:SetZone(533)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 28832 28833 28834 28835 28863 28883 28884 1226218 1226219 1226220 1226221",
		"SPELL_AURA_APPLIED 29061",
		"SPELL_AURA_REMOVED 29061",
		"SPELL_AURA_APPLIED_DOSE 28832 28833 28834 28835",
		"UNIT_DIED"
	)

	-- SoD uses new spell IDs for all marks, holy bolt, shadow bolt and unyielding pain. Only marks are relevant here
	-- Meteor, void zone, holy wrath are confirmed old IDs

	--[[
	(ability.id = 28832 or ability.id = 28833 or ability.id = 28834 or ability.id = 28835 or ability.id = 28863 or ability.id = 28883 or ability.id = 28884) and type = "cast"
	--]]

	mod:AddInfoFrameOption()

	--Regular Warnings
	local warnMarkSoon				= mod:Warning({type = "text", text = "WarningMarkSoon", color = 1, icon = 28835, optionDefault = false})
	local warnMeteor				= mod:Warning({type = "spell", spellId = 28884, color = 3, legacyOption = "announce28884spell"})
	local warnVoidZone				= mod:Warning({type = "target", spellId = 28863, color = 2, noFilter = true, legacyOption = "announce28863target"})--Only warns for nearby targets, to reduce spam
	local warnHolyWrath				= mod:Warning({type = "target", spellId = 28883, color = 2, optionDefault = false, noFilter = true, legacyOption = "announce28883target"})
	local warnBoneBarrier			= mod:Warning({type = "target", spellId = 29061, color = 1, optionDefault = "Dps", noFilter = true, legacyOption = "announce29061target"})
	local warnHorsemanDied			= mod:Warning({type = "text", text = "WarnHorsemanDied", color = 0, icon = "132264"})

	--Special Warnings
	local warnMarkOnPlayer		= mod:Warning({type = "text", text = "SpecialWarningMarkOnPlayer", color = 1, special = true, voiceVersion = 6, voice = "stackhigh"})
	local warnVoidZoneYou			= mod:Warning({type = "you", spellId = 28863, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn28863you"})
	local yellVoidZone				= mod:NewYell(28863)

	local timerMarkCD				= mod:NewTimer(DBM:IsSeasonal("SeasonOfDiscovery") and 13 or 12.9, "timerMark", 28835, nil, nil, 2)
	local timerMeteorCD				= mod:NewVarTimer("v11.3-16.2", 28884, nil, false, nil, 3)
	local timerVoidZoneCD			= mod:NewVarTimer("v11.3-16.2", 28863, nil, nil, nil, 3)
	local timerHolyWrathCD			= mod:NewVarTimer("v11.3-16.2", 28883, nil, false, nil, 3)
	local timerBoneBarrier			= mod:NewTargetTimer(20, 29061, nil, "Dps", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)

	local horsemenGuidCheck = {}

	mod.vb.markCount = 0
	mod.vb.horsemenRemaining = 4

	function mod:OnCombatStart()
		table.wipe(horsemenGuidCheck)
		self.vb.markCount = 0
		self.vb.horsemenRemaining = 4
		timerVoidZoneCD:Start("v11.3-21")
		timerMarkCD:Start(21, self.vb.markCount + 1)
		timerMeteorCD:Start(21)
		timerHolyWrathCD:Start(21)
		warnMarkSoon:Schedule(16, self.vb.markCount + 1)
		if self.Options.InfoFrame then
			local bosses = {
				[16062] = true,
				[16063] = true,
				[16064] = true,
				[16065] = true,
			}
			DBM.InfoFrame:Show(10, "bosshealth", bosses)
			self.bossHealthUpdateTime = 0.5
		end
	end

	function mod:OnCombatEnd()
		table.wipe(horsemenGuidCheck)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(28832, 28833, 28834, 28835, 1226218, 1226219, 1226220, 1226221) and self:AntiSpam(10) then
			self.vb.markCount = self.vb.markCount + 1
			timerMarkCD:Start(nil, self.vb.markCount + 1)
			warnMarkSoon:Schedule(9.9, self.vb.markCount + 1)
		elseif args:IsSpell(28863) then
			timerVoidZoneCD:Start()
			if args:IsPlayer() then
				warnVoidZoneYou:Show()
				warnVoidZoneYou:Play("targetyou")
				yellVoidZone:Yell()
			else
				warnVoidZone:Show(args.destName)
			end
		elseif args:IsSpell(28883) then
			warnHolyWrath:Show(args.destName)
			timerHolyWrathCD:Start()
		elseif args:IsSpell(28884) then
			warnMeteor:Show()
			timerMeteorCD:Start()
		end
	end


	function mod:SPELL_AURA_APPLIED_DOSE(args)
		if args:IsSpell(28832, 28833, 28834, 28835) and args:IsPlayer() then
			if args.amount >= 4 then
				warnMarkOnPlayer:UpdateIcon(args.spellId)
				warnMarkOnPlayer:Show(args.spellName, args.amount)
				warnMarkOnPlayer:Play("stackhigh")
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(29061) and args:IsSrcTypeHostile() then
			warnBoneBarrier:Show(args.destName)
			timerBoneBarrier:Start(20, args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(29061) then
			timerBoneBarrier:Stop(args.destName)
		end
	end

	function mod:UNIT_DIED(args)
	    local guid = args.destGUID
	    local cid = self:GetCIDFromGUID(guid)

	    if not horsemenGuidCheck[guid] then
	        horsemenGuidCheck[guid] = true

	        if cid == 16062 then -- Highlord Mograine
	            self.vb.horsemenRemaining = self.vb.horsemenRemaining - 1
	            warnHorsemanDied:Show(L.Mograine, self.vb.horsemenRemaining)

	        elseif cid == 16063 then -- Sir Zeliek
				timerHolyWrathCD:Stop()
	            self.vb.horsemenRemaining = self.vb.horsemenRemaining - 1
	            warnHorsemanDied:Show(L.Zeliek, self.vb.horsemenRemaining)

	        elseif cid == 16064 then -- Thane Korth'azz
				timerMeteorCD:Stop()
	            self.vb.horsemenRemaining = self.vb.horsemenRemaining - 1
	            warnHorsemanDied:Show(L.Korthazz, self.vb.horsemenRemaining)

			elseif cid == 16065 then -- Lady Blaumeux
				timerVoidZoneCD:Stop()
	            self.vb.horsemenRemaining = self.vb.horsemenRemaining - 1
	            warnHorsemanDied:Show(L.Blaumeux, self.vb.horsemenRemaining)
	        end
	    end
	end
end
