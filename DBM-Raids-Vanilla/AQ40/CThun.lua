local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 2
else--retail or wrath classic and later
	catID = 1
end
local mod	= DBM:NewMod("CThun", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()
mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15589, 15727)
mod:SetEncounterID(717)
mod:SetHotfixNoticeRev(20200823000000)--2020, 8, 23
mod:SetZone(531)
mod:RegisterCombat("combat")
mod:SetWipeTime(25)
if DBM:IsRestricted() then
	mod:SetModelID(15787)
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 26134 341722",
		"SPELL_CAST_SUCCESS 26586",
		"SPELL_AURA_APPLIED 26476",
		"SPELL_AURA_REMOVED 26476",
		"UNIT_DIED"
	)
	--Regular Warnings
	local warnEyeTentacle			= mod:Warning({type = "text", text = "WarnEyeTentacle", color = 1, icon = 126})
	local warnClawTentacle			= mod:Warning({type = "text", text = "WarnClawTentacle2", color = 1, icon = 26391, optionDefault = false})
	local warnGiantEyeTentacle		= mod:Warning({type = "text", text = "WarnGiantEyeTentacle", color = 2, icon = 126})
	local warnGiantClawTentacle		= mod:Warning({type = "text", text = "WarnGiantClawTentacle", color = 2, icon = 26391})
	local warnPhase 				= mod:Warning({type = "stagechange", spellId = 0, color = 1, voiceVersion = 2, legacyOption = "announce0stagechange"})
	--Special Warnings
	local warnDarkGlare			= mod:Warning({type = "dodge", spellId = 26029, color = 3, special = true, voiceVersion = 2, voice = "laserrun", legacyOption = "SpecWarn26029dodge"})
	local warnWeakened			= mod:Warning({type = "text", text = "SpecWarnWeakened", color = 2, special = true, voiceVersion = 2, icon = "132212", voice = "targetchange"})
	local warnEyeBeam			= mod:Warning({type = "you", spellId = 26134, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn26134you"})
	local yellEyeBeam				= mod:NewYell(26134)
	local timerDarkGlareCD			= mod:NewNextTimer(86, 26029, nil, nil, nil, nil, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerDarkGlare			= mod:NewBuffActiveTimer(39, 26029, nil, nil, nil, nil, nil, DBM_COMMON_L.DEADLY_ICON)
	local timerEyeTentacle			= mod:NewTimer(45, "TimerEyeTentacle", 126, nil, nil, 1)
	local timerGiantEyeTentacle		= mod:NewTimer(60, "TimerGiantEyeTentacle", 126, nil, nil, 1)
	local timerClawTentacle			= mod:NewTimer(8, "TimerClawTentacle", 26391, nil, nil, 1) -- every 8 seconds
	local timerGiantClawTentacle	= mod:NewTimer(60, "TimerGiantClawTentacle", 26391, nil, nil, 1)
	local timerWeakened				= mod:NewTimer(45, "TimerWeakened", "132212", nil, nil, nil, DBM_COMMON_L.DAMAGE_ICON)
	mod:AddSetIconOption("SetIconOnEyeBeam", 26134, true, 0, {1})
	mod:AddInfoFrameOption(26476, true)
	local firstBossMod = DBM:GetModByName("AQ40Trash")
	local playersInStomach = {}
	local fleshTentacles, diedTentacles = {}, {}
	local fleshTentacleDeaths = 0
	local updateInfoFrame
	do
		local twipe, tsort = table.wipe, table.sort
		local lines = {}
		local sortedLines = {}
		local function addLine(key, value)
			-- sort by insertion order
			lines[key] = tostring(value)
			sortedLines[#sortedLines + 1] = key
		end
		updateInfoFrame = function()
			twipe(lines)
			twipe(sortedLines)
			--First, process players in stomach and gather tentacle information and debuff stacks
			for name in pairs(playersInStomach) do
				local uId = DBM:GetRaidUnitId(name, true)
				if uId then
					--First, display their stomach debuff stacks
					local spellName, _, count, _, _, _, _, _, _, _, _, _, _, _, _, count2 = DBM:UnitDebuff(uId, 26476)
					if spellName and (count or count2) then
						addLine(name, count2 or count)
					end
					--Also, process their target information for tentacles
					local targetuId = uId.."target"
					local guid = UnitGUID(targetuId)
					if guid and (mod:GetCIDFromGUID(guid) == 15802) and not diedTentacles[guid] then--Targetting Flesh Tentacle
						fleshTentacles[guid] = math.floor(UnitHealth(targetuId) / UnitHealthMax(targetuId) * 100)
					end
				end
			end
			--Now, show tentacle data after it's been updated from player processing
			local nLines = 0
			for _, health in pairs(fleshTentacles) do
				nLines = nLines + 1
				addLine(L.FleshTent .. " " .. nLines, health == 0 and DEAD or (health .. "%"))
			end
			return lines, sortedLines
		end
	end
	function mod:OnCombatStart()
		table.wipe(playersInStomach)
		table.wipe(fleshTentacles)
		table.wipe(diedTentacles)
		fleshTentacleDeaths = 0
		self:SetStage(1)
		warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(1))
		timerClawTentacle:Start()
		timerEyeTentacle:Start()
		timerDarkGlareCD:Start(48)
		self:ScheduleMethod(48, "DarkGlare")
	end
	function mod:OnCombatEnd(wipe, isSecondRun)
		table.wipe(playersInStomach)
		table.wipe(fleshTentacles)
		table.wipe(diedTentacles)
		--Only run on second run, to ensure trash mod has had enough time to update requiredBosses
		if not wipe and isSecondRun and firstBossMod.vb.firstEngageTime and firstBossMod.Options.SpeedClearTimer then
			if firstBossMod.vb.requiredBosses < 4 then
				DBM:AddMsg(L.NotValid:format(4 - firstBossMod.vb.requiredBosses .. "/3"))
			end
		end
	end
	function mod:DarkGlare()
		--ghost check, because if someone releases during encounter, this loop continues until they zone back in
		--We don't want to spam dark glare warnings while they are a ghost outside running back on a wipe
		if not UnitIsDeadOrGhost("player") then
			warnDarkGlare:Show()
			warnDarkGlare:Play("laserrun")--Or "watchstep" ?
		end
		timerDarkGlare:Start()
		timerDarkGlareCD:Start()
		self:ScheduleMethod(86, "DarkGlare")
	end
	do
		function mod:EyeBeamTarget(targetname, uId)
			if not targetname then return end
			if targetname == UnitName("player") then
				warnEyeBeam:Show()
				warnEyeBeam:Play("targetyou")
				yellEyeBeam:Yell()
			end
			if self.Options.SetIconOnEyeBeam then
				self:SetIcon(targetname, 1, 3)
			end
		end
		function mod:SPELL_CAST_START(args)
			if args:IsSpell(26134, 341722) then
				-- the eye target can change to the correct target a tiny bit after the cast starts
				self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "EyeBeamTarget", 0.1, 3)
			end
		end
	end
	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(26586) then
			 local cid = self:GetCIDFromGUID(args.sourceGUID)
			 if self:AntiSpam(5, cid) then--Throttle multiple spawn within 5 seconds
				if cid == 15726 then--Eye Tentacle
					timerEyeTentacle:Stop()
					warnEyeTentacle:Show()
					timerEyeTentacle:Start(self:GetStage(2) and 30 or 45)
				elseif cid == 15725 then -- Claw Tentacle
					timerClawTentacle:Stop()
					warnClawTentacle:Show()
					timerClawTentacle:Start()
				elseif cid == 15334 then -- Giant Eye Tentacle
					timerGiantEyeTentacle:Stop()
					warnGiantEyeTentacle:Show()
					timerGiantEyeTentacle:Start()
				elseif cid == 15728 then -- Giant Claw Tentacle
					timerGiantClawTentacle:Stop()
					warnGiantClawTentacle:Show()
					timerGiantClawTentacle:Start()
				end
			end
		end
	end
	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(26476) then
			--I'm aware debuff stacks, but it's a context that doesn't matter to this mod
			playersInStomach[args.destName] = true
			if self.Options.InfoFrame and not DBM.InfoFrame:IsShown() then
				DBM.InfoFrame:SetHeader(L.Stomach)
				DBM.InfoFrame:Show(42, "function", updateInfoFrame, false, false)
				DBM.InfoFrame:SetColumns(1)
			end
		end
	end
	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(26476) then
			playersInStomach[args.destName] = nil
		end
	end
	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 15589 then
			self:SetStage(2)
			warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(2))
			timerDarkGlare:Stop()
			timerDarkGlareCD:Stop()
			timerEyeTentacle:Stop()
			timerClawTentacle:Stop() -- Claw Tentacle never respawns in phase2
			timerEyeTentacle:Start(40.5)
			timerGiantClawTentacle:Start(10.5)
			timerGiantEyeTentacle:Start(41.3)
			self:UnscheduleMethod("DarkGlare")
		elseif cid == 15802 then -- Flesh Tentacle
			fleshTentacles[args.destGUID] = 0
			diedTentacles[args.destGUID] = true
			-- C'Thun is weakened once both flesh tentacles are dead
			fleshTentacleDeaths = fleshTentacleDeaths + 1
			if fleshTentacleDeaths >= 2 then
				fleshTentacleDeaths = 0
				table.wipe(fleshTentacles)
				warnWeakened:Show()
				warnWeakened:Play("targetchange")
				timerEyeTentacle:Stop()
				timerGiantClawTentacle:Stop()
				timerGiantEyeTentacle:Stop()
				timerWeakened:Start()
				timerEyeTentacle:Start(83) -- 53+30
				timerGiantClawTentacle:Start(53) -- Renew Giant Claw Tentacle Spawn Timer, After C'Thun is Weakened
				timerGiantEyeTentacle:Start(83.7) -- Renew Giant Eye Tentacle Spawn Timer, After C'Thun is Weakened, A litter later than Eye Tentacles Spawn.(0.7s)
				if self.Options.InfoFrame then
					DBM.InfoFrame:Hide()
				end
			end
		end
	end
end
