if not DBM:IsSeasonal("SeasonOfDiscovery") then return end
local mod	= DBM:NewMod("AvatarofHakkarSoD", "DBM-Raids-Vanilla", 8)
local L		= mod:GetLocalizedStrings()
mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(221394)--221426 Rituals on engage, 221396 Hakkari Bloodkeeper
mod:SetEncounterID(2956)
--mod:SetUsedIcons(8)
mod:SetHotfixNoticeRev(20240405000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(109)
mod:RegisterCombat("combat")
mod:SetMinCombatTime(20)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	-- IsEncounterInProgress() only becomes active ~15 seconds after ENCOUNTER_START
	-- This isn't a real problem unless you don't immediately engage the summoners, but the unit test trips over this because the log was recorded by a healer
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 443940 443990 444050 444039 444253 444046 444132",
		"SPELL_CAST_SUCCESS 443964 444761",
		"SPELL_AURA_APPLIED 443964 444039 444255 444165 444046 443953"
	--	"SPELL_AURA_APPLIED_DOSE"
	)
	--[[
	(ability.id = 443940 or ability.id = 443990 or ability.id = 444050 or ability.id = 444039 or ability.id = 444253 or ability.id = 444046 or ability.id = 444132) and type = "begincast"
	 or ability.id = 443964 and type = "cast"
	 or (source.type = "NPC" and source.firstSeen = timestamp) or (target.type = "NPC" and target.firstSeen = timestamp)
	--]]
	--Regular Warnings
	local warnBubblingBlood				= mod:Warning({type = "spell", spellId = 443940, color = 1, legacyOption = "announce443940spell"})
	local warnSpiritChains				= mod:Warning({type = "target", spellId = 443975, color = 2, noFilter = true, legacyOption = "announce443975target"})
	local warnBloodNova					= mod:Warning({type = "count", spellId = 444050, color = 1, optionDefault = false, legacyOption = "announce444050count"})--Every 8 seconds, opt in instead of opt out
	local warnInsanity					= mod:Warning({type = "target", spellId = 444039, color = 2, noFilter = true, legacyOption = "announce444039target"})
	local warnCorruptedBlood			= mod:Warning({type = "target", spellId = 444253, color = 3, noFilter = true, legacyOption = "announce444253target"})--Initial Boss application
	local warnCorruptedBloodSpread		= mod:Warning({type = "targetsource", spellId = 444253, color = 3, noFilter = true, legacyOption = "announce444253targetsource"})--Jumps between players
	local warnCurseofTongues			= mod:Warning({type = "target", spellId = 444046, color = 2, optionDefault = "RemoveCurse", noFilter = true, legacyOption = "announce444046target"})
	local warnDrainBlood				= mod:Warning({type = "count", spellId = 444132, color = 2, legacyOption = "announce444132count"})--Cast
	local warnSkeletal					= mod:Warning({type = "target", spellId = 444165, color = 2, optionDefault = false, optionVersion = 2, noFilter = true, legacyOption = "announce444165target2"})--Drain Blood Targets
	--Special Warnings
	local warnSpiritChainsMoveAway			= mod:Warning({type = "moveaway", spellId = 443975, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn443975moveaway"})
	local yellSpiritChains				= mod:NewYell(443975)
	local warnFrightsomeHowl		= mod:Warning({type = "interrupt", spellId = 443990, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn443990interrupt"})
	local warnCorruptedBloodMoveAway		= mod:Warning({type = "moveaway", spellId = 444253, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn444253moveaway"})
	local yellCorruptedBlood			= mod:NewYell(444253)
	local warnCurseofTonguesYou		= mod:Warning({type = "you", spellId = 444046, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn444046you"})
	local warnDrainBloodMoveTo			= mod:Warning({type = "moveto", spellId = 444132, color = 1, special = true, voiceVersion = 2, voice = "movetotank", legacyOption = "SpecWarn444132moveto"})
	local warnSkeletalYou				= mod:Warning({type = "you", spellId = 444165, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn444165you"})
	local warnGTFO					= mod:Warning({type = "gtfo", spellId = 443953, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn443953gtfo"})
	local timerBubblingBloodCD			= mod:NewCDTimer(9.7, 443940, nil, nil, nil, 3)
	local timerSpiritChainsCD			= mod:NewCDTimer(16.2, 443975, nil, nil, nil, 3)
	local timerFrightsomeHowlCD			= mod:NewCDTimer(16.2, 443990, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerBloodNovaCD				= mod:NewCDCountTimer(6.5, 444050, nil, false, nil, 2)
	local timerInsanityCD				= mod:NewCDCountTimer(27.5, 444039, nil, nil, nil, 3)--27.5-30.3
	local timerCorruptedBloodCD			= mod:NewCDCountTimer(16.2, 444253, nil, nil, nil, 3)
	local timerCurseofTonguesCD			= mod:NewCDCountTimer(32.3, 444046, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerDrainBloodCD				= mod:NewCDCountTimer(34, 444132, nil, nil, nil, 2)
	mod.vb.novaCount = 0
	mod.vb.curseCount = 0
	mod.vb.drainCount = 0
	mod.vb.corruptedCount = 0
	mod.vb.insanityCount = 0
	function mod:OnCombatStart(delay)
		self:SetStage(1)
		self.vb.novaCount = 0
		self.vb.curseCount = 0
		self.vb.drainCount = 0
		self.vb.corruptedCount = 0
		self.vb.insanityCount = 0
		timerBubblingBloodCD:Start(20.6)
		timerSpiritChainsCD:Start(25.5)
		timerFrightsomeHowlCD:Start(31.9)
	end
	function mod:SPELL_CAST_START(args)
		if args:IsSpell(443940) then
			warnBubblingBlood:Show()
			timerBubblingBloodCD:Start()
		elseif args:IsSpell(443990) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnFrightsomeHowl:Show(args.sourceName)
				warnFrightsomeHowl:Play("kickcast")
			end
		elseif args:IsSpell(444050) then
			self.vb.novaCount = self.vb.novaCount + 1
			warnBloodNova:Show(self.vb.novaCount)
			timerBloodNovaCD:Start(nil, self.vb.novaCount+1)
		elseif args:IsSpell(444039) then
			self.vb.insanityCount = self.vb.insanityCount + 1
			timerInsanityCD:Start(nil, self.vb.insanityCount+1)
		elseif args:IsSpell(444253) then
			self.vb.corruptedCount = self.vb.corruptedCount + 1
			timerCorruptedBloodCD:Start(nil, self.vb.corruptedCount+1)
		elseif args:IsSpell(444046) then
			self.vb.curseCount = self.vb.curseCount + 1
			timerCurseofTonguesCD:Start(nil, self.vb.curseCount+1)
		elseif args:IsSpell(444132) then
			self.vb.drainCount = self.vb.drainCount + 1
			if DBM:UnitDebuff("player", 444255) then
				warnDrainBloodMoveTo:Show(DBM_COMMON_L.FRONT)--Or also say "tank?" (DBM_COMMON_L.TANK)
				warnDrainBloodMoveTo:Play("movetotank")
			else
				warnDrainBlood:Show(self.vb.drainCount)
			end
			timerDrainBloodCD:Start(nil, self.vb.drainCount+1)
		end
	end
	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(443964) then
			timerSpiritChainsCD:Start()
		elseif args:IsSpell(444761) then--Hakkar
			self:SetStage(2)
			timerBubblingBloodCD:Stop()
			timerSpiritChainsCD:Stop()
			--timerFrightsomeHowlCD:Stop()
			timerBloodNovaCD:Start(6.4, 1)
			timerInsanityCD:Start(12.9, 1)
			timerCorruptedBloodCD:Start(16.1, 1)
			timerCurseofTonguesCD:Start(19.4, 1)
			timerDrainBloodCD:Start(25.9, 1)
		end
	end
	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(443964) then
			warnSpiritChains:Show(args.destName)
			if args:IsPlayer() then
				warnSpiritChainsMoveAway:Show()
				warnSpiritChainsMoveAway:Play("scatter")
				yellSpiritChains:Yell()
			end
		elseif args:IsSpell(444039) then
			warnInsanity:Show(args.destName)
		elseif args:IsSpell(444255) then
			if args:GetSrcCreatureID() == 221394 then--Initial cast from boss
				warnCorruptedBlood:PreciseShow(2, args.destName)--Anywhere from .1 to 1.2 sec, but precise show uses count aggregation instead
			else--Spreads from players
				warnCorruptedBlood:CombinedShow(0.3, args.destName)
				if self:AntiSpam(3, "spread" .. args.sourceName) then
					warnCorruptedBloodSpread:Show(args.sourceName, args.destName)
				end
			end
			if args:IsPlayer() then
				warnCorruptedBloodMoveAway:Show()
				warnCorruptedBloodMoveAway:Play("scatter")
				yellCorruptedBlood:Yell()
			end
		elseif args:IsSpell(444046) then
			warnCurseofTongues:CombinedShow(0.3, args.destName)
			if args:IsPlayer() then
				warnCurseofTonguesYou:Show()
				warnCurseofTonguesYou:Play("targetyou")
			end
		elseif args:IsSpell(444165) then
			-- This can be spread across ~0.6 seconds if it hits the tank
			warnSkeletal:CombinedShow(0.7, args.destName)
			if args:IsPlayer() then
				warnSkeletalYou:Show()
				warnSkeletalYou:Play("targetyou")
			end
		elseif args:IsSpell(443953) then
			if args:IsPlayer() and self:AntiSpam(3, 1) then
				warnGTFO:Show(args.spellName)
				warnGTFO:Play("watchfeet")
			end
		end
	end
	--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
	--]]
	--[[
	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 411583 then--Replace Stand with Swim
			self:SendSync("PhaseChange")
		end
	end
	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "PhaseChange" and self:AntiSpam(30, 2) then
		end
	end
	--]]
end
