local mod	= DBM:NewMod("FaerlinaVanilla", "DBM-Raids-Vanilla", 1)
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
mod:SetCreatureID(15953)
mod:SetEncounterID(1110)
mod:SetModelID(15940)
mod:SetZone(533)

mod:RegisterCombat("combat_yell", L.Pull1, L.Pull2, L.Pull3, L.Pull4)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 28798 28732 28794",
		"SPELL_AURA_REFRESH 28732",
		"SPELL_AURA_REMOVED 28732",
		"UNIT_DIED"
	)

	--Regular Warnings
	local warnEmbraceActive		= mod:Warning({type = "spell", spellId = 28732, color = 0, legacyOption = "announce28732spell"})
	local warnEmbraceExpire		= mod:Warning({type = "fadesoon", spellId = 28732, color = 1, legacyOption = "announce28732fadesoon"})
	local warnEmbraceExpired	= mod:Warning({type = "fades", spellId = 28732, color = 2, legacyOption = "announce28732fades"})
	local warnEnrage			= mod:Warning({type = "spell", spellId = 28131, color = 3, legacyOption = "announce28131spell"})

	--Special Warnings
	local warnEnrageDefensive		= mod:Warning({type = "defensive", spellId = 28131, color = 3, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn28131defensive"})
	local warnGTFO			= mod:Warning({type = "gtfo", spellId = 28794, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn28794gtfo"})

	local timerEmbrace			= mod:NewBuffActiveTimer(30, 28732)
	local timerEnrageCD			= mod:NewVarTimer("v56-76", 28131, nil, "RemoveEnrage", nil, 6, nil, DBM_COMMON_L.ENRAGE_ICON)-- 56-76

	mod.vb.enraged = false

	function mod:OnCombatStart()
		timerEnrageCD:Start(56)
		self.vb.enraged = false
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(28798) and args:IsDestTypeHostile() then -- Frenzy
			self.vb.enraged = true
			if self:IsTanking("player", nil, nil, nil, args.destGUID) then--Basically, HAS to be bosses current target
				warnEnrageDefensive:Show()
				warnEnrageDefensive:Play("defensive")
			else
				warnEnrage:Show()
			end
		elseif args:IsSpell(28732) and args:GetDestCreatureID() == 15953 and self:AntiSpam(5, "embrace") then
			warnEmbraceExpire:Cancel()
			timerEnrageCD:Stop()
			if self.vb.enraged then
				timerEnrageCD:Start()
			end
			timerEmbrace:Start()
			warnEmbraceActive:Show()
			warnEmbraceExpire:Schedule(25)
			self.vb.enraged = false
		elseif args:IsSpell(28794) and args:IsPlayer() then--Rain of Fire
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		end
	end

	function mod:SPELL_AURA_REFRESH(args)
		if args:IsSpell(28732) and args:GetDestCreatureID() == 15953 then
			warnEmbraceExpire:Cancel()
			timerEmbrace:Start()
			warnEmbraceExpire:Schedule(25)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(28732) and args:GetDestCreatureID() == 15953 and self:AntiSpam(5, "embraceRemove") then
			warnEmbraceExpire:Cancel()
			warnEmbraceExpired:Show()
		end
	end

	function mod:UNIT_DIED(args)
		if self:GetCIDFromGUID(args.destGUID) == 15953 then
			warnEmbraceExpire:Cancel()
		end
	end
end
