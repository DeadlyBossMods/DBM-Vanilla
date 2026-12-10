local mod	= DBM:NewMod("Chillhowl", "DBM-Raids-Vanilla", 8)

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(259867)
mod:SetEncounterID(3491)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--Frigid Squall (10s channel, pulls players over the ice): first at 32.9-43.9 (after the opening rotation, spell queue delays it), then every 50.5-51.1 (7 pulls).
--It's the boss's only channel, so it's detected as a channel start on a hostile skull-level unit (nameplate, target, focus...) to resync.
--Furious Smash cast starts at the end of the channel and hits 11.0 after Squall starts; Snowlder Toss starts 18.1-21.3 after Squall
local specWarnFrigidSquall		= mod:NewSpecialWarningRunCount(1302882, nil, nil, nil, 4, 2, nil, nil, "justrun")
local timerFrigidSquallCD		= mod:NewVarCountTimer("v50.5-51.1", 1302882, nil, nil, nil, 2)
local timerFuriousSmash			= mod:NewCastTimer(11, 1304936, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON, nil, 1, 5)
local timerSnowlderTossCD		= mod:NewCDTimer(18.1, 1302770, nil, nil, nil, 3)

mod.vb.squallCount = 0

function mod:OnLimitedCombatStart(delay)
	self.vb.squallCount = 0
	timerFrigidSquallCD:Start("v32.9-43.9", 1)
	timerSnowlderTossCD:Start(15.4 - delay)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--Spell ID is secret; the unit token, level and hostility aren't. The same channel also fires for nameplate and targettarget, and restarts once mid-channel
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if UnitLevel(uId) == -1 and UnitCanAttack("player", uId) and self:AntiSpam(20, 1) then
		self.vb.squallCount = self.vb.squallCount + 1
		specWarnFrigidSquall:Show(self.vb.squallCount)
		specWarnFrigidSquall:Play("justrun")
		timerFrigidSquallCD:Stop()
		timerFrigidSquallCD:Start(nil, self.vb.squallCount + 1)
		timerFuriousSmash:Start()
		timerSnowlderTossCD:Start()
	end
end
