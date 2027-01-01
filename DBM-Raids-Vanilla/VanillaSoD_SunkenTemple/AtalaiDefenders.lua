if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("AtalaiDefendersSoD", "DBM-Raids-Vanilla", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(221640, 218868, 221639, 221637, 221638, 223586)--Zul'Lor, Mijan, Zolo, Gasher, Loro, Hukku
mod:SetEncounterID(2954)
mod:SetBossHPInfoToHighest()
--mod:SetUsedIcons(8)
mod:SetHotfixNoticeRev(20240404000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(109)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 446372 438294 446338 438341 438339 23511 446361 438335",
		"SPELL_CAST_SUCCESS 446364 446369 444962 445912 445940 446339 445289 444747 444960 444961 446360 444963 444964",
		"SPELL_AURA_APPLIED 446354 438294",
		"SPELL_AURA_APPLIED_DOSE 445284",
		"SPELL_AURA_REMOVED 445284 438294",
		"SPELL_SUMMON 444962 444963 444964 444747 444960 444961"
	)

	--[[
	(ability.id = 438335 or ability.id = 446372 or ability.id = 438294 or ability.id = 446338 or ability.id = 438341 or ability.id = 438339 or ability.id = 23511 or ability.id = 446361) and type = "begincast"
	 or (ability.id = 446364 or ability.id = 446369 or ability.id = 444962 or ability.id = 445912 or ability.id = 445940 or ability.id = 446339 or ability.id = 445289 or ability.id = 444747 or ability.id = 444960 or ability.id = 444961 or ability.id = 446360 or ability.id = 444963 or ability.id = 444964) and type = "cast"
	--]]
	--TODO, possibly cull less important abilities (or disable by default) if it feels spammy
	--TODO, initial timers from activatd bosses, if they have clean USCS event or emote or something (I don't really want to check all damage events from players to detect this if it can be helped)
	--General
	local warnPhase = mod:Warning({type = "stagechange", spellId = 0, color = 1, noFilter = true, legacyOption = "announce0stagechange"})
	mod:AddSetIconOption("SetIconsOnGhosts", nil, true, 5, {1, 2, 3, 4, 5, 6})

	--Zul'Lor
	--NOTE, if charge is prevented with a fiegn or the like, the corrupted slam doesn't happen
	--Regular Warnings
	local warnFrailty					= mod:Warning({type = "spell", spellId = 446364, color = 1, legacyOption = "announce446364spell"})
	local warnCharge					= mod:Warning({type = "spell", spellId = 446369, color = 1, legacyOption = "announce446369spell"})--Charge target is in out of game combat log but very much doubt it's IN GAME combat log since success levels have target stripped in 1.15.x and later

	--Special Warnings
	local warnCorruptedSlam			= mod:Warning({type = "dodge", spellId = 446372, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn446372dodge"})--Corrupted Slam follows Charge
	--local warnTheClaw					= mod:Warning({type = "you", spellId = 432062, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn432062you"})
	--local yellTheClaw					= mod:NewYell(432062)

	--local timerFrailtyCD				= mod:NewAITimer(9.7, 446364, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)--9.7-30, so disabled for now
	--local timerChargeCD				= mod:NewAITimer(8, 446369, nil, nil, nil, 3)--8-17.8 so disabled for now

	--Mijan
	--Regular Warnings
	local warnThorns					= mod:Warning({type = "target", spellId = 438294, color = 1, noFilter = true, legacyOption = "announce438294target"})
	local warnHealingWard				= mod:Warning({type = "spell", spellId = 438335, color = 2, legacyOption = "announce438335spell"})

	--Special Warnings
	local warnAtalaiSerpentTotem	= mod:Warning({type = "switch", spellId = 445912, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, legacyOption = "SpecWarn445912switch"})
	local warnThornsPurge			= mod:Warning({type = "dispel", spellId = 438294, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn438294dispel"})
	local warnThornsStopDps			= mod:Warning({type = "reflect", spellId = 438294, color = 1, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn438294reflect"})

	local timerThorns					= mod:NewBuffActiveTimer(60, 438294)

	--Zolo
	--Regular Warnings
	local warnUnstableCask				= mod:Warning({type = "spell", spellId = 445940, color = 2, optionDefault = "Healer", legacyOption = "announce445940spell"})--Stun on the tank i believe

	--Special Warnings
	local warnChainLightning		= mod:Warning({type = "interrupt", spellId = 446338, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn446338interrupt"})
	local warnRenew					= mod:Warning({type = "interrupt", spellId = 438341, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn438341interrupt"})
	local warnHealingWave			= mod:Warning({type = "interrupt", spellId = 438339, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn438339interrupt"})
	local warnAtalaiSkeletonTotem	= mod:Warning({type = "switch", spellId = 446339, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn446339switch"})


	--local timerAtalaiSkeletonTotemCD	= mod:NewAITimer(8, 446339, nil, nil, nil, 3)--9-17 so disabled for now
	--Gasher
	local warnSpinningAxes				= mod:Warning({type = "spell", spellId = 445289, color = 1, optionDefault = "Melee", legacyOption = "announce445289spell"})
	local warnFervor					= mod:Warning({type = "stack", spellId = 445284, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce445284stack"})
	local warnFervorFaded				= mod:Warning({type = "fades", spellId = 445284, color = 0, optionDefault = "Tank|Healer", legacyOption = "announce445284fades"})
	--Loro
	local warnDemoShout					= mod:Warning({type = "cast", spellId = 23511, color = 1, legacyOption = "announce23511cast"})
	local warnShieldSlam				= mod:Warning({type = "target", spellId = 446354, color = 1, optionDefault = false, noFilter = true, legacyOption = "announce446354target"})--Cast pretty often, so off by default

	local timerDemoShoutCD				= mod:NewCDTimer(22.8, 23511, nil, nil, nil, 2)
	--Hukku
	--Regular Warnings
	local warnKukkusGuardians			= mod:Warning({type = "spell", spellId = 446360, color = 1, legacyOption = "announce446360spell"})

	--Special Warnings
	local warnShadowBolt			= mod:Warning({type = "interrupt", spellId = 446361, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn446361interrupt"})

	--[[
	function mod:ClawTarget(targetname, uId)
		if not targetname then return end
		if targetname == UnitName("player") then
			warnTheClaw:Show()
			warnTheClaw:Play("runout")
			yellTheClaw:Yell()
		else
			warnTheClaw:Show(targetname)
		end
		if self.Options.SetIconOnClaw then
			self:SetIcon(targetname, 8, 3)
		end
	end
	--]]

	function mod:OnCombatStart(delay)
		self:SetStage(1)
		--Unsure of start timers, cause i'm sure you can pull any of them first
		--If it's one of those things where timers start based on who you pull then we'd need to scan for initial attacks on every boss, entire fight  :\
		--timerFrailtyCD:Start(6.3-delay)
		--timerChargeCD:Start(14.4-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(446372) then
			warnCorruptedSlam:Show()
			warnCorruptedSlam:Play("watchstep")
		elseif args:IsSpell(438294) and args:GetSrcCreatureID() == 218868  then -- ignore the ghost
			warnThorns:Show(args.sourceName)--Paladin aura of a druid ability, nani?
			warnThornsStopDps:Show(args.sourceName)
			warnThornsStopDps:Play("stopattack")
		elseif args:IsSpell(438335) then
			warnHealingWard:Show()
		elseif args:IsSpell(446338) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnChainLightning:Show(args.sourceName)
				warnChainLightning:Play("kickcast")
			end
		elseif args:IsSpell(438341) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnRenew:Show(args.sourceName)
				warnRenew:Play("kickcast")
			end
		elseif args:IsSpell(438339) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnHealingWave:Show(args.sourceName)
				warnHealingWave:Play("kickcast")
			end
		elseif args:IsSpell(446361) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnShadowBolt:Show(args.sourceName)
				warnShadowBolt:Play("kickcast")
			end
		elseif args:IsSpell(23511) and args:IsSrcTypeHostile() then--Casts shared version of spell, so scoped for good measure
			warnDemoShout:Show()
			timerDemoShoutCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(446364) then
			warnFrailty:Show()
			--timerFrailtyCD:Start()
		elseif args:IsSpell(446369) then
			warnCharge:Show()
		elseif args:IsSpell(444962, 444963, 444964, 444747, 444960, 444961) then--Any of bosses dying and summoning their undead counterpart
			self:SetStage(0)--Auto increment stage by 1
			warnPhase:Show(DBM_CORE_L.AUTO_ANNOUNCE_TEXTS.stage:format(self.vb.phase))
			warnPhase:Play("phasechange")
			--Bosses are NOT a fixed order, so starting timers here not possible for living npcs
			--Can restart timers here for resurrected ones, but can't set initial timers for new spawning boss since group decides which one they pull, so that check needs scanning player damage events :\
			if args:IsSpell(444960) then--Laro
				--maybe stop sooner (UNIT_DIED)?
				timerDemoShoutCD:Stop()
				timerDemoShoutCD:Start(14.6)
			end
		elseif args:IsSpell(445912) then
			warnAtalaiSerpentTotem:Show()
		elseif args:IsSpell(445940) then
			warnUnstableCask:Show()
		elseif args:IsSpell(446339) then
			warnAtalaiSkeletonTotem:Show()
			warnAtalaiSkeletonTotem:Play("attacktotem")
		elseif args:IsSpell(445289) then
			warnSpinningAxes:Show()
		elseif args:IsSpell(446360) then
			warnKukkusGuardians:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		local spellId = args.spellId
		if spellId == 446354 then
			warnShieldSlam:Show(args.destName)
		elseif spellId == 445284 and args:GetDestCreatureID() == 221637 then
			local amount = args.amount or 1
			if amount % 10 == 0 then--Some kills had 80+ stacks, so trying every 10 stack for now
				warnFervor:Show(args.destName, args.amount or 1)
			end
		elseif args:IsSpell(438294) and args:GetDestCreatureID() == 218868 then
			timerThorns:Start()
			warnThornsPurge:Show(args.destName)
			warnThornsPurge:Play("dispelboss")
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_AURA_REMOVED(args)
		if args.spellId == 445284 and args:GetDestCreatureID() == 221637 and self:AntiSpam(8, 1) then--In case continously kited don't want to spam announce it faded
			warnFervorFaded:Show()
		elseif args.spellId == 438294 and args:GetDestCreatureID() == 218868 then
			timerThorns:Stop()
		end
	end

	-- Summons:
	--[[
	"<529.92 22:21:02> [CLEU] SPELL_SUMMON#Creature-0-5250-109-7069-221640-0000143F40#Zul'Lor#Creature-0-5250-109-7069-221837-00001451AE#Zul'Lor#444962#Summon Zul'Lor#nil#nil", -- [6972]
	"<579.26 22:21:52> [CLEU] SPELL_SUMMON#Creature-0-5250-109-7069-218868-0000143F41#Mijan#Creature-0-5250-109-7069-221835-00001451E0#Mijan#444963#Summon Mijan#nil#nil", -- [11470]
	"<629.82 22:22:42> [CLEU] SPELL_SUMMON#Creature-0-5250-109-7069-221639-0000143F41#Zolo#Creature-0-5250-109-7069-221836-0000145212#Zolo#444964#Summon Zolo#nil#nil", -- [16440]
	"<710.68 22:24:03> [CLEU] SPELL_SUMMON#Creature-0-5250-109-7069-221637-0000143F40#Gasher#Creature-0-5250-109-7069-221759-0000145263#Gasher#444747#Summon Gasher#nil#nil", -- [23682]
	"<797.26 22:25:30> [CLEU] SPELL_SUMMON#Creature-0-5250-109-7069-221638-0000143F40#Loro#Creature-0-5250-109-7069-221834-00001452BA#Loro#444960#Summon Loro#nil#nil", -- [31440]
	-- (one missing from my log because random order, but we know it from warcraftlogs)
	]]
	function mod:SPELL_SUMMON(args)
		if args:IsSpell(444962, 444963, 444964, 444747, 444960, 444961) then
			local iconOrder = {
				[221837] = 1,--Zul'Lor
				[221835] = 2,--Mijan
				[221836] = 3,--Zolo
				[221759] = 4,--Gasher
				[221834] = 5,--Loro
				[221833] = 6--Hukku
			}
			local cid = self:GetCIDFromGUID(args.destGUID)
			if self.Options.SetIconsOnGhosts and cid and iconOrder[cid] then
				self:ScanForMobs(args.destGUID, 2, iconOrder[cid], 1, nil, 30, "SetIconsOnGhosts", nil, nil, true)
			end
		end
	end

	--https://www.wowhead.com/classic/npc=221732/atalai-defenders-controller
	--[[
	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 222542 then--Drum

		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 411583 then--Replace Stand with Swim
			self:SendSync("PhaseChange")
		end
	end

	function mod:OnSync(msg)
		if not self:IsInCombat() then return end
		if msg == "PhaseChange" and self:AntiSpam(30, 2) then

		end
	end
	--]]
end
