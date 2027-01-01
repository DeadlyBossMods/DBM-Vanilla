if not DBM:IsSeasonal("SeasonOfDiscovery") then return end
local mod	= DBM:NewMod("GrubbisSoD", "DBM-Raids-Vanilla", 9)
local L		= mod:GetLocalizedStrings()
mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(217280)--217956 Chomper, 217216 Grubbis Controller
mod:SetEncounterID(2925)
mod:SetHotfixNoticeRev(20240212000000)
mod:SetMinSyncRevision(20240313000000)
mod:SetZone(90)
mod:RegisterCombat("combat")
mod:SetWipeTime(30)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	--Combat drops between adds waves
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 436027 436100 436059",
		"SPELL_CAST_SUCCESS 435520 435525 435526 436168 435361 435362 435363",
	--	"SPELL_SUMMON 435832 435835",
		"SPELL_AURA_APPLIED 434941 3019 436074 434165 436027",
	--	"SPELL_AURA_APPLIED_DOSE",
		"SPELL_AURA_REMOVED 434941 436074 436027",
	--	"SPELL_PERIODIC_DAMAGE",
	--	"SPELL_PERIODIC_MISSED",
		"UNIT_DIED"
	)
	mod:RegisterEvents(
		"CHAT_MSG_MONSTER_SAY"
	)
	--NOTE: timers seem to be a sequence of sorts, but variable due to how fast you kill adds and such cause certain things activate no cooldown windows. Timers for this will need a large subset of data and may even involve counting add deaths to pause/unpause timers
	--In other words, do not code in random timers that look good from one log. that's not how fight works, outside of of petrify cause it's an add timer
	--TODO, obviously clean up staging even more with transcriptor and add initial adds timer for the RP at beginning
	--TODO, add auto add marking for ambushers and Pillagers in stage 2?
	--[[
	 (ability.id = 436027 or ability.id = 436100 or ability.id = 436059 or ability.id = 436074) and type = "begincast"
	 or (ability.id = 435520 or ability.id = 435525 or ability.id = 435526 or ability.id = 436168 or ability.id = 434168 or ability.id = 434927 or ability.id = 435361 or ability.id = 435362 or ability.id = 435363 or ability.id = 435832 or ability.id = 435835) and type = "cast"
	 or (target.id = 217956 or target.id = 217280) and type = "death"
	 or (ability.id = 434941 or ability.id = 436027 or ability.id = 436074) and (type = "applybuff" or type = "removebuff")
	 or ability.id = 434165
	 or (source.type = "NPC" and source.firstSeen = timestamp) or (target.type = "NPC" and target.firstSeen = timestamp)
	--]]
	--Stage 1/2
	local startTimer				= mod:NewCombatTimer(53)
	--Regular Warnings
	local warnEnrage				= mod:Warning({type = "target", spellId = 3019, color = 2, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce3019target"})
	local warnIrradiatedCloud		= mod:Warning({type = "spell", spellId = 434168, color = 2, legacyOption = "announce434168spell"})--Spawn
	local warnIrradiatedCloudTarget	= mod:Warning({type = "target", spellId = 434168, color = 2, legacyOption = "announce434168target"})
	--Special Warnings
	local warnIrradiatedCloudYou	= mod:Warning({type = "you", spellId = 434168, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn434168you"})--Clouds fixate on players
	local yellrradiatedCloud		= mod:NewYell(434168)
	--local warnGTFO					= mod:Warning({type = "gtfo", spellId = 438732, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn438732gtfo"})
	--Stage 3
	--Regular Warnings
	local warnToxicVigor			= mod:Warning({type = "target", spellId = 434941, color = 2, noFilter = true, legacyOption = "announce434941target"})
	local warnToxicVigorOver		= mod:Warning({type = "fades", spellId = 434941, color = 0, legacyOption = "announce434941fades"})
	local warnTroggRage				= mod:Warning({type = "target", spellId = 436074, color = 3, noFilter = true, legacyOption = "announce436074target"})
	local warnTroggRageOver			= mod:Warning({type = "fades", spellId = 436074, color = 0, legacyOption = "announce436074fades"})
	--Special Warnings
	local warnGrubbisMad		= mod:Warning({type = "count", spellId = 436027, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn436027count"})
	local warnRadiation			= mod:Warning({type = "dodge", spellId = 436059, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn436059dodge"})
	local warnPetrify			= mod:Warning({type = "interrupt", spellId = 436100, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn436100interrupt"})
	local warnAdds				= mod:Warning({type = "adds", spellId = 435832, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn435832adds"})
	--local timerAdds				= mod:NewAddsCustomTimer(30, 435832)--next wave based on previous wave defeat, so maybe mob death counting then starting timer for next wave on all dead?
	local timerGrubbisMad			= mod:NewBuffActiveTimer(5, 436027, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)--also no CD timer, far too variable. i think it does have a CD, but it also has many conditions that disable it?
	local timerPetrifyCD			= mod:NewCDTimer(22.6, 434941, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
	local timerToxicVigor			= mod:NewBuffActiveTimer(30, 436100, nil, nil, nil, 6)
	local timerTroggRage			= mod:NewBuffActiveTimer(10, 436074, nil, nil, nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)--CD was anywhere from 25-100, so no CD timer
	mod.vb.quakeCount = 0
	mod.vb.madCount = 0
	function mod:OnCombatStart(delay)
		self.vb.quakeCount = 0
		self.vb.madCount = 0
		self:SetStage(1)
		--Adds instantly on pull
	end
	-- First pull:
	-- "<175.97 22:16:56> [CHAT_MSG_MONSTER_SAY] There are still ventilation shafts actively spewing radioactive material throughout Gnomeregan.#Blastmaster Emi Shortfuse###Tandanu##0#0##0#10027#nil#0#false#false#false#false",
	-- "<213.53 22:17:33> [CHAT_MSG_MONSTER_SAY] Oh no! Tremors like these can only mean one thing...#Blastmaster Emi Shortfuse###Tandanu##0#0##0#10098#nil#0#false#false#false#false",
	-- "<219.90 22:17:40> [ENCOUNTER_START] 2925#Grubbis#198#10",
	-- "<226.85 22:17:47> [PLAYER_REGEN_DISABLED] +Entering combat!",
	-- "<229.53 22:17:49> [CLEU] SPELL_CAST_START#Player-5826-01FD20C7#Grasul##nil#17920#Searing Pain#nil#nil",
	-- always a bit difficult what to set such a timer to, do we want the timer to expire when mobs spawn or when they reach us?
	-- let's go for 229.53 as rough start time, that's our warlock tank casting searing pain on the first mob
	-- that's 53.56 seconds, but let's make it a bit shorter to a nice even 53 seconds.
	-- Pull after a wipe:
	-- RP starts with this instead on second attempt
	-- "<120.57 22:24:19> [CHAT_MSG_MONSTER_SAY] Oh no! Tremors like these can only mean one thing...#Blastmaster Emi Shortfuse###Tandanu##0#0##0#10783#nil#0#false#false#false#false",
	-- "<126.52 22:24:25> [ENCOUNTER_START] 2925#Grubbis#198#10",
	-- "<133.85 22:24:32> [PLAYER_REGEN_DISABLED] +Entering combat!",
	-- "<135.76 22:24:34> [CLEU] SPELL_CAST_START#Player-5826-01FD20C7#Grasul##nil#17920#Searing Pain#nil#nil",
	-- ~15 seconds
	function mod:CHAT_MSG_MONSTER_SAY(msg)
		-- This is intentionally not a combat start trigger because it only triggers on the first pull.
		-- Using this as a combat start trigger would mess up kill time statistics because the first pull would get a huge penalty for the RP.
		-- I'm glad we managed to wipe on the first boss to figure this out :D
		if msg == L.FirstPull or msg:match(L.FirstPull) then
			self:SendSync("FirstPull")
		elseif msg == L.Pull or msg:match(L.Pull) then
			self:SendSync("Pull")
		end
	end
	function mod:SPELL_CAST_START(args)
		if args:IsSpell(436027) then
			self.vb.madCount = self.vb.madCount + 1
			warnGrubbisMad:Show(self.vb.madCount)
			warnGrubbisMad:Play("aesoon")
		elseif args:IsSpell(436100) then
			timerPetrifyCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnPetrify:Show(args.sourceName)
				warnPetrify:Play("kickcast")
			end
		elseif args:IsSpell(436059) then
			warnRadiation:Show()
			warnRadiation:Play("shockwave")
		end
	end
	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(435520, 435525, 435526) and self:AntiSpam(3, 1) then
			warnIrradiatedCloud:Show()
		elseif args:IsSpell(436168) then--Trogg Quake
			self:SetStage(0)--Auto increments stage to 2, and then 3 for quakes 1 and 2
			--Stage 1, initial cave opening and 3x waves
			--Stage 2, first quake breaking down second cave and 3x more waves
			--Stage 3, second quake and boss and his pet coming in, and then he also does 3x waves
			--https://www.wowhead.com/classic/spells/name-extended:grubbis?filter=21;2;11501
			--^scripts for reference
			if self:GetStage(3) then
				timerPetrifyCD:Start(6.8)--6.8-8 (small sample)
			end
		elseif args:IsSpell(435361, 435362, 435363) and self:AntiSpam(3, 2) then
			warnAdds:Show()
			warnAdds:Play("killmob")
		end
	end
	--[[
	--Use for future add marking stuff
	function mod:SPELL_SUMMON(args)
		if args:IsSpell(435832) then--Spawn Caverndeep Ambusher
	--		if self.Options.SetIconOnGoo then
	--			self:ScanForMobs(args.destGUID, 2, self.vb.gooIcon, 1, nil, 12, "SetIconOnGoo")
	--		end
		elseif args:IsSpell(435835) then--Spawn Caverndeep Pillager
	--		if self.Options.SetIconOnGoo then
	--			self:ScanForMobs(args.destGUID, 2, self.vb.gooIcon, 1, nil, 12, "SetIconOnGoo")
	--		end
		end
	end
	--]]
	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(434941) then
			warnToxicVigor:Show(args.destName)
			timerToxicVigor:Start()
		elseif args:IsSpell(3019) and args:IsDestTypeHostile() then
			warnEnrage:Show(args.destName)
		elseif args:IsSpell(436074) then
			warnTroggRage:Show(args.destName)
			timerTroggRage:Start()
		elseif args:IsSpell(436027) then
			timerGrubbisMad:Start()
		elseif args:IsSpell(434165) and self:AntiSpam(3, args.destName) then
			if args:IsPlayer() then
				warnIrradiatedCloudYou:Show()
				warnIrradiatedCloudYou:Play("targetyou")
				yellrradiatedCloud:Yell()
			else
				warnIrradiatedCloudTarget:Show(args.destName)
			end
		end
	end
	--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(434941) then
			warnToxicVigorOver:Show()
			timerToxicVigor:Stop()
		elseif args:IsSpell(436074) then
			warnTroggRageOver:Show()
			timerTroggRage:Stop()
		elseif args:IsSpell(436027) then
			timerGrubbisMad:Stop()
		end
	end
	--[[
	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 438732 and destGUID == UnitGUID("player") and self:AntiSpam(3, 4) then--Toxic Ventilation (assumed since it's the boss with vent mechanic)
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
	--]]
	function mod:UNIT_DIED(args)
		if self:GetCIDFromGUID(args.destGUID) == 217956 then--Can he die before boss?
			timerPetrifyCD:Stop()
		end
	end
	--[[
	--Most of these will likely be UNIT_SPELLCAST events and not in combat log, so not drycoding em yet
	--https://www.wowhead.com/classic/spells/name-extended:grubbis?filter=21;2;11501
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
	function mod:OnSync(msg)
		if msg == "FirstPull" then
			startTimer:Start()
		elseif msg == "Pull" and not startTimer:IsStarted() then
			startTimer:Start(15)
		end
	end
end
