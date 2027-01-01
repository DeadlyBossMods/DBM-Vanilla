if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("RebornCouncil", "DBM-Raids-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")

mod:SetZone(2856)
mod:SetEncounterID(3188)

mod:SetCreatureID(240795, 240809, 240810)
mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 1231264 1231095",
		"SPELL_CAST_SUCCESS 1236306 1231383 1236220",
		"SPELL_AURA_APPLIED_DOSE 1236125",
		"UNIT_POWER_UPDATE_UNFILTERED"
	)

	-- Blades of Light: Dodge this
	local timerBlades		= mod:NewCDNPTimer(27, 1231264)
	local warnBlades	= mod:Warning({type = "dodge", spellId = 1231264, color = 4, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn1231264dodge2"})

	-- Divine Avatar, why does this have two spell IDs?
	local warnAvatar = mod:Warning({type = "spell", spellId = 1236306, color = 1, legacyOption = "announce1236306spell"})

	-- Peeled Secrets, interrupt this
	local warnSecrets = mod:Warning({type = "interrupt", spellId = 1231095, color = 1, special = true, optionDefault = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1231095interrupt"})

	-- Volcanic unrest, seems hard to avoid but is avoidable (by hugging the wall in certain spots)
	mod:NewGtfo{antiSpam = 10, spell = 1236157, spellDamage = 1236157, spellPeriodicDamage = 1236157}

	local berserkTimer = mod:NewBerserkTimer(600)

	-- Whirlwind
	local specialWarningWWSoon = mod:Warning({type = "soon", spellId = 1231312, color = 2, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1231312soon"})

	-- Slow
	local timerSlow = mod:NewCDNPTimer(30, 1236220) -- 30 to 50 seconds :/

	-- Tank debuff
	local warnRendFlesh = mod:Warning({type = "stackyou", spellId = 1236125, color = 1, special = true, stacks = 2, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn1236125stack"})


	mod:AddInfoFrameOption()

	local wwNameplateActive
	function mod:OnCombatStart(delay)
		wwNameplateActive = false
		berserkTimer:Start(-delay)
		if self.Options.InfoFrame then
			DBM.InfoFrame:Show(10, "bosshealth", self)
			self.bossHealthUpdateTime = 0.5
		end
	end

	function mod:UNIT_POWER_UPDATE_UNFILTERED(uId)
		if self:GetUnitCreatureId(uId) == 240795 then
			local guid = UnitGUID(uId)
			if not guid then return end
			local power = UnitPower(uId) / UnitPowerMax(uId)
			if power >= 0.9 then
				if uId and uId:match("^nameplate") and self:AntiSpam(10) then
					specialWarningWWSoon:Show()
					specialWarningWWSoon:Play("watchstep")
				end
				if not wwNameplateActive then -- We used to have some problems with setting the same twice with the Plater integration, just making sure to avoid that here
					DBM.Nameplate:Show(true, guid, 1680, nil, nil, nil, true) -- Different spell ID on purpose, I've had problems with the normal buff icons vs. boss mod icons using the same spell ID, so whatever
					wwNameplateActive = true
				end
			elseif power <= 0.5 then
				wwNameplateActive = false
				DBM.Nameplate:Hide(true, guid, 1680)
			end
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(1231264) then
			timerBlades:Start(nil, args.sourceGUID)
			warnBlades:Show()
			warnBlades:Play("watchfeet")
		elseif args:IsSpell(1231095) then
			if self:CheckInterruptFilter(args.sourceGUID, nil, true) then
				warnSecrets:Show(args.sourceName)
				warnSecrets:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(1236306, 1231383) then
			warnAvatar:Show()
		elseif args:IsSpell(1236220) then
			timerSlow:Start(nil, args.sourceGUID)
		end
	end

	function mod:SPELL_AURA_APPLIED_DOSE(args)
		if args:IsSpell(1236125) and args:IsPlayer() then
			if args.amount >= 2 then
				warnRendFlesh:Show(args.amount)
				warnRendFlesh:Play("stackhigh")
			end
		end
	end
end
