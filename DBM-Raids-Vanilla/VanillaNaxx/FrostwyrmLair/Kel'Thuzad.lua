local mod	= DBM:NewMod("KelThuzadVanilla", "DBM-Raids-Vanilla", 1)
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
mod:SetMinSyncRevision(20260522000000) -- 2026, May 22nd
mod:SetCreatureID(15990)
mod:SetEncounterID(1114)
mod:SetMinCombatTime(60)
mod:SetUsedIcons(1, 2, 3, 4, 5, 6, 7, 8)
mod:SetZone(533)

if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod:DisableBossDeathKill() -- He actually dies at end of P2 in on SoD Mythic and gets resurrected
	mod:RegisterCombat("combat")
else
	mod:RegisterCombat("combat_yell", L.YellP1)
end

mod:SetWipeTime(15)
if DBM:IsRestricted() then
	mod:SetModelID(15945)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 27808 27819 28410 1222430",
		"SPELL_AURA_REMOVED 27808 27819 28410",
		"SPELL_CAST_START 28478",
		"SPELL_CAST_SUCCESS 27808 27810 27819 28408 28479",
		"SPELL_INTERRUPT",
		"NAME_PLATE_UNIT_ADDED"
	)

	--[[
	ability.id = 27810 or ability.id = 27819 or ability.id = 27808 and type = "cast"
	 or (source.type = "NPC" and source.firstSeen = timestamp) or (target.type = "NPC" and target.firstSeen = timestamp)
	--]]
	--Regular Warnings
	local warnPhase 			= mod:Warning({type = "stagechange", spellId = 0, color = 1, voiceVersion = 2, legacyOption = "announce0stagechange"})
	local warnPhase2Soon		= mod:Warning({type = "prestage", spellId = 2, color = 1, legacyOption = "announce2prestage"})
	local warnPhase3Soon		= mod:Warning({type = "prestage", spellId = 3, color = 1, legacyOption = "announce3prestage"})
	local warnFissure			= mod:Warning({type = "target", spellId = 27810, color = 3, voiceVersion = 2, legacyOption = "announce27810target"})
	local warnMana				= mod:Warning({type = "target", spellId = 27819, color = 1, legacyOption = "announce27819target"})
	local warnChainsTargets		= mod:Warning({type = "target", spellId = 28410, color = 3, noFilter = true, legacyOption = "announce28410target"})

	--Special Warnings
	local warnManaBomb		= mod:Warning({type = "moveaway", spellId = 27819, color = 1, special = true, optionDefault = "ManaUser", voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn27819moveaway"})
	local warnBlast				= mod:Warning({type = "target", spellId = 27808, color = 1, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "healall", legacyOption = "SpecWarn27808target"})
	local warnFissureYou	= mod:Warning({type = "you", spellId = 27810, color = 3, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn27810you"})
	local warnFrostbolt		= mod:Warning({type = "interrupt", spellId = 28478, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn28478interrupt"})
	local yellManaBomb			= mod:NewShortYell(27819, nil, "ManaUser")
	local yellFissure			= mod:NewYell(27810)

	local timerFissureCD		= mod:NewVarTimer("v10.9-42.1", 27810, nil, false, nil, 2)
	local timerFrostbolt		= mod:NewCastNPTimer(2, 28478, nil, "HasInterrupt", 2, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerFrostboltCD		= mod:NewVarTimer("v15.7-63.1", 28479, nil, false, nil, 2)
	local timerManaBombCD		= mod:NewVarTimer("v20.2-50.9", 27819, nil, "ManaUser", nil, 3)
	local timerFrostBlastCD		= mod:NewVarTimer(DBM:IsSeasonal("SeasonOfDiscovery") and "v30.3-58.2" or "v30.3-82.4", 27808, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerfrostBlast		= mod:NewBuffFadesTimer(5, 27808, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
	local timerMCCD				= mod:NewVarTimer("v63.1-145.4", 28410, nil, nil, nil, 3)
	local timerPhase2			= mod:NewStageCountTimer("v229.2-231") -- Variance used to be 229.2-245.8, but patch on July 21, 2026 tightened up the variance.

	mod:AddSetIconOption("SetIconOnMC2", 28410, false, 7, {1, 2, 3, 4, 5})
	mod:AddSetIconOption("SetIconOnManaBomb", 27819, false, 0, {8})
	mod:AddSetIconOption("SetIconOnFrostTomb", 27808, false, 7, {1, 2, 3, 4, 5, 6, 7, 8})

	local firstBossMod = DBM:GetModByName("NaxxTrash")

	function mod:OnCombatStart()
		self:SetStage(1)
		warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(1))
		timerPhase2:Start(nil, 2)
		self:RegisterShortTermEvents(
			"UNIT_HEALTH"
		)
		warnPhase2Soon:Schedule(220)
	end

	function mod:OnCombatEnd(wipe)
		self:UnregisterShortTermEvents()
		if not wipe then
			DBT:CancelBar(DBM_CORE_L.SPEED_CLEAR_TIMER_TEXT)
			if firstBossMod.vb.firstEngageTime then
				local thisTime = GetServerTime() - firstBossMod.vb.firstEngageTime
				if thisTime and thisTime > 0 then
					if not firstBossMod.Options.FastestClear4 then
						--First clear, just show current clear time
						DBM:AddMsg(DBM_CORE_L.RAID_DOWN:format(GetRealZoneText(533), DBM:strFromTime(thisTime)))
						firstBossMod.Options.FastestClear4 = thisTime
					elseif (firstBossMod.Options.FastestClear4 > thisTime) then
						--Update record time if this clear shorter than current saved record time and show users new time, compared to old time
						DBM:AddMsg(DBM_CORE_L.RAID_DOWN_NR:format(GetRealZoneText(533), DBM:strFromTime(thisTime), DBM:strFromTime(firstBossMod.Options.FastestClear4)))
						firstBossMod.Options.FastestClear4 = thisTime
					else
						--Just show this clear time, and current record time (that you did NOT beat)
						DBM:AddMsg(DBM_CORE_L.RAID_DOWN_L:format(GetRealZoneText(533), DBM:strFromTime(thisTime), DBM:strFromTime(firstBossMod.Options.FastestClear4)))
					end
				end
				firstBossMod.vb.firstEngageTime = nil
			end
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(28478) and args:IsSrcTypeHostile() then
			timerFrostbolt:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnFrostbolt:Show(args.sourceName)
				warnFrostbolt:Play("kickcast")
			end
		end
	end

	function mod:NAME_PLATE_UNIT_ADDED(unitId)
		local guid = UnitGUID(unitId)
		if not guid or self:GetCIDFromGUID(guid) ~= 15990 then return end
		if self:GetStage(1, 2) then return end
		self:SendSync("Phase", 2)
	end

	function mod:SPELL_INTERRUPT(args)
		if type(args.extraSpellId) ~= "number" then return end
		if args.extraSpellId == 28478 then
			timerFrostbolt:Stop(args.destGUID)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(27810) then
			timerFissureCD:Start()
			if args.destName then
				if args:IsPlayer() then
					warnFissureYou:Show()
					warnFissureYou:Play("targetyou")
					yellFissure:Yell()
				else
					warnFissure:Show(args.destName)
				end
			else
				warnFissure:Show(DBM_COMMON_L.UNKNOWN)
			end
		elseif args:IsSpell(27819) then
			timerManaBombCD:Start()
		elseif args:IsSpell(27808) then
			timerFrostBlastCD:Start()
		elseif args:IsSpell(28408) then
			timerMCCD:Start()
		elseif args:IsSpell(28479) then
			timerFrostboltCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(27808) then
			if not timerfrostBlast:IsStarted() then
				timerfrostBlast:Start()
			end
			warnBlast:CombinedShow(0.5, args.destName)
			warnBlast:ScheduleVoice(0.5, "healall")
			if self.Options.SetIconOnFrostTomb then
				--Sets icons 1-8 using raid roster index sorting (meaning it tries to use star in group 1 and so on)
				self:SetSortedIcon("roster", 0.5, args.destName, 1, 8, false, nil, 1)
			end
		elseif args:IsSpell(27819) then
			if args:IsPlayer() then
				warnManaBomb:Show()
				warnManaBomb:Play("scatter")
				yellManaBomb:Yell()
			else
				warnMana:Show(args.destName)
			end
			if self.Options.SetIconOnManaBomb then
				self:SetIcon(args.destName, 8)
			end
		elseif args:IsSpell(28410) then
			if self.Options.SetIconOnMC2 then
				self:SetSortedIcon("roster", 0.5, args.destName, 1, 5, false, nil, 2)
			end
			warnChainsTargets:CombinedShow(1, args.destName)
		elseif args:IsSpell(1222430) then -- SoD Mythic extra phase
			self:SetStage(3)
			warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(3))
			warnPhase:Play("pthree")
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(27808) then
			if self.Options.SetIconOnFrostTomb then
				self:SetIcon(args.destName, 0)
			end
		elseif args:IsSpell(27819) then
			if self.Options.SetIconOnManaBomb then
				self:SetIcon(args.destName, 0)
			end
		elseif args:IsSpell(28410) then
			if self.Options.SetIconOnMC2 then
				self:SetIcon(args.destName, 0)
			end
		end
	end

	function mod:UNIT_HEALTH(uId)
		local cid = self:GetUnitCreatureId(uId)
		if self:GetStage(2) and cid == 15990 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.45 then
			self:SendSync("Phase", 2.5)
		elseif self:GetStage(2.5) and cid == 15990 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.40 and not DBM:IsSeasonal("SeasonOfDiscovery") then
			self:SendSync("Phase", 3)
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
				if phase == 2 then
					timerPhase2:Stop()
					warnPhase:Play("ptwo")
					timerFissureCD:Start("v10.4-38.4")
					timerFrostboltCD:Start("v15.3-85.9")
					timerManaBombCD:Start("v20.2-46.5")
					timerFrostBlastCD:Start("v30.3-92.7")
					timerMCCD:Start("v21.8-103.4")
				elseif phase == 2.5 then
					warnPhase3Soon:Show()
				elseif phase == 3 then
					warnPhase:Play("pthree")
				end
			end
		end
	end
end
