local mod	= DBM:NewMod("GluthVanilla", "DBM-Raids-Vanilla", 1)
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
mod:SetCreatureID(15932)
mod:SetEncounterID(1108)
mod:SetModelID(16064)
mod:SetZone(533)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 29685 28371",
		"SPELL_AURA_APPLIED 26662 28371",
		"SPELL_AURA_REMOVED 28371",
		"SPELL_DAMAGE 28375"
	)

	--TODO, is it really nessesarly to use SPELL_DAMAGE here?
	--Regular Warnings
	local warnEnrage		= mod:Warning({type = "spell", spellId = 26662, color = 3, legacyOption = "announce26662spell"})
	local warnFrenzy		= mod:Warning({type = "spell", spellId = 28371, color = 2, optionDefault = "Tank|RemoveEnrage|Healer", optionVersion = 2, legacyOption = "announce28371spell2"})
	local warnDecimate		= mod:Warning({type = "count", spellId = 28374, color = 2, icon = "136075", legacyOption = "announce28374count"}) -- Retail uses this icon for Decimate
	local warnRoar			= mod:Warning({type = "spell", spellId = 29685, color = 1, legacyOption = "announce29685spell"})

	--Special Warnings
	local warnFrenzyDispel	= mod:Warning({type = "dispel", spellId = 28371, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 6, voice = "enrage", legacyOption = "SpecWarn28371dispel"})

	local timerFrenzy		= mod:NewBuffActiveTimer(8, 28371, nil, "Tank|RemoveEnrage|Healer", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
	local timerFrenzyCD		= mod:NewVarTimer("v8.1-11.4", 28371, nil, "RemoveEnrage", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
	local timerRoarCD		= mod:NewVarTimer("v17.8-22.7", 29685, nil, nil, nil, 2)

	mod.vb.decimateCount = 0

	function mod:OnCombatStart()
		self.vb.decimateCount = 0
		timerFrenzyCD:Start("v9.6-11.3")
		timerRoarCD:Start("v17.8-24.3")
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(29685) then
			warnRoar:Show()
			timerRoarCD:Start()
		elseif args:IsSpell(28371) then
			timerFrenzyCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(28371) and args:IsDestTypeHostile() then
			if warnFrenzyDispel.option and self.Options[warnFrenzyDispel.option] then
				warnFrenzyDispel:Show(args.destName)
				warnFrenzyDispel:Play("enrage")
			else
				warnFrenzy:Show()
			end
			timerFrenzy:Start()
		elseif args:IsSpell(26662) then
			warnEnrage:Show()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(28371) and args:IsDestTypeHostile() then
			timerFrenzy:Stop()
		end
	end

	do
		local Decimate = DBM:GetSpellName(28375)--Classic Note
		function mod:SPELL_DAMAGE(_, _, _, _, _, _, _, _, spellId, spellName)
			if (spellId == 28375 or spellName == Decimate) and self:AntiSpam(20) then
				self.vb.decimateCount = self.vb.decimateCount + 1
				warnDecimate:Show(self.vb.decimateCount)
				--timerDecimate:Start()
				--warnDecimateSoon:Schedule(96)
			end
		end
	end
end
