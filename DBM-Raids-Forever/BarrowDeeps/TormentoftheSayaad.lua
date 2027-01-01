local mod	= DBM:NewMod("TormentoftheSayaad", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetEncounterID(3485)
mod:SetCreatureID(259905, 259906)--Ravus, Darlissa (shared health pool)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--2 pulls (a wipe at 204 s, a kill at 218 s). Primal Attraction: Ravus and Darlissa each take one player 25.5 after the pull, then every 40.0-40.1 (once 41.2). They walk to their
--"soulmate" and turn hostile to the raid until they're brought down to about 50% (8.1-16.5 s here); one who reaches the boss is charmed and killed
--by Heartbreak, and enough charmed players enrage both (Love Crazed). Its auras are secret, but the victims' UNIT_FACTION isn't: a group member
--turns attackable when taken and friendly again when freed. Charmed yourself, every other member turns attackable at once; that isn't warned.
--Both victims turn attackable within 0.04 s. The special warning (everyone but healers) comes with the first; the announce (healers) names
--both 0.1 later.
--Regular Warnings
local warnPrimalAttraction			= mod:Warning({type = "target", spellId = 1292375, color = 3, optionDefault = "Healer", noFilter = true, legacyOption = "announce1292375target"})

--Special Warnings
local warnPrimalAttractionSwitch		= mod:Warning({type = "switch", spellId = 1292375, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, legacyOption = "SpecWarn1292375switch"})

--Out With a Bang (instant, invisible to addons): each boss puts a 6 s bomb on a player 15.7-15.8 after the pull, then on a 30.33 s grid
--(15.7, 46.1, 76.4 ... 197.7 in both pulls; one of Darlissa's came 1.3 s late). It leaves a Wicked Discharge pool where it detonates.
local timerOutWithABangCD			= mod:NewNextCountTimer(30.3, 1292397, nil, nil, nil, 3)

mod:AddAuraSoundOption({1292397, 1292407}, true, 1292397, 1, 1, "runout", 2, 0)--Out With a Bang on you (Ravus's, Darlissa's)
mod:AddAuraSoundOption(1292412, true, 1292412, 1, 2, "watchfeet", 8, 0)--Wicked Discharge pool GTFO

local timerPrimalAttractionCD		= mod:NewNextCountTimer(40.0, 1292375, nil, nil, nil, 3, nil, DBM_COMMON_L.DAMAGE_ICON)

mod.vb.attractionCount = 0
mod.vb.bangCount = 0

local pullTime

-- Bomb n (from 1) at pullTime + 15.75 + (n - 1) * 30.33
---@param self DBMMod
local function nextBang(self)
	self.vb.bangCount = self.vb.bangCount + 1
	local due = pullTime + 15.75 + self.vb.bangCount * 30.33
	timerOutWithABangCD:Start(due - GetTime(), self.vb.bangCount + 1)
	self:Schedule(due - GetTime(), nextBang, self)
end

local hostile = {} -- GUID -> true while a group member is attackable

function mod:OnLimitedCombatStart(delay)
	self.vb.attractionCount = 0
	self.vb.bangCount = 0
	table.wipe(hostile)
	pullTime = GetTime() - delay
	timerOutWithABangCD:Start(15.75 - delay, 1)
	self:Schedule(15.75 - delay, nextBang, self)
	timerPrimalAttractionCD:Start(25.5 - delay, 1)
	self:RegisterShortTermEvents(true, "UNIT_FACTION_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

-- In a raid each member is also a party token: only raid tokens count there
function mod:UNIT_FACTION_UNFILTERED(uId)
	local prefix = IsInRaid() and "raid" or "party"
	if uId:sub(1, #prefix) ~= prefix or UnitIsUnit(uId, "player") then return end
	local guid = UnitGUID(uId)
	if not guid then return end
	if not UnitCanAttack("player", uId) then
		hostile[guid] = nil
		return
	end
	-- Charmed yourself, every other member turns attackable at once
	if hostile[guid] or UnitIsCharmed("player") then return end
	hostile[guid] = true
	if self:AntiSpam(20, 1) then
		self.vb.attractionCount = self.vb.attractionCount + 1
		warnPrimalAttractionSwitch:Show()
		warnPrimalAttractionSwitch:Play("targetchange")
		timerPrimalAttractionCD:Start(nil, self.vb.attractionCount + 1)
	end
	warnPrimalAttraction:CombinedShow(0.1, DBM:GetUnitFullName(uId))
end
