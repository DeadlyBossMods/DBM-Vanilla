if not DBM:IsSeasonal("SeasonOfDiscovery") then return end--If not SoM/SoD, these two bosses load separately
--Above check no longer works on aniversary realms. So it's just disabled in toc instead since this version of fight currently no longer exists on any classic flavor
local mod	= DBM:NewMod("EbonrocandFlamegor", "DBM-Raids-Vanilla", 5)
local L		= mod:GetLocalizedStrings()
if DBM:IsSeasonal("SeasonOfDiscovery") then
	mod.statTypes = "normal,heroic,mythic"
else
	mod.statTypes = "normal"
end
mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(14601, 11981)
mod:SetEncounterID(614, 615, 2566)
mod:SetModelID(6377)
mod:SetZone(469)
mod:RegisterCombat("combat")
mod:SetBossHPInfoToHighest()
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 22539",
		"SPELL_CAST_SUCCESS 23340 23342 368515 368521 368941 369080 369105 369103",
		"SPELL_AURA_APPLIED 23340 23342 368515 368521 467732 467764",
		"SPELL_AURA_APPLIED_DOSE 368515 368521",
		"SPELL_AURA_REMOVED 23340 23342"
	)
	--LEGACY NOTES FROM Season of Mastery, which had original version of This revised fight
	--Changes from non SoM (besides bosses being linked together)
	--Wing buffet changed from channeled to instant cast
	--Shadow of Ebonroc and Frenzy are spell linked (always cast at same time)
	--Shadow flame and Wing Buffet also spell linked, always cast when other drake casts it
	--All CDs changed to ~25
	--[[
	(ability.id = 23339 or ability.id = 22539) and type = "begincast"
	 or (ability.id = 368942 or ability.id = 23342 or ability.id = 369103 or ability.id = 369105 or ability.id = 23340 or ability.id = 368515 or ability.id = 368521) and type = "cast"
	--]]
	--Both
	--[[
	-- Flamegor Wing Buffet: 368941 and 369080, 368941 has _START but 0 cast time
	-- Ebonroc Wing Buffet: 369105 and 369103, neither has _START events
	-- Just triggering on all of them with a spam filter
	"Wing Buffet-368941-npc:14601-00007DABF1 = pull:42.6, 25.9, 77.7, 25.9, 25.8, 26.0, 25.9, 25.9, 25.9",
	"Wing Buffet-369080-npc:11981-00007DABF1 = pull:42.6, 25.9, 77.7, 25.9, 25.8, 26.0, 25.9, 25.9, 25.9",
	"Wing Buffet-369103-npc:14601-00007DABF1 = pull:40.1, 25.9, 25.9, 25.9, 25.9, 25.9, 25.9, 26.0, 25.9, 25.9, 25.9",
	"Wing Buffet-369105-npc:11981-00007DABF1 = pull:40.1, 25.9, 25.9, 25.9, 25.9, 25.9, 25.9, 26.0, 25.9, 25.9, 25.9",
	]]
	mod:AddTimerLine(DBM_COMMON_L.BOTH)
	--Regular Warnings
	local warnWingBuffet		= mod:Warning({type = "spell", spellId = 368941, color = 1, legacyOption = "announce368941spell"})
	local warnShadowFlame		= mod:Warning({type = "cast", spellId = 22539, color = 1, legacyOption = "announce22539cast"})
	--Special Warnings
	local warnStop			= mod:Warning({type = "spell", spellId = 467732, color = 2, special = true, voiceVersion = 2, voice = "stopmove", legacyOption = "SpecWarn467732spell"})
	local warnGo			= mod:Warning({type = "spell", spellId = 467764, color = 2, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn467764spell"})
	local timerWingBuffet		= mod:NewNextTimer(25.9, 368941, nil, nil, nil, 2)
	local warnWingBuffetSoon	= mod:Warning({type = "soon", spellId = 368941, color = 1, special = true, optionDefault = "Tank", legacyOption = "SpecWarn368941soon"})
	local timerShadowFlameCD	= mod:NewCDTimer(25, 22539)--25-32
	local TimerBrandCD			= mod:NewTimer(13, "TimerBrandCD", 368521, nil, nil, 3)
	local timerStop				= mod:NewCDTimer(20, 467732, nil, nil, nil, 5) -- TODO: 20 seconds is probably way off but a reasonable lower bound
	local timerGo				= mod:NewCDTimer(20, 467764, nil, nil, nil, 5)
	--Ebonroc
	mod:AddTimerLine(L.Ebonroc)
	--Regular Warnings
	local warnShadow			= mod:Warning({type = "target", spellId = 23340, color = 3, optionDefault = "Tank|Healer", optionVersion = 2, noFilter = true, legacyOption = "announce23340target2"})
	--Special Warnings
	local warnShadowYou		= mod:Warning({type = "you", spellId = 23340, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn23340you"})
	local warnShadowTaunt		= mod:Warning({type = "taunt", spellId = 23340, color = 1, special = true, voiceVersion = 2, voice = "tauntboss", legacyOption = "SpecWarn23340taunt"})
	local warnBrandofShadow	= mod:Warning({type = "stackyou", spellId = 368515, color = 1, special = true, stacks = 4, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn368515stack"})
	local timerShadowCD			= mod:NewVarTimer("v16.2-26", 23340, nil, "Tank|Healer", 3, 5, nil, DBM_COMMON_L.TANK_ICON)
	local timerShadow			= mod:NewTargetTimer(8, 23340, nil, "Tank|Healer", 3, 5, nil, DBM_COMMON_L.TANK_ICON)
	--Flamegore
	mod:AddTimerLine(L.Flamegore)
	--Regular Warnings
	local warnFrenzy			= mod:Warning({type = "spell", spellId = 23342, color = 2, optionDefault = "Tank|RemoveEnrage|Healer", optionVersion = 5, legacyOption = "announce23342spell5"})
	--Special Warnings
	local warnFrenzyDispel		= mod:Warning({type = "dispel", spellId = 23342, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 6, voice = "enrage", legacyOption = "SpecWarn23342dispel"})
	local warnBrandofFlame	= mod:Warning({type = "stackyou", spellId = 368521, color = 1, special = true, stacks = 4, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn368521stack"})
	local timerFrenzyCD			= mod:NewVarTimer("v16.2-26", 23342, nil, "Tank|RemoveEnrage|Healer", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)local timerFrenzy	 		= mod:NewBuffActiveTimer(10, 23342, nil, "Tank|RemoveEnrage|Healer", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
	-- Polyfill because I don't feel like this justifies a forced core update
	local function isBlackEssenceEnabled()
		if mod.IsBwlBlackEssenceEnabled then
			return mod:IsBwlBlackEssenceEnabled()
		else
			return DBM:UnitDebuff("player", 467047) ~= nil
		end
	end
	function mod:OnCombatStart(delay)
		--Both
		TimerBrandCD:Start(15.8-delay)
		if isBlackEssenceEnabled() then
			timerStop:Start(24 - delay)
		end
		timerShadowFlameCD:Start(29-delay)--29-50, yep, classic for you
		timerWingBuffet:Start(40-delay)--40-42, better than shadow flame
		warnWingBuffetSoon:Schedule(36)
		--Ebon
		timerShadowCD:Start()
		--Flame
		timerFrenzyCD:Start()
	end
	function mod:SPELL_CAST_START(args)--did not see ebon use any of these abilities
		if args:IsSpell(22539) and self:AntiSpam(3, 1) then
			warnShadowFlame:Show()
			timerShadowFlameCD:Start()
		end
	end
	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(23342) then
			if warnFrenzyDispel.option and self.Options[warnFrenzyDispel.option] then
				warnFrenzyDispel:Show(args.sourceName)
				warnFrenzyDispel:Play("enrage")
			else
				warnFrenzy:Show()
			end
			timerFrenzyCD:Start()
		elseif args:IsSpell(23340) then
			timerShadowCD:Start()
		elseif args:IsSpell(368515, 368521) and self:AntiSpam(3, 3) then
			TimerBrandCD:Start()
		elseif args:IsSpell(368941, 369080, 369105, 369103) and self:AntiSpam(3, "WingBuffet") then
			warnWingBuffet:Show()
			timerWingBuffet:Start()
			warnWingBuffetSoon:Schedule(21)
		end
	end
	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(23342) then
			timerFrenzy:Start()
		elseif args:IsSpell(23340) then
			if args:IsPlayer() then
				warnShadowYou:Show()
				warnShadowYou:Play("targetyou")
			else
				--Can't use GetNumAliveTanks in classic, rip
				if (warnShadowTaunt.option and self.Options[warnShadowTaunt.option]) and (self:IsTank() or not DBM.Options.FilterTankSpec) and self:CheckNearby(12, args.destName) then
					warnShadowTaunt:Show(args.destName)
					warnShadowTaunt:Play("tauntboss")
				else
					warnShadow:Show(args.destName)
				end
			end
			timerShadow:Start(args.destName)
		elseif args:IsSpell(368515) then
			local amount = args.amount or 1
			--if adds all dead, should be swapping at about 6-7. If they aren't all dead, it'll start throwing emergency warnings at 8+
			if amount >= 4 then
				if args:IsPlayer() then
					warnBrandofShadow:Show(amount)
					warnBrandofShadow:Play("stackhigh")
				end
			end
		elseif args:IsSpell(368521) then
			local amount = args.amount or 1
			--if adds all dead, should be swapping at about 6-7. If they aren't all dead, it'll start throwing emergency warnings at 8+
			if amount >= 4 then
				if args:IsPlayer() then
					warnBrandofFlame:Show(amount)
					warnBrandofFlame:Play("stackhigh")
				end
			end
		elseif args:IsSpell(467732) and args:IsPlayer() then
			warnStop:Show()
			warnStop:Play("stopmove")
			if timerGo then
				timerGo:Start()
			end
		elseif args:IsSpell(467764) and args:IsPlayer() then
			warnGo:Show()
			warnGo:Play("justrun")
			if timerStop then
				timerStop:Start()
			end
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
	function mod:SPELL_AURA_REMOVED(args)--did not see ebon use any of these abilities
		if args.spellId == 23342 then
			timerFrenzy:Stop()
		elseif args.spellId == 23340 then
			timerShadow:Stop(args.destName)
		end
	end
end
