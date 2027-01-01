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
local mod	= DBM:NewMod("Golemagg", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(DBM:IsSeasonal("SeasonOfDiscovery") and 228435 or 11988)--, 11672
mod:SetEncounterID(670)
mod:SetHotfixNoticeRev(20240724000000)
mod:SetZone(409)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:SetModelID(11986)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 20553 19798 461463"
	)
	local warnFallingRocks, yellFallingRocks, timerFallingRocks
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		timerFallingRocks		= mod:NewCDTimer(25, 461463)
		warnFallingRocks		= mod:Warning({type = "dodge", spellId = 461463, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn461463dodge"})
		yellFallingRocks		= mod:NewIconRepeatYell(461463)
	end
	local warnQuake				= mod:Warning({type = "spell", spellId = 19798, color = 1, optionDefault = "Melee", legacyOption = "announce19798spell"})

	--[=[
	Falling Rocks looks like it has the target on CAST_SUCCESS, but only exactly at that moment, it switches immediately after that event
	"<212.30 21:47:43> [UNIT_SPELLCAST_SUCCEEDED] Golemagg the Incinerator(25.8%-0.0%){Target:Preyxy} -Falling Rocks- [[nameplate1:Cast-3-5210-409-10629-461463-000DB3CF61:461463]]",
	"<212.30 21:47:43> [UNIT_SPELLCAST_SUCCEEDED] Golemagg the Incinerator(25.8%-0.0%){Target:Preyxy} -Falling Rocks- [[target:Cast-3-5210-409-10629-461463-000DB3CF61:461463]]",
	"<212.30 21:47:43> [CLEU] SPELL_CAST_SUCCESS##nil##nil#461463#Falling Rocks#nil#nil#nil#nil#nil#nil",
	"<212.30 21:47:43> [UNIT_TARGET] nameplate1#Golemagg the Incinerator#Target: Mafakacoil#TargetOfTarget: Golemagg the Incinerator",
	]=]

	function mod:OnCombatStart()
		if timerFallingRocks then
			timerFallingRocks:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(19798) then
			warnQuake:Show()
		elseif args:IsSpell(461463) then
			warnFallingRocks:Show()
			warnFallingRocks:Play("watchstep")
			timerFallingRocks:Start()
			local name, _, bossUid = self:GetBossTarget(228435) -- The event somehow doesn't have a source
			if name == UnitName("player") and not self:IsTanking("player", bossUid) then -- Exclude tank cause I'm not sure if this logic is even correct
				yellFallingRocks:Show()
			end
		end
	end
end
