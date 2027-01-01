local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local isWrath = DBM:IsWrath()
local catID
if isWrath then
	catID = 4
elseif isBCC or isClassic then
	catID = 5
else--retail or cataclysm classic and later
	catID = 3
end
local mod	= DBM:NewMod("Broodlord", "DBM-Raids-Vanilla", catID)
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
mod:SetCreatureID(12017)
mod:SetEncounterID(612)
mod:SetModelID(14308)
mod:SetZone(469)

mod:RegisterCombat("combat_yell", L.Pull)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 23331 18670",
		"SPELL_AURA_APPLIED 24573 367369",
		"SPELL_AURA_REMOVED 24573",
		"UNIT_HEALTH"
	)

	--(ability.id = 18670 or ability.id = 23331 or ability.id = 24573) and type = "cast"
	local warnBlastWave		= mod:Warning({type = "spell", spellId = 23331, color = 1, legacyOption = "announce23331spell"})
	local warnKnockAway		= mod:Warning({type = "spell", spellId = 18670, color = 2, optionDefault = "Melee", legacyOption = "announce18670spell"})
	local warnMortal		= mod:Warning({type = "target", spellId = 24573, color = 1, optionDefault = "Tank|Healer", optionVersion = 3, noFilter = true, legacyOption = "announce24573target3"})

	local warnPhase2Soon, yellCharge, warnCharge, warnChargeYou
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		 warnPhase2Soon	= mod:Warning({type = "prestage", spellId = 2, color = 1, legacyOption = "announce2prestage"})
		 yellCharge = mod:NewYell(367369)
		 --Regular Warnings
		 warnCharge = mod:Warning({type = "target", spellId = 367369, color = 1, noFilter = true, legacyOption = "announce367369target"})
		 --Special Warnings
		 warnChargeYou = mod:Warning({type = "you", spellId = 367369, color = 3, special = true, voiceVersion = 2, legacyOption = "SpecWarn367369you"})
	end

	local timerMortal		= mod:NewTargetTimer(5, 24573, nil, "Tank|Healer", 3, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.HEALER_ICON)

	-- Polyfill because I don't feel like this justifies a forced core update
	local function isBlackEssenceEnabled()
		if mod.IsBwlBlackEssenceEnabled then
			return mod:IsBwlBlackEssenceEnabled()
		else
			return DBM:UnitDebuff("player", 467047) ~= nil
		end
	end

	function mod:OnCombatStart()
		self.vb.teleportPrewarnShown = false
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(23331) and args:IsSrcTypeHostile() then
			warnBlastWave:Show()
		elseif args:IsSpell(18670) then
			warnKnockAway:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(24573) and args:IsDestTypePlayer() then
			warnMortal:Show(args.destName)
			timerMortal:Start(args.destName)
		elseif args:IsSpell(367369) and warnCharge then
			if args:IsPlayer() then
				yellCharge:Yell()
				warnChargeYou:Show()
			end
			warnCharge:Show(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(24573) and args:IsDestTypePlayer() then
			timerMortal:Stop(args.destName)
		end
	end

	function mod:UNIT_HEALTH(uId)
		if warnPhase2Soon and isBlackEssenceEnabled() and not self.vb.teleportPrewarnShown and self:GetUnitCreatureId(uId) == 12017 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.55 then
			self.vb.teleportPrewarnShown = true
			warnPhase2Soon:Show()
		end
	end
end
