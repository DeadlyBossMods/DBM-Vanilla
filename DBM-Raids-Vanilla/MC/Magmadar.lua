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
local mod	= DBM:NewMod("Magmadar", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(DBM:IsSeasonal("SeasonOfDiscovery") and 228430 or 11982)
mod:SetEncounterID(664)
mod:SetModelID(10193)
mod:SetHotfixNoticeRev(20240724000000)
mod:SetZone(409)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	mod:AddAuraSoundOption(19451, "RemoveEnrage", 19451, 1, 1, "enrage", 2, 0, nil, nil, "nameplate")
	mod:AddAuraSoundOption(19428, nil, 19428, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 19451",
		"SPELL_AURA_REMOVED 19451",
		"SPELL_CAST_SUCCESS 19408 19451 461125",
		"SPELL_AURA_APPLIED 19428",
		"UNIT_SPELLCAST_SUCCEEDED"
	)

	--[[
	(ability.id = 19408 or ability.id = 19451 or ability.id = 461125) and type = "cast"
	 or ability.id = 19428 and type = "applydebuff"
	--]]
	--TODO, core hound summon not in combat log, so need transcriptor to add alert/timer for that
	--Regular Warnings
	local warnPanic			= mod:Warning({type = "spell", spellId = 19408, color = 1, legacyOption = "announce19408spell"})
	local warnFrenzy		= mod:Warning({type = "spell", spellId = 19451, color = 2, optionDefault = "Tank|RemoveEnrage|Healer", legacyOption = "announce19451spell"})

	--Special Warnings
	local warnFrenzyDispel	= mod:Warning({type = "dispel", spellId = 19451, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn19451dispel"})
	local warnGTFO 		= mod:Warning({type = "gtfo", spellId = 19428, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn19428gtfo"})

	local timerPanicCD		= mod:NewVarTimer("v37.3-66.4", 19408, nil, nil, nil, 2)
	local timerFrenzyCD		= mod:NewVarTimer("v16.1-21.1", 19451, nil, "RemoveEnrage", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
	local timerFrenzy		= mod:NewBuffActiveTimer(8, 19451, nil, "Tank|RemoveEnrage|Healer", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)

	local warnCoreHound--timerCoreHound
	if DBM:IsSeasonal("SeasonOfDiscovery") then
		warnCoreHound		= mod:Warning({type = "spell", spellId = 364727, color = 1, legacyOption = "announce364727spell"})
	--	timerCoreHound		= mod:NewCDTimer(30, 364727, nil, nil, nil, 1)
	end

	function mod:OnCombatStart()
		timerPanicCD:Start("v6.2-11.3")
		timerFrenzyCD:Start("v6.4-11.3")
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(19451) and args:IsDestTypeHostile() then
			if warnFrenzyDispel.option and self.Options[warnFrenzyDispel.option] then
				warnFrenzyDispel:Show(args.destName)
				warnFrenzyDispel:Play("enrage")
			else
				warnFrenzy:Show()
			end
			timerFrenzy:Start()
		elseif args:IsSpell(19428) and args:IsPlayer() and self:AntiSpam(8, 2) then
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(19451) and args:IsDestTypeHostile() then
			timerFrenzy:Stop()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(19408, 461125) then
			warnPanic:Show()
			timerPanicCD:Start()
		elseif args:IsSpell(19451) then
			timerFrenzyCD:Start()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 364727 or spellId == 461131 then--Lower heat levels (confirmed), higher heat levels?
			self:SendSync("CoreHound")
		end
	end

	function mod:OnSync(msg)
		if msg == "CoreHound" and self:AntiSpam(5, 1) then
			warnCoreHound:Show()
	--		timerCoreHound:Start()
		end
	end

	--Snoop BW comms for event as well
	function mod:OnBWSync(msg)
		if msg == "sum" and self:AntiSpam(5, 1) then
			warnCoreHound:Show()
	--		timerCoreHound:Start()
		end
	end
end
