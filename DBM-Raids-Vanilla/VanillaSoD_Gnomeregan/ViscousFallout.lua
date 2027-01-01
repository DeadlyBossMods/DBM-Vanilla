if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("ViscousFalloutSoD", "DBM-Raids-Vanilla", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(220007)--217308 Irradiated Goo adds
mod:SetEncounterID(2928)
mod:SetUsedIcons(8, 7, 6)
mod:SetHotfixNoticeRev(20240305000000)
--mod:SetMinSyncRevision(20231115000000)
mod:SetZone(90)

mod:RegisterCombat("combat")
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 434358 433546",
		"SPELL_CAST_SUCCESS 433546 434434",
		"SPELL_AURA_APPLIED 434399",
		"SPELL_PERIODIC_DAMAGE 434433",
		"SPELL_PERIODIC_MISSED 434433",
		"UNIT_DIED"
	)

	--[[
	 (ability.id = 434358 or ability.id = 433546) and type = "begincast"
	 or (ability.id = 434434) and type = "cast"
	 or (source.type = "NPC" and source.firstSeen = timestamp) or (target.type = "NPC" and target.firstSeen = timestamp)
	--]]
	--Regular Warnings
	local warnSummonIrradiatedGoo		= mod:Warning({type = "spell", spellId = 434358, color = 2, legacyOption = "announce434358spell"})
	local warnSludge					= mod:Warning({type = "spell", spellId = 434434, color = 1, legacyOption = "announce434434spell"})
	local warnRadiationBurn				= mod:Warning({type = "spell", spellId = 433546, color = 3, legacyOption = "announce433546spell"})--Cast got off

	--Special Warnings
	local warnRadiationBurnInterruptCount			= mod:Warning({type = "interruptcount", spellId = 433546, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn433546interruptcount"})
	local warnGTFO					= mod:Warning({type = "gtfo", spellId = 434433, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn434433gtfo"})

	local timerSummonIrradiatedGooCD	= mod:NewCDTimer(63, 434358, nil, nil, nil, 1)
	local timerSludgeCD					= mod:NewCDTimer(16, 434434, nil, nil, nil, 3)

	mod:AddSetIconOption("SetIconOnGoo", 434358, true, 5, {8, 7, 6})

	mod.vb.gooIcon = 8
	local castsPerGUID = {}

	function mod:OnCombatStart(delay)
		table.wipe(castsPerGUID)
		timerSummonIrradiatedGooCD:Start(11.1)
		timerSludgeCD:Start(16)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(434358) then
			self.vb.gooIcon = 8
			warnSummonIrradiatedGoo:Show()
			timerSummonIrradiatedGooCD:Start()
		elseif args:IsSpell(433546) then
			if not castsPerGUID[args.sourceGUID] then
				castsPerGUID[args.sourceGUID] = 0
			end
			castsPerGUID[args.sourceGUID] = castsPerGUID[args.sourceGUID] + 1
			local count = castsPerGUID[args.sourceGUID]
			if self:CheckInterruptFilter(args.sourceGUID, false, false) then
				warnRadiationBurnInterruptCount:Show(args.sourceName, count)
				if count < 6 then
					warnRadiationBurnInterruptCount:Play("kick"..count.."r")
				else
					warnRadiationBurnInterruptCount:Play("kickcast")
				end
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(433546) and self:AntiSpam(3, 1) then
			warnRadiationBurn:Show()
		elseif args:IsSpell(434434) then
			warnSludge:Show()
			timerSludgeCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(434399) then--Toxic Emission (gained on spawn)
			if self.Options.SetIconOnGoo then
				self:ScanForMobs(args.destGUID, 2, self.vb.gooIcon, 1, nil, 12, "SetIconOnGoo", nil, nil, true)
			end
			self.vb.gooIcon = self.vb.gooIcon - 1
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 434433 and destGUID == UnitGUID("player") and self:AntiSpam(3, 1) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

	function mod:UNIT_DIED(args)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 217308 then--Irradiated Goo
			castsPerGUID[args.destGUID] = nil
		end
	end
end
