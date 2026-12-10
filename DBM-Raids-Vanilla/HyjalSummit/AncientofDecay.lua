local mod	= DBM:NewMod("AncientofDecay", "DBM-Raids-Vanilla", 9)

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(250076)
mod:SetEncounterID(3344)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Putrefaction (8 s channel, the boss's only one): Fungi spawn from 1 s in, 6 per second, and each casts Spore Explosion (5 s cast, ~3.3k),
--so explosions run from 6.0 s to 13.1 s after the channel starts. Time-based, not health: first at 24.6-28.3, then 49.3-53.3 apart (3 pulls).
--It's detected as a channel start on a hostile skull-level unit to resync. The boss's other abilities (Putrid Strike, Rotting Breath, Mycosis)
--are instant and invisible to addons.
local specWarnPutrefaction		= mod:NewSpecialWarningCount(1258974, nil, nil, nil, 2, 2, nil, nil, "watchstep")

local timerPutrefactionCD		= mod:NewVarCountTimer("v49.3-53.3", 1258974, nil, nil, nil, 1)
local timerPutrefaction			= mod:NewBuffActiveTimer(9, 1258974, nil, nil, nil, 2)--8.0 s channel

mod.vb.putrefactionCount = 0

function mod:OnLimitedCombatStart(delay)
	self.vb.putrefactionCount = 0
	timerPutrefactionCD:Start("v24.6-28.3", 1)
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED")
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--Spell ID is secret; the channel arrives on every token showing the boss and restarts once mid-channel
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if UnitLevel(uId) == -1 and UnitCanAttack("player", uId) and self:AntiSpam(20, 1) then
		self.vb.putrefactionCount = self.vb.putrefactionCount + 1
		specWarnPutrefaction:Show(self.vb.putrefactionCount)
		specWarnPutrefaction:Play("watchstep")
		timerPutrefaction:Start()
		timerPutrefactionCD:Stop()
		timerPutrefactionCD:Start(nil, self.vb.putrefactionCount + 1)
	end
end
