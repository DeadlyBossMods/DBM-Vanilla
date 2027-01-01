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
local mod = DBM:NewMod("Bloodlord", "DBM-Raids-Vanilla", catID)
local L = mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(11382, 14988)
mod:SetEncounterID(787)
mod:SetModelID(11288)
mod:SetHotfixNoticeRev(20200418000000)--2020, 04, 18
mod:SetZone(309)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 24314 24318 16856",
		"CHAT_MSG_MONSTER_YELL"
	)

	--TODO, actual timer for abilities. Tank swap for mortal?
	--Regular Warnings
	local warnEnrage	= mod:Warning({type = "spell", spellId = 24318, color = 2, optionDefault = "Tank|Healer", optionVersion = 2, legacyOption = "announce24318spell2"})
	local warnGaze		= mod:Warning({type = "target", spellId = 24314, color = 3, noFilter = true, legacyOption = "announce24314target"})
	local warnMortal	= mod:Warning({type = "target", spellId = 16856, color = 1, optionDefault = "Tank|Healer", optionVersion = 2, noFilter = true, legacyOption = "announce16856target2"})

	--Special Warnings
	local warnGazeCast	= mod:Warning({type = "stopcast", spellId = 24314, color = 3, special = true, voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn24314cast"})

	local timerGaze 	= mod:NewTargetTimer(6, 24314, nil, nil, nil, 3)
	local timerMortal	= mod:NewTargetTimer(5, 16856, nil, "Tank|Healer", 2, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(24314) then
			timerGaze:Start(args.destName)
		elseif args:IsSpell(24318) and args:IsDestTypeHostile() then
			warnEnrage:Show()
		elseif args:IsSpell(16856) and args:IsDestTypePlayer() then
			warnMortal:Show(args.destName)
			timerMortal:Start(args.destName)
		end
	end

	--Yell gives target 1.5-2 seconds faster than combat log, so we attempt to parse it first
	--Combat log is used as fallback and to start the duration timer
	function mod:CHAT_MSG_MONSTER_YELL(msg, mob, _, _, targetName)
		if msg:find(L.GazeYell) and targetName then
			if self:AntiSpam(3, targetName) then
				if targetName == UnitName("player") then
					warnGazeCast:Show()
					warnGazeCast:Play("stopcast")
				else
					warnGaze:Show(targetName)
				end
			end
		end
	end
end
