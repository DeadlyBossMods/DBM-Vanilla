if not DBM:IsSeasonal("SeasonOfDiscovery") then return end
local mod	= DBM:NewMod("Beatrix", "DBM-Raids-Vanilla", 11)
local L		= mod:GetLocalizedStrings()
mod.statTypes = "normal,heroic,mythic"
mod:SetRevision("@file-date-integer@")
mod:SetZone(2856)
mod:SetEncounterID(3187)
mod:SetCreatureID(240812)
mod:RegisterCombat("combat")
mod:SetWipeTime(30)
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 1236174 1232389 1236162 1236182 1232390",
		"SPELL_AURA_REFRESH 1232389",
		"CHAT_MSG_MONSTER_YELL",
		"NAME_PLATE_UNIT_ADDED"
	)
	local startTimer = mod:NewCombatTimer(185)
	-- Froggers
	local timerFroggers = mod:NewCastTimer(30, 1232690)
	--Regular Warnings
	local warnFroggers = mod:Warning({type = "soon", spellId = 1232690, color = 1, legacyOption = "announce1232690soon"})
	--Special Warnings
	local warnFroggersDodgeLoc = mod:Warning({type = "dodgeloc", spellId = 1232690, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn1232690dodgeloc"})
	-- Cannons
	local timerCannons = mod:NewCastTimer(15, 24933)
	local warnCannons = mod:Warning({type = "dodge", spellId = 24933, color = 1, special = true, legacyOption = "SpecWarn24933dodge"})
	-- Meteor
	local timerMeteor = mod:NewCastTimer(19.2, 1231946)
	local warnMeteor = mod:Warning({type = "soak", spellId = 1231946, color = 2, special = true, voiceVersion = 12, voice = "helpsoak", legacyOption = "SpecWarn1231946soak"})
	-- This fight is full of dispellable debuffs that stack up in bad ways
	-- Currently just showing for dispellers, but do we maybe want some logic for warning if a tank gets certain stacks too high?
	local warnSheep = mod:Warning({type = "spell", spellId = 1236174, color = 1, optionDefault = "MagicDispeller", optionVersion = 2, legacyOption = "announce1236174spell2"})
	local warnHolyFire = mod:Warning({type = "target", spellId = 1236162, color = 2, optionDefault = "MagicDispeller", optionVersion = 2, noFilter = true, legacyOption = "announce1236162target2"})
	local warnCrusaderStrike = mod:Warning({type = "target", spellId = 1236182, color = 2, optionDefault = "MagicDispeller", optionVersion = 2, noFilter = true, legacyOption = "announce1236182target2"})
	-- This seems to be a *buff* that needs to be healed to 100%
	--Regular Warnings
	local warnRosesThorns = mod:Warning({type = "target", spellId = 1232390, color = 2, noFilter = true, legacyOption = "announce1232390target"})
	--Special Warnings
	local warnRosesThornsSpell = mod:Warning({type = "spell", spellId = 1232390, color = 2, special = true, optionDefault = "Healer", voiceVersion = 8, voice = "healfull", legacyOption = "SpecWarn1232390spell"})
	-- Probably a special warning if you are targeted (as you are tanking) TBD
	local warnBlade = mod:Warning({type = "target", spellId = 1232389, color = 2, noFilter = true, legacyOption = "announce1232389target"})
	-- Hotfix just says that's it 10 minutes now, I'm just gonna assume it refers to time from ENCOUNTER_START, in the past the enrage was clearly not triggered by this.
	-- It's impossible to find a log triggering this because there are so many broken logs on warcraftlogs for this fight (also, 10 minutes, how do you even...?)
	local berserkTimer = mod:NewBerserkTimer(600)
	local didSeeBossNP = false
	function mod:OnCombatStart(delay)
		startTimer:Start(120 - delay)
		berserkTimer:Start(-delay)
		self:SetStage(1)
		didSeeBossNP = false
	end
	function mod:NAME_PLATE_UNIT_ADDED(uId) -- Fallback if the yell trigger for phase 2 doesn't work
		if not didSeeBossNP and self:GetUnitCreatureId(uId) == 240812 then
			didSeeBossNP = true
			startTimer:Stop()
			-- not setting phase here as the yell trigger below should be more precise, this is juat a fallback
		end
	end
	local selfSync = false -- TODO: remove this hack once we're sure combat deteciton works
	function mod:CHAT_MSG_MONSTER_YELL(msg, source)
		if msg and msg:match(L.YellFroggers1) then
			selfSync = true
			self:SendSync("Froggers1")
		elseif msg and msg:match(L.YellFroggers2) then
			selfSync = true
			self:SendSync("Froggers2")
		elseif source and source:match(L.CannonMistress) then -- First yell seems unreliable? trigger only on NPC for now
			selfSync = true
			self:SendSync("Cannons2")
		elseif msg == L.YellPhase2 then
			selfSync = true
			self:SendSync("Phase2")
		elseif msg and msg:match(L.YellMeteor) then
			selfSync = true
			self:SendSync("Meteor")
		end
	end
	function mod:OnSync(msg)
		if not self:IsInCombat() and not selfSync then return end -- I don't trust combat detection yet, it's a bit buggy in general in this fight
		if msg == "Froggers1" and self:AntiSpam(30, "Froggers") then
			timerFroggers:Start(36)
			warnFroggers:Show()
			warnFroggersDodgeLoc:Schedule(6, L.Footmen)
			warnFroggersDodgeLoc:ScheduleVoice(6, "watchstep")
		elseif msg == "Froggers2" and self:AntiSpam(25, "Froggers") then
			timerFroggers:Start(20)
			warnFroggers:Show()
			warnFroggersDodgeLoc:Schedule(6, L.Horses)
			warnFroggersDodgeLoc:ScheduleVoice(6, "watchstep")
		elseif msg == "Cannons2" and self:AntiSpam(30, "Cannons") then
			timerCannons:Start()
			warnCannons:Show()
		elseif msg == "Phase2" and self.vb.phase == 1 then
			self:SetStage(2)
			startTimer:Stop()
		elseif msg == "Meteor" and self:AntiSpam(20, "Meteor") then
			timerMeteor:Start()
			warnMeteor:Show()
			warnMeteor:Play("helpsoak")
		end
		selfSync = false
	end
	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(1236174) then
			warnSheep:CombinedShow(0.2, args.destName)
		elseif args:IsSpell(1232389) and self:AntiSpam(10, "Blade") then -- Gets refreshed if you ignore it, looks like it really affects the tank
			warnBlade:Show(args.destName)
		elseif args:IsSpell(1236162) then
			warnHolyFire:CombinedShow(0.2, args.destName)
		elseif args:IsSpell(1236182) then
			warnCrusaderStrike:CombinedShow(0.2, args.destName)
		elseif args:IsSpell(1232390) then
			warnRosesThorns:CombinedShow(0.2, args.destName)
			if self:AntiSpam(5, "RosesThorns") then
				warnRosesThornsSpell:Show()
				warnRosesThornsSpell:Play("healfull")
			end
		end
	end
	mod.SPELL_AURA_REFRESH = mod.SPELL_AURA_APPLIED
end
