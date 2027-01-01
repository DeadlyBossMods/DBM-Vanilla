local mod	= DBM:NewMod("ElderTangleclaw", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetEncounterID(3486)
mod:SetCreatureID(259904)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--6 pulls (wipes). Summon Totem (instant) brings 2-3 of Earth, Fire, Water and Wind totems: 13.4-15.6 after the pull, then 42.6-52.3 apart,
--late in the fight sometimes sooner (21.9, 28.0, or a second pair 5.3 later). It shows as 2-3 hostile out-of-combat nameplates within 0.3 s;
--the Earth Totem's adds come 3.7 later in bigger bursts, so nothing counts for 4.6 s. Totem names and IDs are secret, so types are told by effect:
-- Fire Totem: Flame Nova on players every 3.0 s from 6.7 after the spawn, stronger each time (Kindling Flame stacks). The raid's only fire damage
--  (UNIT_COMBAT school 4, which is public).
-- Water Totem: Crushing Waters on a player (3.3-16.2 after the spawn, or not at all), ticking every 1.5 s, then on another player; it outlives
--  the totem. The raid's only frost damage (school 16): a tick on a player without one in the last 10 s is a new victim (ticks can pause 6 s).
-- Wind Totem: Furious Assault, a channel on the boss 1.2 after the spawn (stacking buff until the totem dies); the only hostile non-boss channel.
-- Earth Totem: its adds, 4-5 nameplates at once 3.67-3.71 after the summon.
--Separate "attack totem" warnings, so each can be turned on or off: all totems at the summon (default for non-healers), the Fire Totem at its first
--Flame Nova, the Water Totem at the first Crushing Waters victim after a summon, unless an earlier Water Totem was still active (a new victim
--every ~12 s; one in the 14 s before the summon). Fire and Water are on by default for healers.
--Chain Lightning (boss cast) is 12.2-15.8 apart, 5.7-5.8 after the pull.
--Regular Warnings
local warnSummonTotem			= mod:Warning({type = "count", spellId = 1298801, color = 1, icon = 2484, legacyOption = "announce1298801count"})--Summon Totem has no icon; Earthbind Totem's
local warnCrushingWaters		= mod:Warning({type = "target", spellId = 1301177, color = 1, noFilter = true, legacyOption = "announce1301177target"})

--Special Warnings
local warnAllTotems			= mod:Warning({type = "switchcount", spellId = 1298801, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, iconOverride = 2484, voice = "attacktotem", legacyOption = "SpecWarn1298801switchcount"})--Summon Totem has no icon
local warnFireTotem			= mod:Warning({type = "switch", spellId = 1298794, color = 1, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn1298794switch"})
local warnWaterTotem		= mod:Warning({type = "switch", spellId = 1298797, color = 1, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn1298797switch"})
local warnWindTotem			= mod:Warning({type = "switch", spellId = 1298799, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn1298799switch"})

local timerSummonTotemCD		= mod:NewVarCountTimer("v42.6-52.3", 1298801, nil, nil, nil, 1, 2484)--Earthbind Totem's icon
local timerChainLightningCD		= mod:NewVarTimer("v12.2-15.8", 1302131, nil, nil, nil, 3)

mod:AddAuraSoundOption(1301177, nil, 1301177, 1, 1, "stunyou", 19, 0)--Crushing Waters

local lastSummon, addTime, addCount -- GetTime() of the last summon; first nameplate of the current group and its size
local lastFire, lastWind
local waterSummon -- the summon whose Water Totem was announced
local lastVictim -- GetTime() of the last new Crushing Waters victim
local lastFrostOf = {} -- raid unit -> GetTime() of its last frost damage
local lastBossCast

mod.vb.totemCount = 0

local function isRaidMember(uId)
	return uId:sub(1, 4) == "raid" and uId:sub(5, 7) ~= "pet"
end

function mod:OnLimitedCombatStart(delay)
	self.vb.totemCount = 0
	lastSummon, addTime, addCount, lastFire, lastWind, lastBossCast, waterSummon, lastVictim = nil, nil, 0, nil, nil, nil, nil, nil
	table.wipe(lastFrostOf)
	timerSummonTotemCD:Start("v13.4-15.6", 1)
	timerChainLightningCD:Start("v5.7-5.8")
	self:RegisterShortTermEvents(true, "UNIT_COMBAT_UNFILTERED", "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED", "UNIT_SPELLCAST_START_UNFILTERED",
		"NAME_PLATE_UNIT_ADDED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--Amount is secret; action and school aren't
function mod:UNIT_COMBAT_UNFILTERED(uId, action, _, _, school)
	if action ~= "WOUND" or (school ~= 4 and school ~= 16) or not isRaidMember(uId) then return end
	local now = GetTime()
	if school == 4 then
		-- Flame Nova hits players every 3.0 s; a gap means a new Fire Totem
		if not lastFire or now - lastFire > 4 then
			warnFireTotem:Show()
			warnFireTotem:Play("attacktotem")
		end
		lastFire = now
	else
		local last = lastFrostOf[uId]
		lastFrostOf[uId] = now
		if not last or now - last > 10 then
			warnCrushingWaters:SecretShowByGUID(nil, UnitName(uId))
			-- Crushing Waters only starts while its totem is up (3.3-16.2 after the summon); later victims come from the same totem
			local previousVictim = lastVictim
			lastVictim = now
			if lastSummon and lastSummon ~= waterSummon and now - lastSummon < 20 then
				waterSummon = lastSummon
				if not (previousVictim and lastSummon - previousVictim < 14) then
					warnWaterTotem:Show()
					warnWaterTotem:Play("attacktotem")
				end
			end
		end
	end
end

--Wind Totem's Furious Assault is the only channel from a hostile unit that isn't the boss
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if not UnitCanAttack("player", uId) or UnitLevel(uId) == -1 then return end
	local now = GetTime()
	if lastWind and now - lastWind < 5 then return end
	lastWind = now
	warnWindTotem:Show()
	warnWindTotem:Play("attacktotem")
end

--Chain Lightning is the boss's only cast; it arrives on every token showing him
function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if UnitLevel(uId) ~= -1 or not UnitCanAttack("player", uId) then return end
	local now = GetTime()
	if lastBossCast and now - lastBossCast < 3 then return end
	lastBossCast = now
	timerChainLightningCD:Start()
end

--Totems appear 2-3 at once, out of combat; 4.6 s after a summon nothing counts (the Earth Totem's adds, 3.7 after it)
function mod:NAME_PLATE_UNIT_ADDED(uId)
	if not UnitCanAttack("player", uId) or UnitLevel(uId) == -1 or UnitAffectingCombat(uId) then return end
	local now = GetTime()
	if lastSummon and now - lastSummon < 4.6 then return end
	if not addTime or now - addTime > 0.3 then
		addTime, addCount = now, 0
	end
	addCount = addCount + 1
	if addCount == 2 then
		lastSummon = now
		self.vb.totemCount = self.vb.totemCount + 1
		warnSummonTotem:Show(self.vb.totemCount)
		warnAllTotems:Show(self.vb.totemCount)
		warnAllTotems:Play("attacktotem")
		timerSummonTotemCD:Start(nil, self.vb.totemCount + 1)
	end
end
