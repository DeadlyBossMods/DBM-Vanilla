local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local isWrath = DBM:IsWrath()
local catID
if isWrath then
	catID = 5
elseif isBCC or isClassic then
	catID = 6
else--retail or cataclysm classic and later
	catID = 4
end
local mod	= DBM:NewMod("Majordomo", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod:SetCreatureID(228437, 228836, 228837)
else
	mod:SetCreatureID(12018, 11663, 11664)
end
mod:SetEncounterID(671)
mod:SetModelID(12029)
mod:SetHotfixNoticeRev(20240724000000)
mod:SetZone(409)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:AddAuraSoundOption(20619, "-Melee", 20619, 1, 1, "stopattack", 2, 0, nil, nil, "nameplate")
	mod:AddAuraSoundOption(21075, "Melee", 21075, 1, 1, "stopattack", 2, 0, nil, nil, "nameplate")
else

	mod:RegisterEvents(
		"SPELL_AURA_APPLIED 118 12824 12825 12826 28271 28272" -- Polymorph has enough range to cast before encounter begins
	)

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 461056 364908",
		"SPELL_CAST_SUCCESS 20619 21075 20534 461056",
		"SPELL_AURA_REMOVED 118 12824 12825 12826 28271 28272",
		"NAME_PLATE_UNIT_ADDED",
		"UNIT_DIED"
	)

	--Regular Warnings
	local warnTeleport			= mod:Warning({type = "target", spellId = 20534, color = 2, noFilter = true, legacyOption = "announce20534target"})
	local warnDamageShield		= mod:Warning({type = "spell", spellId = 21075, color = 1, optionDefault = "Melee", legacyOption = "announce21075spell"})

	--Special Warnings
	local warnMagicReflect	= mod:Warning({type = "reflect", spellId = 20619, color = 1, special = true, optionDefault = "-Melee", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn20619reflect"})
	local warnDamageShieldReflect	= mod:Warning({type = "reflect", spellId = 21075, color = 1, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn21075reflect"})
	local warnTeleportYou		= mod:Warning({type = "you", spellId = 20534, color = 2, special = true, voiceVersion = 5, voice = "teleyou", legacyOption = "SpecWarn20534you"})

	local timerTeleportCD      = mod:NewVarTimer("v25.9-30.8", 20534, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerMagicReflect    = mod:NewBuffActiveTimer(10, 20619, nil, "-Melee", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerDamageShield    = mod:NewBuffActiveTimer(10, 21075, nil, "Melee", nil, 5, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerShieldCD        = mod:NewTimer(30.7, "timerShieldCD", nil, nil, nil, 6, DBM_COMMON_L.DAMAGE_ICON)

	-- New in SoD
	-- https://sod.warcraftlogs.com/reports/6RBYhaHdc17x94J8#fight=64&type=casts&by=ability&view=events&hostility=1
	local warnFlare, warnDarkMending, timerNextFlare
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		warnFlare		= mod:Warning({type = "spell", spellId = 461056, color = 2, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn461056spell"})
		warnDarkMending	= mod:Warning({type = "interrupt", spellId = 364908, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn364908interrupt"})
		timerNextFlare		= mod:NewNextTimer(30, 461056, nil, nil, nil, 2)
	end

	local addCIDs = {}
	do
		local cids = DBM:IsSeasonal("SeasonOfDiscovery") and {228836, 228837} or {11663, 11664}
		for _, cid in ipairs(cids) do
			addCIDs[cid] = true
		end
	end

	local polymorphDurations = {
		[118] = 20, [12824] = 30, [12825] = 40, [12826] = 50, [28271] = 50, [28272] = 50
	}
	local polymorphIcon = "Interface\\Icons\\Spell_nature_polymorph"

	mod:AddInfoFrameOption(nil, true)

	local addNames = {}
	local addIcons = {}
	local addDead = {}
	local polymorphExpires = {}

	local updateInfoFrame
	do
		local twipe = table.wipe
		local GetTime = GetTime
		local lines, sortedLines = {}, {}
		updateInfoFrame = function()
			twipe(lines)
			twipe(sortedLines)
			local t = GetTime()
			for guid, name in pairs(addNames) do
				local icon = addIcons[guid]
				local polymorphTimeLeft = (polymorphExpires[guid] or 0) - t
				local displayName = icon and ("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:0|t%s"):format(icon, name) or name
				local key = guid .. "*" .. displayName
				sortedLines[#sortedLines + 1] = key
				if addDead[guid] then
					lines[key] = DEAD
				elseif polymorphTimeLeft > 0 then
					lines[key] = ("|cffff7f00%.0f|r|T%s:0|t"):format(polymorphTimeLeft, polymorphIcon)
				else
					local hp = DBM:GetBossHP(guid)
					if hp and hp > 0 then
						lines[key] = ("%.0f%%"):format(hp)
					else
						lines[key] = ("%d%%"):format(0)
					end
				end
			end
			return lines, sortedLines
		end
	end

	function mod:OnCombatStart()
		timerTeleportCD:Start("v15.8-21.1")
		timerShieldCD:Start(string.format("v%s-%s", 25.6, 30.7))
		if DBM:IsSeasonal("SeasonOfDiscovery") then
			timerNextFlare:Start(16)
		end
	end

	local function ShowInfoFrame()
		if not DBM.InfoFrame:IsShown() and mod.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(DBM_COMMON_L.ADDS)
			DBM.InfoFrame:Show(8, "function", updateInfoFrame)
		end
	end

	function mod:OnCombatEnd()
		table.wipe(addNames)
		table.wipe(addIcons)
		table.wipe(addDead)
		table.wipe(polymorphExpires)
	end

	function mod:NAME_PLATE_UNIT_ADDED(unitId)
		local guid = UnitGUID(unitId)
		if not guid or not addCIDs[self:GetCIDFromGUID(guid)] then return end
		self:SendSync("AddFound", guid, GetRaidTargetIndex(unitId) or 0)
	end

	function mod:OnSync(event, guid, icon)
		if not self:IsInCombat() then return end
		if event == "AddFound" then
			if not addNames[guid] then
				local cid = self:GetCIDFromGUID(guid)
				addNames[guid] = (cid == 11663 or cid == 228837) and L.FlamewakerHealer or L.FlamewakerElite
				local iconNum = tonumber(icon)
				if iconNum and iconNum > 0 then
					addIcons[guid] = iconNum
				end
				ShowInfoFrame()
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(118, 12824, 12825, 12826, 28271, 28272) and args:IsDestTypeHostile() then
			local guid = args.destGUID
			if guid and addCIDs[self:GetCIDFromGUID(guid)] then
				polymorphExpires[guid] = GetTime() + polymorphDurations[args.spellId]
				ShowInfoFrame()
			end
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(118, 12824, 12825, 12826, 28271, 28272) and args:IsDestTypeHostile() then
			local guid = args.destGUID
			if guid and addCIDs[self:GetCIDFromGUID(guid)] then
				polymorphExpires[guid] = nil
			end
		end
	end

	function mod:UNIT_DIED(args)
		if addCIDs[self:GetCIDFromGUID(args.destGUID)] then
			addDead[args.destGUID] = true
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(461056) then
			warnFlare:Show()
			warnFlare:Play("findshelter")
		elseif args:IsSpell(364908) and self:CheckInterruptFilter(args.sourceGUID, nil, true) then
			warnDarkMending:Show(args.sourceName)
			warnDarkMending:Play("kickcast")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(20619) then
			warnMagicReflect:Show(BOSS)--Always a threat to casters
			warnMagicReflect:Play("stopattack")
			timerMagicReflect:Start()
			timerShieldCD:Start()
		elseif args:IsSpell(21075) then
			if (warnDamageShieldReflect.option and self.Options[warnDamageShieldReflect.option]) and (self:IsEvent() or not self:IsTrivial()) then--Not a threat to high level melee
				warnDamageShieldReflect:Show(BOSS)
				warnDamageShieldReflect:Play("stopattack")
			else
				warnDamageShield:Show()
			end
			timerDamageShield:Start()
			timerShieldCD:Start()
		elseif args:IsSpell(20534) then
			if args:IsPlayer() then
				warnTeleportYou:Show()
				warnTeleportYou:Play("teleyou")
			else
				warnTeleport:Show(args.destName)
			end
			timerTeleportCD:Start()
		elseif args:IsSpell(461056) then
			-- Next cast is always 30 seconds after *success*, if the cast fails (e.g., mage ice block) then it just tries again ~immediately
			timerNextFlare:Start()
		end
	end
end
