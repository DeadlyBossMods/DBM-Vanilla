local mod	= DBM:NewMod("CouncilofThorns", "DBM-Raids-Forever", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:EnableGenericTrash()--REMOVE when hardcoded disambiguation added
mod:SetEncounterID(3347)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(2981)

mod:RegisterCombat("combat")

--TODO, record custom audio for https://www.wowhead.com/forever/spell=1289126/emerald-weakness and https://www.wowhead.com/forever/spell=1289131/astral-weakness
--TODO https://www.wowhead.com/forever/spell=1335345/arcane-weakness also a thing? it only affected single player while others consistently affected half the raid
--mod:AddAuraSoundOption(1289126, true, 1289126, 1, 1, "emeraldyou", 21, 0)--Emerald Weakness
--mod:AddAuraSoundOption(1289131, true, 1289131, 1, 1, "astralyou", 21, 0)--Astral Weakness
mod:AddAuraSoundOption(1289130, true, 1289130, 1, 2, "watchfeet", 8, 0)--Hurricane GTFO

--Baelin Ashleaf's Tiger's Fury (1289238): 30 s, dispel type Enrage, so Tranquilizing Shot removes it. It's an instant, and his
--shapeshifts don't reach addons reliably (one model change in 2 pulls; his power type stays rage), but his cycle is fixed: Cat Form
--6.0-6.1 s after the pull, Tiger's Fury 15.7-15.9 s after that, all of it every 70.0-70.5 s (2 long pulls, 5 casts). So it runs on
--time from the pull; the warning comes up to 0.6 s after the cast, while the buff lasts 30 s.
--Lady Starsong's Moonfire (1280468, magic, ~9 s) is an instant on a random player, 15.4-20.7 s apart: nothing for a dispel warning.
local warnTigersFury			= mod:Warning({type = "dispel", spellId = 1289238, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn1289238dispel"})

local timerTigersFuryCD			= mod:NewCDCountTimer(70.3, 1289238, nil, "RemoveEnrage", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)

mod.vb.furyCount = 0

---@param self DBMMod
local function tigersFury(self)
	self.vb.furyCount = self.vb.furyCount + 1
	warnTigersFury:Show(L.Baelin)
	warnTigersFury:Play("enrage")
	timerTigersFuryCD:Start(70.3, self.vb.furyCount + 1)
	self:Schedule(70.3, tigersFury, self)
end

function mod:OnLimitedCombatStart(delay)
	self.vb.furyCount = 0
	timerTigersFuryCD:Start(22.1 - delay, 1)
	self:Schedule(22.1 - delay, tigersFury, self)
end
