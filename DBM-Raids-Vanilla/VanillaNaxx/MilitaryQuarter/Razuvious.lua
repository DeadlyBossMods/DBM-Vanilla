local mod	= DBM:NewMod("RazuviousVanilla", "DBM-Raids-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetMinSyncRevision(20260522000000) -- 2026, May 22nd
mod:SetCreatureID(16061)
mod:SetEncounterID(1113)
mod:SetModelID(16582)
mod:SetZone(533)

if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod.statTypes = "normal,heroic,mythic"
else
	mod.statTypes = "normal"
end

mod:RegisterCombat("combat_yell", L.Pull1, L.Pull2, L.Pull3, L.Pull4)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:RegisterEvents(
		"SPELL_AURA_APPLIED 10912" -- First Mind Control is cast out of combat to start encounter
	)

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 29107 29060 29061",
		"SPELL_AURA_REMOVED 10912",
		"NAME_PLATE_UNIT_ADDED",
		"UNIT_AURA_UNFILTERED",
		"UNIT_SPELLCAST_SUCCEEDED",
		"UNIT_DIED"
	)

	-- New spell ID found in logs on SoD
	-- 1225423 (Disarm) cast by Understudies, TBD if we want to do something with that
	local isPriest 					= select(2, UnitClass("player")) == "PRIEST"
	local warnShoutNow				= mod:Warning({type = "spell", spellId = 29107, color = 3, icon = "132352", legacyOption = "announce29107spell"})
	local warnShoutSoon				= mod:Warning({type = "soon", spellId = 29107, color = 2, icon = "132352", optionDefault = "ManaUser", legacyOption = "announce29107soon"})
	local warnShieldWall			= mod:Warning({type = "target", spellId = 29061, color = 1, noFilter = true, legacyOption = "announce29061target"})
	local warnMindControlEnd		= mod:Warning({type = "endtarget", spellId = 10912, color = 1, special = mod:IsTank(), optionDefault = true, voiceVersion = 2, voice = "targetchange"})

	local timerShout			= mod:NewNextTimer(25.9, 29107, nil, true, 1, 2, "132352", DBM_COMMON_L.DEADLY_ICON, nil, 1, 5)
	local timerTaunt			= mod:NewCDNPTimer(60, 29060, nil, "Tank", 1, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerShieldWall		= mod:NewCDNPTimer(20, 29061, nil, true, nil, 5)
	local timerMindExhaustionCD	= mod:NewCDNPTimer(60, 29051, nil, isPriest, nil, 5)

	mod:AddInfoFrameOption(nil, true, 2)

	local mindExhaustionTimers = {}
	local mindExhaustionNames = {}
	local mindExhaustionIcons = {}
	local mindControlOwners = {}
	local mindControlTimers = {}
	local tauntTimers = {}
	local shieldWallTimers = {}
	local addDead = {}

	local mindControlIcon = "Interface\\Icons\\Spell_shadow_shadowworddominate"
	local mindExhaustionIcon = "Interface\\Icons\\Spell_shadow_teleport"
	local tauntIcon = "Interface\\Icons\\Spell_nature_reincarnation"
	local shieldWallIcon = "Interface\\Icons\\Ability_Warrior_ShieldWall"

	local updateInfoFrame
	do
		local RAID_CLASS_COLORS = _G["CUSTOM_CLASS_COLORS"] or RAID_CLASS_COLORS
		local twipe = table.wipe
		local lines, sortedLines = {}, {}
		updateInfoFrame = function()
			twipe(lines)
			twipe(sortedLines)
			local t = GetTime()
			for guid, name in pairs(mindExhaustionNames) do
				local mcOwner = mindControlOwners[guid]
				local mcTimeLeft = (mindControlTimers[guid] or 0) - t
				local exhaustionTimeLeft = (mindExhaustionTimers[guid] or 0) - t
				local tauntTimeLeft = (tauntTimers[guid] or 0) - t
				local shieldWallTimeLeft = (shieldWallTimers[guid] or 0) - t
				local icon = mindExhaustionIcons[guid]
				local displayName = name
				if mcOwner then
					local color = RAID_CLASS_COLORS[DBM:GetRaidClass(mcOwner)]
					displayName = ("|c%s%s|r"):format(color and color.colorStr or "ffffff", mcOwner)
				end
				displayName = icon and ("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:0|t%s"):format(icon, displayName) or displayName
				local key = guid .. "*" .. displayName
				sortedLines[#sortedLines + 1] = key
				if addDead[guid] then
					lines[key] = DEAD
				else
					local statusText
					if mcTimeLeft > 0 then
						statusText = ("|cffff7f00%.0f|r|T%s:0|t"):format(mcTimeLeft, mindControlIcon)
					elseif exhaustionTimeLeft > 0 then
						statusText = ("|cffff0000%.0f|r|T%s:0|t"):format(exhaustionTimeLeft, mindExhaustionIcon)
					else
						statusText = ("|cff00ff00%d|r"):format(0)
					end
					local tauntText = tauntTimeLeft > 0 and (" |cffffc0c0%.0f|r|T%s:0|t"):format(tauntTimeLeft, tauntIcon) or ""
					local shieldWallText = shieldWallTimeLeft > 0 and (" |cff00bfff%.0f|r|T%s:0|t"):format(shieldWallTimeLeft, shieldWallIcon) or ""
					lines[key] = statusText .. tauntText .. shieldWallText
				end
			end
			return lines, sortedLines
		end
	end

	function mod:OnCombatStart()
		timerShout:Start("v25.9-26.3")
		warnShoutSoon:Schedule(20)
	end

	local function ShowInfoFrame()
		if not DBM.InfoFrame:IsShown() and mod.Options.InfoFrame2 then
			DBM.InfoFrame:Show(4, "function", updateInfoFrame)
		end
	end

	function mod:OnCombatEnd()
		table.wipe(mindExhaustionTimers)
		table.wipe(mindExhaustionNames)
		table.wipe(mindExhaustionIcons)
		table.wipe(mindControlOwners)
		table.wipe(mindControlTimers)
		table.wipe(tauntTimers)
		table.wipe(shieldWallTimers)
		table.wipe(addDead)
	end

	function mod:NAME_PLATE_UNIT_ADDED(unitId)
		local guid = UnitGUID(unitId)
		if not guid or self:GetCIDFromGUID(guid) ~= 16803 then return end
		self:SendSync("UnderstudyFound", guid, GetRaidTargetIndex(unitId) or 0)
	end

	function mod:UNIT_AURA_UNFILTERED(unitId)
		local guid = UnitGUID(unitId)
		if guid and self:GetCIDFromGUID(guid) == 16803 then
			local _, _, _, _, _, expirationTime = DBM:UnitDebuff(unitId, 29051)
			local existingTimer = mindExhaustionTimers[guid]
			if expirationTime and (not existingTimer or existingTimer ~= expirationTime) and not addDead[guid] then
				DBM:Debug(("UNIT_AURA MindExhaustion scan processed for %s: expiration=%s remaining=%s"):format(UnitName(unitId), tostring(expirationTime), ("%.1f"):format(expirationTime - GetTime())))
				mindExhaustionTimers[guid] = expirationTime
				timerMindExhaustionCD:Start(expirationTime - GetTime(), guid)
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(10912) and self:GetCIDFromGUID(args.destGUID) == 16803 and args:IsSrcTypePlayer() then
			local guid = args.destGUID
			mindControlOwners[guid] = args.sourceName
			mindControlTimers[guid] = GetTime() + 60
			if not mindExhaustionNames[guid] then
				mindExhaustionNames[guid] = L.Understudy
			end
			if not mindExhaustionIcons[guid] then
				local uId = DBM:GetUnitIdFromGUID(guid)
				if uId then
					local icon = GetRaidTargetIndex(uId)
					if icon and icon > 0 then
						mindExhaustionIcons[guid] = icon
					end
				end
			end
			ShowInfoFrame()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(10912) and self:GetCIDFromGUID(args.destGUID) == 16803 then
			local guid = args.destGUID
			mindControlOwners[guid] = nil
			mindControlTimers[guid] = nil
			-- At the end of the fight every understudy's mind control goes at once, and a
			-- warning for each is noise. Only a break while Razuvious still has health is
			-- the unexpected one worth calling out.
			local bossHP = self:GetBossHP(16061)
			if (not bossHP or bossHP > 5) and self:AntiSpam(3, "MindControlEnd") then
				local icon = mindExhaustionIcons[guid]
				local name = icon and ("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:0|t%s"):format(icon, args.destName) or args.destName
				warnMindControlEnd:Show(name)
				warnMindControlEnd:Play("targetchange")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(29107) then
			if DBM:IsSeasonal("SeasonOfDiscovery") then
				-- Might be the same as the initial pull on SoD
				timerShout:Start("v25.4-27.3")
			else
				timerShout:Start()
			end
			warnShoutNow:Show()
			warnShoutSoon:Schedule(20)
		elseif args:IsSpell(29060) and args:IsPetSource() then -- Taunt
			timerTaunt:Start(60, args.sourceGUID)
			tauntTimers[args.sourceGUID] = GetTime() + 60
		elseif args:IsSpell(29061) and args:IsPetSource() then -- ShieldWall
			timerShieldWall:Start(20, args.sourceGUID)
			shieldWallTimers[args.sourceGUID] = GetTime() + 20
			local icon = mindExhaustionIcons[args.sourceGUID]
			if not icon then
				local unitId = DBM:GetUnitIdFromGUID(args.sourceGUID)
				icon = unitId and GetRaidTargetIndex(unitId)
			end
			local sourceName = args.sourceName or DBM_COMMON_L.UNKNOWN
			local name = icon and ("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:0|t%s"):format(icon, sourceName) or sourceName
			warnShieldWall:Show(name)
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 29051 then
			local guid = UnitGUID(uId)
			if guid and self:GetCIDFromGUID(guid) == 16803 then
				self:SendSync("MindExhaustion", guid)
			end
		end
	end

	function mod:OnSync(event, guid, icon)
		if not self:IsInCombat() then return end
		if event == "MindExhaustion" then
			mindExhaustionTimers[guid] = GetTime() + 60
			timerMindExhaustionCD:Start(nil, guid)
		elseif event == "UnderstudyFound" then
			if not mindExhaustionNames[guid] then
				mindExhaustionNames[guid] = L.Understudy
			end
			if not mindExhaustionIcons[guid] then
				local iconNum = tonumber(icon)
				if iconNum and iconNum > 0 then
					mindExhaustionIcons[guid] = iconNum
				end
			end
			ShowInfoFrame()
		end
	end

	function mod:UNIT_DIED(args)
		if self:GetCIDFromGUID(args.destGUID) == 16803 then
			timerTaunt:Stop(args.destGUID)
			timerShieldWall:Stop(args.destGUID)
			timerMindExhaustionCD:Stop(args.destGUID)
			addDead[args.destGUID] = true
			mindControlOwners[args.destGUID] = nil
			mindControlTimers[args.destGUID] = nil
			tauntTimers[args.destGUID] = nil
			shieldWallTimers[args.destGUID] = nil
		end
	end
end
