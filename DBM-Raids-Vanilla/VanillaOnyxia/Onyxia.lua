local mod	= DBM:NewMod("OnyxiaVanilla", "DBM-Raids-Vanilla", 7)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetCreatureID(10184)
mod:SetEncounterID(1084)
mod:SetUsedIcons(8)
mod:SetHotfixNoticeRev(20191122000000)--2019, 11, 22
mod:SetMinSyncRevision(20260522000000) -- 2026, May 22nd
mod:SetZone(249)

mod:RegisterCombat("combat_yell", L.YellP1)
if DBM:IsRestricted() then
	mod:SetModelID(8570)

	--NOTES. Onyxia is -1, warders are 61 and whelps are 56-57. Valid disambigutation for UNIT_SPELLCAST events
	--Level 61 elites are the warders and the Onyxian Lair Guards (267197) of the fight. These target cast events stay registered in the
	--zone outside combat, for the trash. Guards cast Ignite Weapon (1298437) and Blast Nova (1298428), both with secret spell IDs.
	--Combat logs: Ignite Weapon takes 1.984-2.019 s (61 casts), Blast Nova 4.988-5.021 s (28 casts), so a cast still running after 2.1 s is Blast Nova.
	mod:RegisterSafeEvents(
		"UNIT_SPELLCAST_START target",
		"UNIT_SPELLCAST_CHANNEL_START target"
	)
	--Deep Breath is a 5 s cast (Breath, 1297517 on Forever). Its emote follows the cast start by 0.20-0.22 s (6 of 6 breaths in 3 logs)
	local warnBreath				= mod:Warning({type = "dodgecount", spellId = 17086, color = 3, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn17086dodgecount"})
	local timerBreath				= mod:NewCastTimer(4.8, 17086, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON, nil, 1, 5)
	local warnBlastNova				= mod:Warning({type = "spell", spellId = 1298428, color = 2, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn1298428spell"})

	mod:AddBoolOption("WarnTargetCasts", true, "announce")

	mod:AddAuraSoundOption(22686, true, 22686, 1, 1, "fearyou", 19, 0)--Bellowing Roar

	mod.vb.breathCount = 0

	function mod:OnLimitedCombatStart(delay)
		self.vb.breathCount = 0
		self:RegisterShortTermEvents(true, "CHAT_MSG_MONSTER_EMOTE")
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	local UnitLevel, UnitClassification, UnitIsEnemy, UnitCastingInfo = UnitLevel, UnitClassification, UnitIsEnemy, UnitCastingInfo

	local function isElite61()
		return UnitLevel("target") == 61 and UnitClassification("target") == "elite" and UnitIsEnemy("player", "target")
	end

	--castBarID is public; it also tells whether the target is still the same unit
	local function checkBlastNova(castBarID)
		if select(10, UnitCastingInfo("target")) == castBarID then
			warnBlastNova:Show()
			warnBlastNova:Play("runout")
		end
	end

	function mod:UNIT_SPELLCAST_START(_, _, spellID)
		if not isElite61() then return end
		if self.Options.WarnTargetCasts then
			DBM:AddSecretGenericWarning("target", spellID, nil, true, false)
		end
		if warnBlastNova.option and self.Options[warnBlastNova.option] then
			local castBarID = select(10, UnitCastingInfo("target"))
			if not self:issecretvalue(castBarID) and castBarID then
				self:Schedule(2.1, checkBlastNova, castBarID)
			end
		end
	end

	function mod:UNIT_SPELLCAST_CHANNEL_START(_, _, spellID)
		if self.Options.WarnTargetCasts and isElite61() then
			DBM:AddSecretGenericWarning("target", spellID, nil, true, false)
		end
	end

	--can't check message itself, but it's only event on fight that triggers this emote so it's a guarenteed breath
	--Unless they release onyxia whelp pet on forever (which also does emote)
	function mod:CHAT_MSG_MONSTER_EMOTE()
		if not self:AntiSpam(10, 1) then return end
		self.vb.breathCount = self.vb.breathCount + 1
		warnBreath:Show(self.vb.breathCount)
		warnBreath:Play("breathsoon")
		timerBreath:Start()
	end
else

	--[[
	(ability.id = 17086 or ability.id = 18351 or ability.id = 18500 or ability.id = 18564 or ability.id = 18576 or ability.id = 17086 or ability.id = 18596 or ability.id = 18609 or ability.id = 18617 or ability.id = 18435 or ability.id = 18431) and type = "begincast"
	--]]
	--https://classic.wowhead.com/spell=17646/summon-onyxia-whelp
	--TODO, if blizzard makes classic wrath and this mod is used as foundation, remove the deep breath emote trigger (because pet added in wrath breaks it)
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 17086 18351 18392 18435 18431 18500 18564 18584 18576 18596 18609 18617",
		"SPELL_CAST_SUCCESS 19633",
		"SPELL_DAMAGE 15847",
		"UNIT_DIED",
		"LOADING_SCREEN_DISABLED",
		"CHAT_MSG_MONSTER_YELL"
	)

	--Todo, adds stuff (if they exist) with classic IDs
	--Regular Warnings
	--local warnWhelpsSoon		= mod:Warning({type = "text", text = "WarnWhelpsSoon", color = 0, icon = 69004})
	local warnFireball			= mod:Warning({type = "target", spellId = 18392, color = 1, optionDefault = false, noFilter = true, legacyOption = "announce18392target"})
	local warnWingBuffet		= mod:Warning({type = "spell", spellId = 18500, color = 1, optionDefault = "Tank", optionVersion = 1, legacyOption = "announce18500spell1"})
	local warnKnockAway			= mod:Warning({type = "target", spellId = 19633, color = 1, optionDefault = false, noFilter = true, legacyOption = "announce19633target"})
	local warnPhase 			= mod:Warning({type = "stagechange", spellId = 0, color = 1, voiceVersion = 2, legacyOption = "announce0stagechange"})
	local warnPhase2Soon		= mod:Warning({type = "prestage", spellId = 2, color = 1, legacyOption = "announce2prestage"})
	local warnPhase3Soon		= mod:Warning({type = "prestage", spellId = 3, color = 1, legacyOption = "announce3prestage"})

	--Special Warnings
	local warnBellowingRoar		= mod:Warning({type = "spell", spellId = 18431, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn18431spell"})
	local warnBreath				= mod:Warning({type = "spell", spellId = 17086, color = 3, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn17086spell"})
	local yellFireball				= mod:NewYell(18392)
	--local warnBlastNova			= mod:Warning({type = "run", spellId = 68958, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, legacyOption = "SpecWarn68958run"})
	--local warnAdds					= mod:Warning({type = "adds", spellId = 68959, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, legacyOption = "SpecWarn68959adds"})

	local timerFlameBreathCD	= mod:NewVarTimer("v9.7-35.6", 18435, nil, "Tank|Healer", 3, 5)
	local timerBreath			= mod:NewCastTimer(5, 17086, nil, nil, nil, 2)
	local timerRoarCD			= mod:NewVarTimer("v9.7-58.3", 18431, nil, nil, nil, 2)
	local timerWingBuffetCD		= mod:NewVarTimer("v17.8-32.4", 18500, nil, "Tank", nil, 2)

	--local timerWhelps			= mod:NewTimer(105, "TimerWhelps", 10697, nil, nil, 1)
	--local timerBigAddCD			= mod:NewAddsTimer(44.9, 68959, nil, "-Healer")

	-- First Deep Breath is on a fixed timer in SoD
	local warnBreathSoon
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		warnBreathSoon = mod:Warning({type = "soon", spellId = 17086, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn17086soon"})
	end

	mod:AddBoolOption("SoundWTF3", true, "sound")
	mod:AddSetIconOption("SetIconOnFireball", 18392, true, 0, {8})

	--mod.vb.whelpsCount = 0

	function mod:OnCombatStart()
		self:SetStage(1)
		warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(1))
		timerFlameBreathCD:Start("v11.3-28.5")
		timerWingBuffetCD:Start("v11.3-24.5")
		self:RegisterShortTermEvents(
			"UNIT_HEALTH"
		)
		if self.Options.SoundWTF3 then
			DBM:PlaySoundFile("Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\dps-very-very-slowly.ogg")
			self:Schedule(20, DBM.PlaySoundFile, DBM, "Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\hit-it-like-you-mean-it.ogg")
			self:Schedule(30, DBM.PlaySoundFile, DBM, "Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\now-hit-it-very-hard-and-fast.ogg")
		end
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end
	--[[
	--70, 60,
	function mod:Whelps()--Not right, need to fix
		if self:IsInCombat() then
			self.vb.whelpsCount = self.vb.whelpsCount + 1
			timerWhelps:Start()
			warnWhelpsSoon:Schedule(60)
			self:ScheduleMethod(70, "Whelps")
		end
	end
	--]]

	function mod:FireballTarget(targetname, uId)
		if not targetname then return end
		if self.Options.SetIconOnFireball then
			self:SetIcon(targetname, 8, 3)
		end
		warnFireball:Show(targetname)
		if targetname == UnitName("player") then
			yellFireball:Yell()
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(17086, 18351, 18564, 18576, 18584, 18596, 18609, 18617) and args:IsSrcTypeHostile() then
			timerBreath:Start()
			if self:AntiSpam(8, 1) then
				warnBreath:Show()
				warnBreath:Play("breathsoon")
			end
		elseif args:IsSpell(18435) and args:IsSrcTypeHostile() then
			timerFlameBreathCD:Start()
		elseif args:IsSpell(18431) and args:IsSrcTypeHostile() then
			timerRoarCD:Start()
			if self:AntiSpam(3, 3) then
				warnBellowingRoar:Show()
				warnBellowingRoar:Play("fearsoon")
			end
		elseif args:IsSpell(18500) and args:IsSrcTypeHostile() then
			warnWingBuffet:Show()
			timerWingBuffetCD:Start()
		elseif args:IsSpell(18392) and args:IsSrcTypeHostile() and self:AntiSpam(3, 2) then
			self:BossTargetScanner(args.sourceGUID, "FireballTarget", 0.3, 6)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(19633) and args:IsSrcTypeHostile() then
			warnKnockAway:Show(args.destName)
		end
	end

	do
		local tailSweep = DBM:GetSpellName(15847)--Classic Note
		function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
			if (spellId == 15847 or spellName == tailSweep) and destGUID == UnitGUID("player") and self.Options.SoundWTF3 then -- Tail Sweep
				DBM:PlaySoundFile("Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\watch-the-tail.ogg")
			end
		end
	end

	function mod:UNIT_DIED(args)
		if self:IsInCombat() and args:IsPlayer() and self.Options.SoundWTF3 then
			DBM:PlaySoundFile("Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\thats-a-fucking-fifty-dkp-minus.ogg")
		end
	end

	-- Looks like SoD has a scripted Breath in Phase 2, pretty cool, avoids the boring fights where this never happens
	-- "<169.88 22:13:32> [CHAT_MSG_MONSTER_YELL] This meaningless exertion bores me. I'll incinerate you all from above!#Onyxia#####0#0##0#1673#nil#0#false#false#false#false",
	-- "<199.08 22:14:01> [CHAT_MSG_MONSTER_EMOTE] %s takes in a deep breath...#Onyxia#####0#0##0#1701#nil#0#false#false#false#false",
	-- +29.2s
	-- "<342.34 22:48:04> [CHAT_MSG_MONSTER_YELL] This meaningless exertion bores me. I'll incinerate you all from above!#Onyxia#####0#0##0#1088#nil#0#false#false#false#false",
	-- "<371.51 22:48:33> [CHAT_MSG_MONSTER_EMOTE] %s takes in a deep breath...#Onyxia#####0#0##0#1118#nil#0#false#false#false#false",
	-- +29.17s
	-- "<238.47 23:00:39> [CHAT_MSG_MONSTER_YELL] This meaningless exertion bores me. I'll incinerate you all from above!#Onyxia#####0#0##0#1891#nil#0#false#false#false#false",
	-- "<267.59 23:01:09> [CHAT_MSG_MONSTER_EMOTE] %s takes in a deep breath...#Onyxia#####0#0##0#1914#nil#0#false#false#false#false",
	-- +29.12s

	function mod:CHAT_MSG_MONSTER_YELL(msg)
		if msg == L.YellP2 or msg:find(L.YellP2) then
			self:SendSync("Phase", 2)
		elseif msg == L.YellP3 or msg:find(L.YellP3) then
			self:SendSync("Phase", 3)
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetStage(1) and self:GetUnitCreatureId(uId) == 10184 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.70 then
			self:SendSync("Phase", 1.5)
		elseif self:GetStage(2) and self:GetUnitCreatureId(uId) == 10184 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.45 then
			self:SendSync("Phase", 2.5)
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
				if phase == 1.5 then
					warnPhase2Soon:Show()
				elseif phase == 2 then
					warnPhase:Play("ptwo")
					timerWingBuffetCD:Stop()
					timerFlameBreathCD:Stop()
					--self.vb.whelpsCount = 0
					--timerBigAddCD:Start(65)
					--timerNextDeepBreath:Start(67)
					--self:ScheduleMethod(5, "Whelps")
					if self.Options.SoundWTF3 then
						self:Unschedule(DBM.PlaySoundFile, DBM)
						DBM:PlaySoundFile("Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\i-dont-see-enough-dots.ogg")
						self:Schedule(10, DBM.PlaySoundFile, DBM, "Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\throw-more-dots.ogg")
						self:Schedule(18, DBM.PlaySoundFile, DBM, "Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\whelps-left-side-even-side-handle-it.ogg")
					end
					if DBM:IsSeasonal("SeasonOfDiscovery") then
						-- Starts casting 29.1 seconds after phase change (small diff likely due to rp walk), 5 sec cast time
						timerBreath:Start(29.1 + 5)
						-- This is likely going to be the only Deep Breath that happens and the only one where we have an exact timing, so make sure everyone is as prepared as possible
						-- with an extra special warning before the cast even starts
						warnBreathSoon:Schedule(25)
					end
				elseif phase == 2.5 then
					warnPhase3Soon:Show()
					if self.Options.SoundWTF3 then
						self:Unschedule(DBM.PlaySoundFile, DBM)
					end
				elseif phase == 3 then
					warnPhase:Play("pthree")
					--self:UnscheduleMethod("Whelps")
					--timerWhelps:Stop()
					--timerNextDeepBreath:Stop()
					--timerBigAddCD:Stop()
					--warnWhelpsSoon:Cancel()
					if self.Options.SoundWTF3 then
						self:Unschedule(DBM.PlaySoundFile, DBM)
						self:Schedule(15, DBM.PlaySoundFile, DBM, "Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\dps-very-very-slowly.ogg")
						self:Schedule(35, DBM.PlaySoundFile, DBM, "Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\hit-it-like-you-mean-it.ogg")
						self:Schedule(45, DBM.PlaySoundFile, DBM, "Interface\\AddOns\\DBM-Raids-Vanilla\\VanillaOnyxia\\sounds\\now-hit-it-very-hard-and-fast.ogg")
					end
				end
			end
		end
	end

	function mod:ShowSoundWarning()
		-- Ugly option handling because default mod options are all per character
		local globalOptions = DBMRaidsVanilla_AllSavedVars["global-options"] or {}
		DBMRaidsVanilla_AllSavedVars["global-options"] = globalOptions
		if not globalOptions.OnyxiaSoundWarningShown then
			mod:AddMsg(L.SoDWarning:format((GetInstanceInfo())))
			DBM:PlaySoundFile(567458) -- "Ding"
			globalOptions.OnyxiaSoundWarningShown = true
		end
	end

	function mod:ShowSoundWarningDelayed()
		-- SoD players might not be used to DBM's fun sounds here, let's add a message for them
		-- Only trigger when entering Onyxia's Lair on SoD
		if select(8, GetInstanceInfo()) == 249 and DBM:IsSeasonal("SeasonOfDiscovery") then
			self:ScheduleMethod(4, "ShowSoundWarning")
		end
	end

	mod.OnInitialize = mod.ShowSoundWarningDelayed
	mod.LOADING_SCREEN_DISABLED = mod.ShowSoundWarningDelayed
end
