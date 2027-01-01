local mod	= DBM:NewMod(2667, "DBM-Raids-Vanilla", 5, 1301)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "lfr"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(226307, 226310, 226309, 226313, 226311, 226312, 226308)--226307 Anger'rel, 226310/doomrel, 226309/doperel, 226313/gloomrel, 226311/haterel, 226312/seethrel, 226308/vilerel
mod:SetEncounterID(3048)
mod:SetUsedIcons(1, 2, 3, 4)
mod:SetHotfixNoticeRev(20241027000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2792)
--mod.respawnTime = 29

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:AddAuraSoundOption(464339, true, 464339, 1, 2, "watchfeet", 8, 0)
	mod:AddAuraSoundOption(464350, true, 464350, 1, 2, "watchfeet", 8, 0)
	mod:AddAuraSoundOption(464356, "Tank", 464356, 1, 1, "moveboss", 2, 0, nil, nil, "boss")
	mod:AddAuraSoundOption(464337, true, 464337, 1, 2, "watchfeet", 8, 0)
	mod:AddAuraSoundOption(469723, true, 469723, 1, 1, "gathershare", 2, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 464347 464348 464358 464359 464361 464331 464333 464334 469628 464363 469636 464367 464341 469711 469723 465652",
		"SPELL_CAST_SUCCESS 464353 464344 464337",
		"SPELL_SUMMON 464366",
		"SPELL_AURA_APPLIED 464347 464348 464358 464361 464371 464333 464356 464362 464337 464340 464344 469711 469723",
		"SPELL_AURA_APPLIED_DOSE 464347",
		"SPELL_AURA_REMOVED 464371 464337 464340",
		"SPELL_PERIODIC_DAMAGE 464350 464339",
		"SPELL_PERIODIC_MISSED 464350 464339"
	--	"UNIT_DIED"
	--	"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	--[[

	--]]
	--TODO, review all timers and decide if any are worth setting to nameplate only
	--TODO, what stacks to tanks swap at
	--TODO, figure out which boss is 3rd boss, on engage (and if it's always that one)
	--TODO, infoframe for absorb amount if it's not broken easily
	--TODO, update terrify alert when it's clearer how mechanic works
	--TODO, change option key if devs moves tooltip to correct ID for Mind Torrent (469722 vs 469723)
	--[[
	(ability.id = 464347 or ability.id = 464348 or ability.id = 464358 or ability.id = 464359 or ability.id = 464361 or ability.id = 464331 or ability.id = 464333 or ability.id = 464334 or ability.id = 469628 or ability.id = 464363 or ability.id = 469636 or ability.id = 464367 or ability.id = 464341 or ability.id = 469711 or ability.id = 469723 or ability.id = 465652) and type = "begincast"
	 or (ability.id = 464353 or ability.id = 464344 or ability.id = 464337) and type = "cast"
	 or ability.id = 464371 and (type = "applybuff")
	 or type
	 or ability.id = 464366 and type = "summon"
	--]]
	--General
	--mod:AddNamePlateOption("NPOnHoney", 443983)
	local warnGTFO							= mod:Warning({type = "gtfo", spellId = 464350, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn464350gtfo"})

	local berserkTimer							= mod:NewBerserkTimer(600)
	mod:AddSetIconOption("SetIconOnCorp", 464371, true, 5, {1, 2, 3})
	--Anger'rel
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(30766))
	--Regular Warnings
	local warnSunderArmor						= mod:Warning({type = "stack", spellId = 464347, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce464347stack"})
	local warnMortalStrike						= mod:Warning({type = "target", spellId = 464348, color = 2, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce464348target"})
	local warnBladestorm						= mod:Warning({type = "target", spellId = 465652, color = 2, noFilter = true, legacyOption = "announce465652target"})

	--Special Warnings
	--local warnSunderArmorTaunt					= mod:Warning({type = "taunt", spellId = 464347, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn464347taunt"})
	local warnBladestormYou					= mod:Warning({type = "you", spellId = 465652, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn465652you"})
	local yellBladestorm						= mod:NewShortYell(465652)
	--local yellHoneyMarinadeFades				= mod:NewShortFadesYell(438025)

	local timerSunderArmorCD					= mod:NewCDTimer(17, 464347, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerMortalStrikeCD					= mod:NewCDTimer(12.1, 464348, nil, "Tank|Healer", nil, 5)--12.1 but reset by bladestorm
	local timerBladestormCD						= mod:NewCDTimer(37.6, 465652, nil, nil, nil, 3)

	--Gloom'rel
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(30769))
	--Regular Warnings
	local warnRend								= mod:Warning({type = "target", spellId = 464358, color = 1, optionDefault = false, noFilter = true, legacyOption = "announce464358target"})
	local warnRecklessness						= mod:Warning({type = "target", spellId = 464361, color = 2, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce464361target"})

	--Special Warnings
	local warnRampage						= mod:Warning({type = "defensive", spellId = 464359, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn464359defensive"})

	local timerRendCD							= mod:NewCDTimer(17, 464358, nil, false, nil, 3)
	local timerRampageCD						= mod:NewCDTimer(17, 464359, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerRecklessnessCD					= mod:NewCDTimer(36.5, 464361, nil, "Tank|Healer", nil, 5)
	--Doom'rel
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(30767))

	local warnShadowBoltVolley				= mod:Warning({type = "interrupt", spellId = 464331, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn464331interrupt"})
	local warnBanish						= mod:Warning({type = "dispel", spellId = 464333, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn464333dispel"})
	local warnSummonFelguard				= mod:Warning({type = "interruptcount", spellId = 464334, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn464334interruptcount"})

	local timerShadowBoltVolleyCD				= mod:NewCDTimer(6, 464331, nil, false, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Spammed except when reset by phasing
	local timerBanishCD							= mod:NewCDTimer(4.9, 464333, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)--4.9-12.2
	local timerSummonFelguardCD					= mod:NewCDTimer(33, 464334, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	--Dope'rel
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(30768))
	--Regular Warnings
	local warnFanofKnives						= mod:Warning({type = "spell", spellId = 464353, color = 1, legacyOption = "announce464353spell"})
	local warnSmokeBomb							= mod:Warning({type = "spell", spellId = 469628, color = 1, legacyOption = "announce469628spell"})

	--Special Warnings
	local warnSmokeBombMove						= mod:Warning({type = "move", spellId = 469628, color = 1, special = true, voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn469628move"})--Move is for 464356 on a boss

	local timerFanofKnivesCD					= mod:NewCDTimer(10.9, 464353, nil, nil, nil, 3)
	local timerSmokeBombCD						= mod:NewCDTimer(33, 469628, nil, nil, nil, 5)

	--Hate'rel
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(30770))

	local warnMagmaBolt						= mod:Warning({type = "interrupt", spellId = 464363, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn464363interrupt"})
	local warnMagmaBurn						= mod:Warning({type = "dispel", spellId = 464362, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn464362dispel"})
	local warnSummonFireElemental			= mod:Warning({type = "switch", spellId = 469636, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn469636switch"})
	local warnFireNova						= mod:Warning({type = "interruptcount", spellId = 464367, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn464367interruptcount"})

	--local timerMagmaBoltCD					= mod:NewAITimer(33, 464363, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerSummonFireElementalCD			= mod:NewCDTimer(33, 469636, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerFireNovaCD						= mod:NewCDPNPTimer(4.9, 464367, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--4.9-6

	mod:AddSetIconOption("SetIconOnFireElemental", 469636, true, 5, {4})
	--Seeth'rel
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(30771))
	--Regular Warnings
	local warnBlizzard							= mod:Warning({type = "target", spellId = 464337, color = 1, legacyOption = "announce464337target"})

	--Special Warnings
	local warnBlizzardMoveAway						= mod:Warning({type = "moveaway", spellId = 464337, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn464337moveaway"})
	local yellBlizzard							= mod:NewYell(464337)
	local yellBlizzardFades						= mod:NewShortFadesYell(464337)
	local warnBitterCold					= mod:Warning({type = "moveaway", spellId = 464341, color = 3, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn464341moveaway"})
	local yellBitterCold						= mod:NewYell(464341, nil, false)
	local yellBitterColdFades					= mod:NewShortFadesYell(464341, nil, false)

	local timerBlizzardCD						= mod:NewCDTimer(7, 464337, nil, nil, nil, 3)
	local timerBitterColdCD						= mod:NewCDTimer(33, 464341, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
	--Vile'rel
	mod:AddTimerLine(DBM:EJ_GetSectionInfo(30772))
	--Regular Warnings
	local warnTerrify							= mod:Warning({type = "cast", spellId = 469711, color = 2, legacyOption = "announce469711cast"})
	local warnMindTorrent						= mod:Warning({type = "target", spellId = 469722, color = 3, noFilter = true, legacyOption = "announce469722target"})

	--Special Warnings
	local warnRespite						= mod:Warning({type = "switchcustom", spellId = 464344, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "attackshield", legacyOption = "SpecWarn464344switchcustom"})
	local warnTerrifyDispel					= mod:Warning({type = "dispel", spellId = 469711, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn469711dispel"})
	local warnMindTorrentMoveTo					= mod:Warning({type = "moveto", spellId = 469722, color = 1, special = true, voiceVersion = 2, voice = "gathershare", legacyOption = "SpecWarn469722moveto"})
	local yellMindTorrent						= mod:NewYell(469722, DBM_COMMON_L.GROUPSOAK, nil, nil, "YELL")

	local timerRespiteCD						= mod:NewCDTimer(11.6, 464344, nil, "Dps", nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerTerrifyCD						= mod:NewCDTimer(17.0, 469711, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerMindTorrentCD					= mod:NewCDTimer(33, 469722, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)

	local castsPerGUID = {}
	mod.vb.activeBossGUID = "unknown"
	mod.vb.corpIcon = 8

	--"<51.06 21:15:04> [UNIT_SPELLCAST_START] Anger'rel(91.6%-100.0%){Target:Cáreßear} -Bladestorm- 3s [[nameplate4:Cast-3-4238-2792-3565-465652-00899D3FB9:465652]]",
	--"<51.06 21:15:04> [CLEU] SPELL_CAST_START#Creature-0-4238-2792-3565-226307-00001D3242#Anger'rel(91.6%-100.0%)##nil#465652#Bladestorm#nil#nil#nil#nil#nil#nil",
	--"<51.07 21:15:04> [UNIT_TARGET] nameplate4#Anger'rel#Target: Nhex#TargetOfTarget: Gloom'rel",
	function mod:BladestormTarget(targetname, uId)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnBladestormYou:Show()
			yellBladestorm:Yell()
		else
			warnBladestorm:Show(targetname)
		end
	end

	function mod:StartEngageTimers(guid, cid, delay)
		if cid == 226307 then--Anger'rel (First activation)
			if self:IsHeroic() then
				timerMortalStrikeCD:Start(5.0-delay, guid)
				timerSunderArmorCD:Start(11.1-delay, guid)
				timerBladestormCD:Start(17.1-delay, guid)
			else
				timerMortalStrikeCD:Start(6.1-delay, guid)
				timerSunderArmorCD:Start(12.3-delay, guid)--12-15
				timerBladestormCD:Start(18.4-delay, guid)--18-21
			end
		elseif cid == 226313 then--Gloom'rel (First activation)
			timerRampageCD:Start(6.1-delay, guid)
			timerRendCD:Start(12.2-delay, guid)
			timerRecklessnessCD:Start(self:IsHeroic() and (26.7-delay) or (36.1-delay), guid)
	--	elseif cid == 226310 then--Doom'rel (First activation)
			--Empowered timers handled by corporeal activation
			--Volley cast instantly on pull
		elseif cid == 226312 then--Seeth'rel
			timerBlizzardCD:Start(5.1-delay, guid)
		elseif cid == 226308 then--Vile'rel
			timerRespiteCD:Start(5-delay, guid)--Will be cast at either 5 or 17, not sure what causes difference
			timerTerrifyCD:Start(17-delay, guid)
		end
	end

	function mod:OnCombatStart(delay)
		table.wipe(castsPerGUID)
		self.vb.activeBossGUID = "unknown"
		berserkTimer:Start(420-delay)
		self:RegisterBossUnitScan(2)
	end

	function mod:OnCombatEnd()

	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 464347 then
			timerSunderArmorCD:Start(self:IsHeroic() and 30 or 17, args.sourceGUID)
		elseif spellId == 464348 then
			timerMortalStrikeCD:Start(nil, args.sourceGUID)
		elseif spellId == 464358 then
			timerRendCD:Start(nil, args.sourceGUID)
		elseif spellId == 464359 then
			timerRampageCD:Start(nil, args.sourceGUID)
			if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
				warnRampage:Show()
				warnRampage:Play("defensive")
			end
		elseif spellId == 464361 then
			timerRecklessnessCD:Start(nil, args.sourceGUID)
		elseif spellId == 464331 and self.vb.activeBossGUID == args.sourceGUID then
			timerShadowBoltVolleyCD:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then--Count interrupt, so cooldown is not checked
				warnShadowBoltVolley:Show(args.sourceName)
				warnShadowBoltVolley:Play("kickcast")
			end
		elseif spellId == 464363 and self.vb.activeBossGUID == args.sourceGUID then
			--timerMagmaBoltCD:Start(nil, args.sourceGUID)
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then--Count interrupt, so cooldown is not checked
				warnMagmaBolt:Show(args.sourceName)
				warnMagmaBolt:Play("kickcast")
			end
		elseif spellId == 464334 then
			if not castsPerGUID[args.sourceGUID] then
				castsPerGUID[args.sourceGUID] = 0
			end
			castsPerGUID[args.sourceGUID] = castsPerGUID[args.sourceGUID] + 1
			local count = castsPerGUID[args.sourceGUID]
			if count == 1 then--Volley is suspended until all 4 felguard casts complete
				timerShadowBoltVolleyCD:Stop()
			elseif count == 4 then--Done casting felguards
				--Even starting here is iffy since technically he just casts volley immediately after last felguard interrupt
				timerShadowBoltVolleyCD:Start(2.4)
			end
			if self:CheckInterruptFilter(args.sourceGUID, false, false) then--Count interrupt, so cooldown is not checked
				warnSummonFelguard:Show(args.sourceName, count)
				if count < 6 then
					warnSummonFelguard:Play("kick"..count.."r")
				else
					warnSummonFelguard:Play("kickcast")
				end
			end
		elseif spellId == 464367 then
			timerFireNovaCD:Start(nil, args.sourceGUID)
			--Delete redundant table creation if spell summon is in CLEU
			if not castsPerGUID[args.sourceGUID] then
				castsPerGUID[args.sourceGUID] = 0
			end
			castsPerGUID[args.sourceGUID] = castsPerGUID[args.sourceGUID] + 1
			local count = castsPerGUID[args.sourceGUID]
			if self:CheckInterruptFilter(args.sourceGUID, false, false) then--Count interrupt, so cooldown is not checked
				warnFireNova:Show(args.sourceName, count)
				if count < 6 then
					warnFireNova:Play("kick"..count.."r")
				else
					warnFireNova:Play("kickcast")
				end
			end
		elseif spellId == 464333 then
			timerBanishCD:Start(nil, args.sourceGUID)
		elseif spellId == 469628 then
			warnSmokeBomb:Show()
			--timerSmokeBombCD:Start(nil, args.sourceGUID)--Only cast once per rotation
		elseif spellId == 469636 then
			warnSummonFireElemental:Show()
			warnSummonFireElemental:Play("killmob")
			--timerSummonFireElementalCD:Start(nil, args.sourceGUID)--Only cast once per rotation
		elseif spellId == 464341 then
			warnBitterCold:Show()
			warnBitterCold:Play("scatter")
			--timerBitterColdCD:Start(nil, args.sourceGUID)--Only cast once per rotation
		elseif spellId == 469711 then
			warnTerrify:Show()
			timerTerrifyCD:Start(nil, args.sourceGUID)
		elseif spellId == 469723 then
		--	timerMindTorrentCD:Start(nil, args.sourceGUID)
			timerTerrifyCD:Stop(args.sourceGUID)
			timerTerrifyCD:Start(self:IsHeroic() and 16.2 or 14.1, args.sourceGUID)--Mind Torent resets Terrify timer
		elseif spellId == 465652 then
			self:BossTargetScanner(args.sourceGUID, "BladestormTarget", 0.1, 6)
			timerBladestormCD:Start(self:IsHeroic() and 30 or 37.6, args.sourceGUID)
			timerMortalStrikeCD:Stop(args.sourceGUID)
			timerSunderArmorCD:Stop(args.sourceGUID)
			--Bladestorm resets his other ability timers
			timerMortalStrikeCD:Start(12.1, args.sourceGUID)
			timerSunderArmorCD:Start(18.2, args.sourceGUID)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 464353 then
			warnFanofKnives:Show()
			timerFanofKnivesCD:Start(nil, args.sourceGUID)
		elseif spellId == 464344 then
			timerRespiteCD:Start(nil, args.sourceGUID)
		elseif spellId == 464337 then
			timerBlizzardCD:Start(nil, args.sourceGUID)
		end
	end

	function mod:SPELL_SUMMON(args)
		local spellId = args.spellId
		if spellId == 464366 then
			--timerFireNovaCD:Start(nil, args.destGUID)
			if not castsPerGUID[args.destGUID] then
				castsPerGUID[args.destGUID] = 0
			end
			if self.Options.SetIconOnFireElemental then
				self:ScanForMobs(args.destGUID, 2, 4, 1, nil, 12, "SetIconOnFireElemental", nil, nil, true, true)
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 464347 then
			local amount = args.amount or 1
			--local _, _, _, _, _, expireTime = DBM:UnitDebuff("player", spellId)
			--local remaining
			--if expireTime then
			--	remaining = expireTime-GetTime()
			--end
			--if (not remaining or remaining and remaining < 6.1) and not UnitIsDeadOrGhost("player") then
			--	warnSunderArmorTaunt:Show(args.destName)
			--	warnSunderArmorTaunt:Play("tauntboss")
			--else
			warnSunderArmor:Show(args.destName, amount)
			--end
		elseif spellId == 464348 then
			warnMortalStrike:Show(args.destName)
		elseif spellId == 464358 then
			warnRend:Show(args.destName)
		elseif spellId == 464361 then
			warnRecklessness:Show(args.destName)
		elseif spellId == 464333 and self:CheckDispelFilter("magic") then
			warnBanish:Show(args.destName)
			warnBanish:Play("dispelnow")
		elseif spellId == 464356 and args:IsDestTypeHostile() then
			if self:IsTanking("player", nil, nil, true, args.destGUID) then
				warnSmokeBombMove:Show()
				warnSmokeBombMove:Play("moveboss")
			end
		elseif spellId == 464362 and self:CheckDispelFilter("magic") then
			warnMagmaBurn:Show(args.destName)
			warnMagmaBurn:Play("dispelnow")
		elseif spellId == 464337 then
			if args:IsPlayer() then
				warnBlizzardMoveAway:Show()
				warnBlizzardMoveAway:Play("runout")
				yellBlizzard:Yell()
				yellBlizzardFades:Countdown(spellId)
			else
				warnBlizzard:Show(args.destName)
			end
		elseif spellId == 464340 then
			if args:IsPlayer() then
				yellBitterCold:Yell()
				yellBitterColdFades:Countdown(spellId)
			end
		elseif spellId == 464344 then
			warnRespite:Show(args.destName)
			warnRespite:Play("attackshield")
		elseif spellId == 469711 and self:CheckDispelFilter("magic") then
			warnTerrifyDispel:Show(args.destName)
			warnTerrifyDispel:Play("dispelnow")
		elseif spellId == 469723 then
			if args:IsPlayer() then
				warnMindTorrentMoveTo:Show(DBM_COMMON_L.ALLIES)
				warnMindTorrentMoveTo:Play("gathershare")
				yellMindTorrent:Yell()
			else
				warnMindTorrent:Show(args.destName)
			end
		elseif spellId == 464371 then--Corporeal
			self.vb.activeBossGUID = args.destGUID
			castsPerGUID[args.destGUID] = 0--Always wipe table/count on activation again
			if self:AntiSpam(5, 1) then
				self.vb.corpIcon = 1
			end
			if self.Options.SetIconOnCorp then
				self:ScanForMobs(args.destGUID, 2, self.vb.corpIcon, 1, nil, 6, "SetIconOnCorp", nil, nil, true, true)
			end
			self.vb.corpIcon = self.vb.corpIcon + 1
			local cid = self:GetCIDFromGUID(args.destGUID)
			--226307 Anger'rel, 226310/doomrel, 226309/doperel, 226313/gloomrel, 226311/haterel, 226312/seethrel, 226308/vilerel
			if cid == 226310 then--Doom'rel
				--timerBanishCD:Start(1, args.destGUID)--1-5
				timerSummonFelguardCD:Start(self:IsHeroic() and 14.5 or 18, args.destGUID)--18-19
			elseif cid == 226309 then--Dope'rel
				--timerFanofKnivesCD:Start(1, args.destGUID)--Used immediately
				timerSmokeBombCD:Start(self:IsHeroic() and 14.5 or 18.2, args.destGUID)
			elseif cid == 226311 then--Hate'rel
				timerSummonFireElementalCD:Start(self:IsHeroic() and 13.7 or 18, args.destGUID)
			elseif cid == 226312 then--Seeth'rel
				timerBitterColdCD:Start(18.2, args.destGUID)--Seems same in all
			elseif cid == 226308 then--Vile'rel
				timerTerrifyCD:Stop(args.destGUID)
				if self:IsHeroic() then
					--Terrify rolls over on heroic
					timerMindTorrentCD:Start(15, args.destGUID)
				else
					timerTerrifyCD:Stop(args.destGUID)
					timerTerrifyCD:Start(7.8, args.destGUID)--restarts only on non heroic
					timerMindTorrentCD:Start(20, args.destGUID)
				end
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 464371 then--Corporeal
			local cid = self:GetCIDFromGUID(args.destGUID)
			--226307 Anger'rel, 226310/doomrel, 226309/doperel, 226313/gloomrel, 226311/haterel, 226312/seethrel, 226308/vilerel
			if cid == 226310 then--Doom'rel
				timerBanishCD:Stop(args.destGUID)
				timerSummonFelguardCD:Stop(args.destGUID)
			elseif cid == 226309 then--Dope'rel
				timerFanofKnivesCD:Stop(args.destGUID)
				timerSmokeBombCD:Stop(args.destGUID)
			elseif cid == 226311 then--Hate'rel
				timerSummonFireElementalCD:Stop(args.destGUID)
			elseif cid == 226312 then--Seeth'rel
				timerBitterColdCD:Stop(args.destGUID)
			elseif cid == 226308 then--Vile'rel
				timerTerrifyCD:Stop(args.destGUID)
				timerMindTorrentCD:Stop(args.destGUID)
			end
		elseif spellId == 464337 then
			if args:IsPlayer() then
				yellBlizzardFades:Cancel()
			end
		elseif spellId == 464340 then
			if args:IsPlayer() then
				yellBitterColdFades:Cancel()
			end
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if (spellId == 464350 or spellId == 464339) and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

	--[[
	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 231410 then--Fire Elemental
			timerFireNovaCD:Stop(args.destGUID)
		end
	end
	--]]

	--[[
	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 74859 then

		end
	end
	--]]
end
