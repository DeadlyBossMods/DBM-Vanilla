local mod	= DBM:NewMod("KazzakClassicVanilla", "DBM-Azeroth")
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod:SetCreatureID(230302)
else
	mod:SetCreatureID(12397)--121818 TW ID, 12397 classic ID
end
mod:SetEncounterID(3026)--Sod Encounter ID
mod:EnableWBEngageSync()--Enable syncing engage in outdoors

mod:RegisterCombat("combat_yell", L.Pull)
if DBM:IsRestricted() then
	mod:SetModelID(12449)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 21341",
		"SPELL_AURA_APPLIED 21056"
	)

	--Regular Warnings
	local warningMark				= mod:Warning({type = "target", spellId = 21056, color = 3, noFilter = true, legacyOption = "announce21056target"})
	local warningShadowBoltVolley	= mod:Warning({type = "spell", spellId = 21341, color = 1, legacyOption = "announce21341spell"})

	--Special Warnings
	local warnMark				= mod:Warning({type = "you", spellId = 21056, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn21056you"})--No Yell on purpose, outdoor chat restrictions and all

	local enrageTimer				= mod:NewBerserkTimer(180)

	--Timers seem totally random, like 5-40 type random nonsense, so are utterly worthless
	--local timerMarkCD				= mod:NewCDTimer(19.1, 21056, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	--local timerShadowBoltVolleyCD	= mod:NewCDTimer(7.6, 21341, nil, nil, nil, 2)

	--mod:AddReadyCheckOption(48620, false)

	function mod:OnCombatStart(delay, yellTriggered)
		if yellTriggered then
			--timerShadowBoltVolleyCD:Start(11.5-delay)
			--timerMarkCD:Start(14.1-delay)
		end
		if IsInInstance() or yellTriggered then -- To unreliable for random outdoor pull timers
			enrageTimer:Start(180-delay)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(21341) and args:IsSrcTypeHostile() then
			warningShadowBoltVolley:Show()
			--timerShadowBoltVolleyCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(21056) then
			self:SendSync("Mark", args.destName)
			if self:AntiSpam(5, 1) then
				if args:IsPlayer() then
					warnMark:Show()
					warnMark:Play("targetyou")
				else
					warningMark:Show(args.destName)
				end
			end
		end
	end

	do
		local playerName = UnitName("player")

		function mod:OnSync(msg, targetName, sender)
			if not self:IsInCombat() then return end
			if msg == "Mark" and sender and self:AntiSpam(5, 1) then
				if targetName == playerName then
					warnMark:Show()
					warnMark:Play("targetyou")
				else
					warningMark:Show(targetName)
				end
			end
		end
	end
end
