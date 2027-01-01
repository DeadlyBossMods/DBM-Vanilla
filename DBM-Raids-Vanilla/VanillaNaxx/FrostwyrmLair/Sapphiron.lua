local mod	= DBM:NewMod("SapphironVanilla", "DBM-Raids-Vanilla", 1)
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
mod:SetCreatureID(15989)
mod:SetEncounterID(1119)
mod:SetZone(533)
mod:SetUsedIcons(3, 6)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:SetModelID(16033)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 28522 28547 1219729 1219732",
		"SPELL_CAST_START 28524",
		"SPELL_CAST_SUCCESS 28542"
	)

	--[[
	ability.id = 28524 and type = "begincast"
	 or (ability.id = 28542 or ability.id = 28560) and type = "cast"
	--]]
	local airPhaseTimer = "v54.3-70.8"

	local warnDrainLifeNow	= mod:Warning({type = "spell", spellId = 28542, color = 2, legacyOption = "announce28542spell"})
	local warnDrainLifeSoon	= mod:Warning({type = "soon", spellId = 28542, color = 1, optionDefault = "RemoveCurse", legacyOption = "announce28542soon"})
	local warnIceBlock		= mod:Warning({type = "targetcount", spellId = 28522, color = 1, legacyOption = "announce28522targetcount"})
		warnIceBlock.noFilter = true

	--Regular Warnings
	local warnAirPhaseSoon	= mod:Warning({type = "text", text = "WarningAirPhaseSoon", color = 2, icon = "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp"})
	local warnAirPhaseNow	= mod:Warning({type = "text", text = "WarningAirPhaseNow", color = 3, icon = "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp"})
	local warnLanded		= mod:Warning({type = "text", text = "WarningLanded", color = 3, icon = "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp"})

	--Special Warnings
	local warnBlizzard		= mod:Warning({type = "gtfo", spellId = 28547, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn28547gtfo"})
	local warnFrostBreath	= mod:Warning({type = "spell", spellId = 28524, color = 3, special = true, voiceVersion = 2, iconOverride = "135833", voice = "findshelter", legacyOption = "SpecWarn28524spell"})
	local yellIceBlock		= mod:NewYell(28522)

	local timerDrainLife	= mod:NewVarTimer("v21.1-27.5", 28542, nil, "RemoveCurse", nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerAirPhase		= mod:NewTimer(airPhaseTimer, "TimerAir", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp", nil, nil, 6)
	local timerLanding		= mod:NewTimer(DBM:IsSeasonal("SeasonOfDiscovery") and 36 or 28.5, "TimerLanding", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp", nil, nil, 6)
	local timerFrostBreath 	= mod:NewCastTimer(7, 28524, nil, nil, nil, 2, "135833", DBM_COMMON_L.DEADLY_ICON, nil, 1, 5) -- Using the icon for Frost Breath for later expansions since Era default is Samwise icon

	local timerBomb, warnBomb, warnBombSoak, yellBomb, yellBombFades
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		timerBomb			= mod:NewNextTimer(30.75, 1219729)
		warnBomb		= mod:Warning({type = "you", spellId = 1219729, color = 3, special = true, voiceVersion = 12, voice = "bombyou", legacyOption = "SpecWarn1219729you"})
		warnBombSoak	= mod:Warning({type = "soak", spellId = 1219729, color = 2, special = true, voiceVersion = 12, voice = "helpsoak", legacyOption = "SpecWarn1219729soak"})
		yellBomb			= mod:NewYell(1219729)
		yellBombFades		= mod:NewShortFadesYell(1219729)
	mod:AddSetIconOption("SetIconOnBombTarget", 1219729, true, 0, {3, 6})
	end

	local berserkTimer		= mod:NewBerserkTimer(900)

	local noTargetTime = 0
	mod.vb.isFlying = false
	mod.vb.iceBlocks = 0
	mod.vb.airPhaseHPThreshold = false
	local UnitAffectingCombat = UnitAffectingCombat
	local isMythic = select(5, DBM:GetCurrentInstanceDifficulty()) == 4

	local function resetIsFlying(self)
		self.vb.isFlying = false
	end

	local function Landing()
		mod.vb.iceBlocks = 0
		if isMythic or DBM:IsSeasonal("SeasonOfDiscovery") then
			warnAirPhaseSoon:Schedule(airPhaseTimer - 10)
		elseif not mod.vb.airPhaseHPThreshold then
			warnAirPhaseSoon:Schedule(50)
		end
		warnLanded:Show()
		if not mod.vb.airPhaseHPThreshold then
			timerAirPhase:Start(airPhaseTimer)
		end
		if DBM:IsSeasonal("SeasonOfDiscovery") then
			mod:Schedule(airPhaseTimer + 1, timerBomb.Stop, timerBomb)
		end
	end

	function mod:OnCombatStart()
		noTargetTime = 0
		self.vb.isFlying = false
		self.vb.iceBlocks = 0
		self.vb.airPhaseHPThreshold = false
		self:RegisterShortTermEvents(
			"UNIT_HEALTH"
		)
		-- TODO: confirm this, it seems to have changed with the Mythic hot fixes for both mythic and normal?
		local initialAirPhaseTimer = isMythic and 39.66 or DBM:IsSeasonal("SeasonOfDiscovery") and 31 or "v31.2-45.9" -- Air phase timer is variable on Era
		if isMythic or DBM:IsSeasonal("SeasonOfDiscovery") then
			warnAirPhaseSoon:Schedule(initialAirPhaseTimer - 10)
		else
			warnAirPhaseSoon:Schedule(30)
		end
		timerAirPhase:Start(initialAirPhaseTimer)
		berserkTimer:Start(900)
		if DBM:IsSeasonal("SeasonOfDiscovery") then -- FIXME: should filter for mythic, but I don't trust the current detection logic
			timerBomb:Start(30.75)
			self:Schedule(initialAirPhaseTimer + 1, timerBomb.Stop, timerBomb)
		end
		self:RegisterOnUpdateHandler(function(self, elapsed)
			if not self:IsInCombat() then return end
			local foundBoss, target
			for uId in DBM:GetGroupMembers() do
				local unitID = uId.."target"
				if self:GetUnitCreatureId(unitID) == 15989 and UnitAffectingCombat(unitID) then
					target = DBM:GetUnitFullName(unitID.."target")
					foundBoss = true
					break
				end
			end
			if foundBoss and not target then
				noTargetTime = noTargetTime + elapsed
			elseif foundBoss then
				noTargetTime = 0
			end
			--Timers don't appear right for classic, close but might need some slight tweaking
			if noTargetTime > 0.5 and not self.vb.isFlying then
				noTargetTime = 0
				self.vb.isFlying = true
				self:Schedule(60, resetIsFlying, self)
				timerDrainLife:Cancel()
				warnDrainLifeSoon:Cancel()
				timerAirPhase:Cancel()
				warnAirPhaseNow:Show()
				timerLanding:Start()--28.5 (seems mostly right)
			end
		end, 0.2)
	end

	function mod:OnCombatEnd()
		self:UnregisterOnUpdateHandler()
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(28522) and args:IsDestTypePlayer() then
			self.vb.iceBlocks = self.vb.iceBlocks + 1
				---@diagnostic disable-next-line: param-type-mismatch
				warnIceBlock:Show(self.vb.iceBlocks, args.destName)
			if args:IsPlayer() then
				yellIceBlock:Yell()
			end
		elseif args:IsSpell(28547) and args:IsPlayer() then
			warnBlizzard:Show(args.spellName)
			warnBlizzard:Play("watchfeet")
		elseif args:IsSpell(1219729, 1219732) then -- Both trigger at the same time, it's just an odd implementation of a multi-target bomb
			timerBomb:Start()
			if args:IsPlayer() then
				warnBomb:Show()
				warnBomb:Play("bombyou")
				yellBomb:Yell()
				yellBombFades:Countdown(8, 5)
			elseif self:AntiSpam(1, "Bomb") then
				warnBombSoak:Show()
				warnBombSoak:Play("helpsoak")
			end
			if self.Options.SetIconOnBombTarget then
				self:SetIcon(args.destName, args:IsSpell(1219729) and 3 or 6)
			end
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(28524) and args:IsSrcTypeHostile() then -- Frost Breath
			timerFrostBreath:Start()
			timerLanding:Update(16.3, 28.5)--Probably not even needed, if base timer is more accurate
			self:Schedule(12.2, Landing, self)
			warnFrostBreath:Show()
			warnFrostBreath:Play("findshelter")
			if DBM:IsSeasonal("SeasonOfDiscovery") then
			timerBomb:Start(14.9) -- TODO: confirm this
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(28542) and args:IsSrcTypeHostile() then -- Life Drain
			warnDrainLifeNow:Show()
			warnDrainLifeSoon:Schedule(18.5)
			timerDrainLife:Start()
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetUnitCreatureId(uId) == 15989 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.10 then
			self:SendSync("CancelAirPhaseTimer")
			self:UnregisterShortTermEvents()
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "CancelAirPhaseTimer" and not self.vb.airPhaseHPThreshold then
			self.vb.airPhaseHPThreshold = true
			warnAirPhaseSoon:Cancel()
			timerAirPhase:Stop()
		end
	end
end
