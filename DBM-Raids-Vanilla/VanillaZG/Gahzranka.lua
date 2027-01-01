local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local isWrath = DBM:IsWrath()
local catID
if isBCC or isClassic then
	catID = 4
elseif isWrath then--Wrath classic
	catID = 3
else--Cataclysm classic
	catID = 5
end
local mod	= DBM:NewMod("Gahzranka", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(15114)
mod:SetEncounterID(790)
mod:SetModelID(15288)
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 16099 22421"
	)

	local warnBreath	= mod:Warning({type = "cast", spellId = 16099, color = 2, legacyOption = "announce16099cast"})
	local warnGeyser	= mod:Warning({type = "cast", spellId = 22421, color = 2, legacyOption = "announce22421cast"})

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(16099) then
			warnBreath:Show()
		elseif args:IsSpell(22421) then
			warnGeyser:Show()
		end
	end
end
