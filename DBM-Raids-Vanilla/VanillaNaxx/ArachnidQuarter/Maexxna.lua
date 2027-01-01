local mod	= DBM:NewMod("MaexxnaVanilla", "DBM-Raids-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod.statTypes = "normal,heroic,mythic"
else
	mod.statTypes = "normal"
end

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetMinSyncRevision(20260523000000) -- 2026, May 23rd
mod:SetCreatureID(15952)
mod:SetEncounterID(1116)
mod:SetModelID(15928)
mod:SetZone(533)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 28622 28747",
		"SPELL_CAST_SUCCESS 29484",
		"UNIT_SPELLCAST_SUCCEEDED"
	)

	--Regular Warnings
	local warnWebWrap		= mod:Warning({type = "target", spellId = 28622, color = 1, optionDefault = "RangedDps|Healer", legacyOption = "announce28622target"})
	local warnEnrage 		= mod:Warning({type = "spell", spellId = 28747, color = 3, legacyOption = "announce28747spell"})
	local warnEnrageSoon	= mod:Warning({type = "soon", spellId = 28747, color = 1, legacyOption = "announce28747soon"})
	local warnSpidersNow	= mod:Warning({type = "spell", spellId = 29434, color = 3, icon = "134321", legacyOption = "announce29434spell"})
	local warnSpidersSoon	= mod:Warning({type = "soon", spellId = 29434, color = 1, icon = "134321", legacyOption = "announce29434soon"})
	local warnWebSprayNow	= mod:Warning({type = "spell", spellId = 29484, color = 3, legacyOption = "announce29484spell"})
	local warnWebSpraySoon	= mod:Warning({type = "soon", spellId = 29484, color = 2, legacyOption = "announce29484soon"})

	--Special Warnings
	local warnWebWrapSwitch	= mod:Warning({type = "switch", spellId = 28622, color = 1, special = true, optionDefault = "RangedDps|Healer", optionVersion = 2, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn28622switch2"})
	local warnSpiders	= mod:Warning({type = "adds", spellId = 29434, color = 2, special = true, optionDefault = "Dps", voiceVersion = 2, iconOverride = "134321", voice = "killmob", legacyOption = "SpecWarn29434adds"})
	local yellWebWrap		= mod:NewYell(28622)

	local timerWebSpray		= mod:NewNextTimer(40.5, 29484, nil, nil, nil, 2)
	local timerWebWrap		= mod:NewVarTimer("v39.6-40.9", 28622, nil, "RangedDps|Healer", nil, 3)
	local timerSpider		= mod:NewNextTimer(30.7, 29434, nil, nil, nil, 1, "134321")

	mod.vb.warnEnrageSoon = false

	function mod:OnCombatStart()
		self.vb.warnEnrageSoon = false
		warnWebSpraySoon:Schedule(35.5)
		timerWebSpray:Start()
		timerWebWrap:Start("v18.2-20.1")
		warnSpidersSoon:Schedule(25.7)
		timerSpider:Start()
		self:RegisterShortTermEvents(
			"UNIT_HEALTH"
		)
	end

	function mod:OnCombatEnd()
		self:UnregisterShortTermEvents()
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(28622) then
			warnWebWrap:CombinedShow(0.5, args.destName)
			if args.destName == UnitName("player") then
				warnWebWrapSwitch:Cancel()
				warnWebWrapSwitch:CancelVoice()
				yellWebWrap:Yell()
			elseif self:AntiSpam(3, 1) then
				warnWebWrapSwitch:Schedule(0.5)
				warnWebWrapSwitch:ScheduleVoice(0.5, "targetchange")
				timerWebWrap:Start()
			end
		elseif args:IsSpell(28747) then
			warnEnrage:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(29484)then -- Web Spray
			warnWebSprayNow:Show()
			warnWebSpraySoon:Schedule(35.5)
			timerWebSpray:Start()
			warnSpidersSoon:Schedule(25.7)
			timerSpider:Start()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 29434 then
			self:SendSync("SpidersNow")
		end
	end

	function mod:UNIT_HEALTH(uId)
		if self:GetUnitCreatureId(uId) == 15952 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.35 then
			self:SendSync("EnrageSoon")
			self:UnregisterShortTermEvents()
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "EnrageSoon" and not self.vb.warnEnrageSoon then
			self.vb.warnEnrageSoon = true
			warnEnrageSoon:Show()
		elseif msg == "SpidersNow" then
			timerSpider:Stop()
			if (warnSpiders.option and self.Options[warnSpiders.option]) then
				warnSpiders:Show()
				warnSpiders:Play("killmob")
			else
				warnSpidersNow:Show()
			end
		end
	end
end
