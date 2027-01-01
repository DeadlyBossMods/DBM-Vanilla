local mod	= DBM:NewMod("AncientofDecay", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(250076)
mod:SetEncounterID(3344)
mod:SetZone(2981)

mod:RegisterCombat("combat")

--Putrefaction (8 s channel, the boss's only one): Fungi spawn from 1 s in, 6 per second, and each casts Spore Explosion (5 s cast, ~3.3k),
--so explosions run from 6.0 s to 13.1 s after the channel starts. Time-based, not health: first at 24.6-28.3, then 49.3-53.5 apart (4 pulls).
--It's detected as a channel start on a hostile skull-level unit to resync. The boss's other abilities (Putrid Strike, Rotting Breath, Mycosis)
--are instant and invisible to addons.
local warnPutrefaction			= mod:Warning({type = "count", spellId = 1258974, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1258974count"})

local timerPutrefactionCD		= mod:NewVarCountTimer("v49.3-53.5", 1258974, nil, nil, nil, 1)
local timerPutrefaction			= mod:NewBuffActiveTimer(9, 1258974, nil, nil, nil, 2)--8.0 s channel

mod.vb.putrefactionCount = 0

mod:AddAuraSoundOption(1258971, "RemoveDisease", 1258971, 1, 1, "dispelnow", 2, 0)--Mycosis (hard hitting dot, more important dispelthan Foul Disease)
mod:AddAuraSoundOption(1258572, "Tank", 1258572, 1, 3, "tauntboss", 2, 1, nil, nil, "cotank")--Rotting Breath (starting at 2 stacks) start at 1 instead?
--https://www.wowhead.com/forever/spell=1258753/spore-scarred debuff need notable aura sound?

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
		warnPutrefaction:Show(self.vb.putrefactionCount)
		warnPutrefaction:Play("watchstep")
		timerPutrefaction:Start()
		timerPutrefactionCD:Stop()
		timerPutrefactionCD:Start(nil, self.vb.putrefactionCount + 1)
	end
end
