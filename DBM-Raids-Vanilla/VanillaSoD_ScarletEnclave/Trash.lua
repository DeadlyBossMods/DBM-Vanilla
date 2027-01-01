if not DBM:IsSeasonal("SeasonOfDiscovery") then return end

local mod	= DBM:NewMod("SE_Trash", "DBM-Raids-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")
mod:SetZone(2856)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true -- ENCOUNTER_END is somewhat unreliable in this raud, see all the terrible 10min+ logs for random fights on WCL that are just trash

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:RegisterEvents(
		"SPELL_AURA_APPLIED 1232703 28547 1233069",
		"SPELL_AURA_REMOVED 1232703",
		"SPELL_CAST_SUCCESS 1227435",
		"SPELL_DAMAGE 1232703",
		"SPELL_MISSED 1232703",
		"DAMAGE_SHIELD 1232703",
		"DAMAGE_SHIELD_MISSED 1232703",
		"GOSSIP_SHOW",
		"UNIT_ENTERING_VEHICLE player",
		"UNIT_SPELLCAST_START_UNFILTERED",
		"SPELL_PERIODIC_DAMAGE 28547 1233069"
	)


	local flightTimer = mod:NewIntermissionTimer(0, nil, "%s", true, "FlightTimer", nil, "136106")
	flightTimer.startLarge = true

	-- Damage reflect
	local warnShield				= mod:Warning({type = "reflect", spellId = 1232703, color = 1, special = true, voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn1232703reflect"})

	-- Whirlwind, important for melees
	local warnWhirlwind				= mod:Warning({type = "dodge", spellId = 1232678, color = 1, special = true, optionVersion = 2, voiceVersion = 8, voice = "whirlwind", legacyOption = "SpecWarn1232678dodge2"})
	local timerWhirlwindCast		= mod:NewCastNPTimer(6, 1232678) -- 2 sec cast, 4 sec active, just stay away the whole time

	-- Balnazzar kill RP, this starts a ~2.5 seconds after ENCOUNTER_END fires so don't move this to the Balnazzar mod, otherwise it gets caught by delayed stop
	local timerBalnazzarRP = mod:NewIntermissionTimer(48.2, 1227435)

	-- NewGTFO() somehow doesn't work, use old way until i figure out what's wrong here
	-- Consecration
	--mod:NewGtfo{antiSpam = 5, spell = 1233069}
	-- Blizzard, uses old spell ID from Sapphiron
	--mod:NewGtfo{antiSpam = 5, spell = 28547}
	local warnGTFO	= mod:Warning({type = "gtfo", spellId = 28547, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn28547gtfo"})

	function mod:ShowGtfo(spellName)
		if self:AntiSpam(3, "GTFO", spellName) then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(1227435) then
			timerBalnazzarRP:Start()
		end
	end


	function mod:WarnReflect(name)
		if self:AntiSpam(10, "Shield") then
			warnShield:Show(name)
			warnShield:Play("stopattack")
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(1232703) then
			if args.destGUID == UnitGUID("target") and DBM:IsMelee("player") then
				self:WarnReflect(args.destName)
			end
			DBM.Nameplate:Show(true, args.destGUID, nil, 136104, nil, DBM:IsMelee("player"))
		elseif args:IsSpell(28547, 1233069) and args:IsPlayer() then
			self:ShowGtfo(args.spellName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if args:IsSpell(1232703) then
			DBM.Nameplate:Hide(true, args.destGUID, nil, 136104)
		end
	end

	-- Using UNIT_ events to filter this on nameplate range (which is just 20 yard)
	function mod:UNIT_SPELLCAST_START_UNFILTERED(uId, _, spellId)
		if spellId == 1232678 and uId:match("^nameplate") then
			if self:AntiSpam(3, "Whirlwind") then
				warnWhirlwind:Show()
				warnWhirlwind:Play("whirlwind")
			end
			timerWhirlwindCast:Start(nil, UnitGUID(uId))
		end
	end

	local playerGuid = UnitGUID("player")
	function mod:SPELL_DAMAGE(_, sourceName, _, _, destGUID, _, _, _, spellId)
		if spellId == 1232703 and destGUID == playerGuid then
			self:WarnReflect(sourceName)
		end
	end
	mod.SPELL_MISSED = mod.SPELL_DAMAGE
	mod.DAMAGE_SHIELD = mod.SPELL_DAMAGE
	mod.DAMAGE_SHIELD_MISSED = mod.SPELL_DAMAGE

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if (spellId == 28547 or spellId == 1233069) and destGUID == playerGuid then
			self:ShowGtfo(spellName)
		end
	end

	local lastGossipOptions, lastGossipSelected
	function mod:GOSSIP_SHOW(...)
		lastGossipOptions = C_GossipInfo.GetOptions()
	end

	function mod:UNIT_ENTERING_VEHICLE(uId)
		if UnitIsUnit(uId, "player") then
			if lastGossipSelected then
				-- flight times are until you hit the ground
				if lastGossipSelected == 133549 then
					flightTimer:Start(19.2, L.CentralTower)
				elseif lastGossipSelected == 133775 then
					flightTimer:Start(12.8, L.Prison) -- 11.17 flight time, but you drop from somewhat high in the air
				elseif lastGossipSelected == 133547 then
					flightTimer:Start(26.7, L.Cathedral)
				end
			end
			lastGossipSelected = nil
		end
	end

	local function gossipHookByIndex(index)
		if lastGossipOptions and lastGossipOptions[index] and lastGossipOptions[index] then
			lastGossipSelected = lastGossipOptions[index].gossipOptionID
		end
	end

	local function gossipHookByOptionId(optionId)
		lastGossipSelected = optionId
	end

	local function gossipHookByOrderIndex(orderIndex)
		if lastGossipOptions then
			for _, v in ipairs(lastGossipOptions) do
				if v.orderIndex == orderIndex then
					lastGossipSelected = v.gossipOptionID
					return
				end
			end
		end
	end

	hooksecurefunc("SelectGossipOption", gossipHookByIndex)
	hooksecurefunc(C_GossipInfo, "SelectOption", gossipHookByOptionId)
	hooksecurefunc(C_GossipInfo, "SelectOptionByIndex", gossipHookByOrderIndex)
end
