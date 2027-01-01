local isClassic = DBM:IsVanilla()
local isBCC = DBM:IsTBC()
local catID
if isBCC or isClassic then
	catID = 3
else--retail or wrath classic and later
	catID = 2
end
local mod	= DBM:NewMod("AQ20Trash", "DBM-Raids-Vanilla", catID)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if not mod:IsClassic() then
	mod:SetModelID(15741)-- Qiraji Gladiator
end
mod:SetMinSyncRevision(20200710000000)--2020, 7, 10
mod:SetZone(509)
mod:RegisterZoneCombat(509)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true -- Toxic Pool also shows up during boss fights

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:RegisterEvents(
		"SPELL_AURA_APPLIED 22997 25698 26079 1215202 1215421 2855",
		"SPELL_PERIODIC_DAMAGE 1215421",
		"SPELL_CAST_SUCCESS 26586",
		"SPELL_SUMMON 17430 17431",
		"SPELL_MISSED",
		"UNIT_DIED",
		"SPELL_DAMAGE 14297 24340 8732 26546 26558 26554 25779",
		"PLAYER_TARGET_CHANGED",
		"NAME_PLATE_UNIT_ADDED"
	)

	mod:AddNamePlateOption("ThunderclapNameplate", 8732)

	-- Toxic Pool, not using the new NewGtfo() thing because it uses the new event handler type that currently only supports combat-only events
	-- This is a problem out of combat often enough
	local warnGTFO = mod:Warning({type = "gtfo", spellId = 1215421, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn1215421gtfo"})


	--local eventsRegistered = false

	--Regular Warnings
	local warnPlague                    = mod:Warning({type = "target", spellId = 22997, color = 1, legacyOption = "announce22997target"})
	local warnCauseInsanity             = mod:Warning({type = "target", spellId = 26079, color = 1, noFilter = true, legacyOption = "announce26079target"})
	local warnAdd1						= mod:Warning({type = "spell", spellId = 17430, color = 1, icon = 802, optionDefault = "Dps", legacyOption = "announce17430spell"})
	local warnAdd2						= mod:Warning({type = "spell", spellId = 17431, color = 1, icon = 802, optionDefault = "Dps", legacyOption = "announce17431spell"})

	--Special Warnings
	local warnPlagueMoveAway                = mod:Warning({type = "moveaway", spellId = 22997, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn22997moveaway"})
	local yellPlague                    = mod:NewYell(22997)
	local warnExplode               = mod:Warning({type = "run", spellId = 25698, color = 4, special = true, optionDefault = "Melee", optionVersion = 3, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn25698run3"})
	local warnShadowFrostReflect    = mod:Warning({type = "reflect", spellId = 19595, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn19595reflect"})
	local warnFireArcaneReflect     = mod:Warning({type = "reflect", spellId = 13022, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn13022reflect"})

	local timerSpecWarnExplode			= mod:NewCastTimer(6, 25698, nil, nil, nil, 2) -- Duration is 7s but it expires after 6s

	local warnExplosion, yellBurst, warnBurst, warnExplosionSpecial, timerExplosion, timerBurst
	if DBM:IsSeasonal("SeasonOfDiscovery") then
	warnExplosion				= mod:Warning({type = "text", text = "WarnExplosion", color = 2, optionDefault = false})
	yellBurst					= mod:NewIconTargetYell(1215202)
	warnBurst				= mod:Warning({type = "dodge", spellId = 1215202, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn1215202dodge"})
	warnExplosionSpecial			= mod:Warning({type = "text", text = "SpecWarnExplosion", color = 1, special = true, voiceVersion = 8})
	timerExplosion				= mod:NewTimer(30, "TimerExplosion") -- Default icon looks good cause they cast Arcane Explosion
	timerBurst					= mod:NewNextTimer(30, 1215202)
	end

	local aq40Trash = DBM:GetModByName("AQ40Trash")

	-- aura applied didn't seem to catch the reflects and other buffs
	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(22997) and not self:IsTrivial() then
			if args:IsPlayer() then
				warnPlagueMoveAway:Show()
				warnPlagueMoveAway:Play("runout")
				yellPlague:Yell()
			elseif UnitGUID("pet") and UnitGUID("pet") == args.destGUID then
				warnPlagueMoveAway:Show()
				warnPlagueMoveAway:Play("runout")
			else
				warnPlague:Show(args.destName)
			end
			aq40Trash:TrackTrashAbility(args.sourceGUID, "Plague", args.sourceRaidFlags, args.sourceName)
		elseif args:IsSpell(25698) and not self:IsTrivial() then
			warnExplode:Show()
			warnExplode:Play("justrun")
			timerSpecWarnExplode:Start(nil, args.sourceGUID)
		elseif args:IsSpell(26079) then
			warnCauseInsanity:CombinedShow(0.75, args.destName)
		elseif args:IsSpell(1215202) then
			aq40Trash:NoxiousBurst(args, warnBurst, yellBurst, timerBurst)
		elseif args:IsSpell(1215421) and args:IsPlayer() and self:AntiSpam(4, "ToxicPool") then
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		elseif args:IsSpell(2855) and not args:IsDestTypePlayer() then
			local caster = DBM:GetRaidUnitIdByGuid(args.sourceGUID)
			if caster and UnitExists(caster .. "target") then
				aq40Trash:ScheduleMethod(0.01, "ScanTrashAbilities", caster .. "target")
				-- TODO: check if the schedule/delay is necessary
			end
		end
	end

	function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 1215421 and destGUID == UnitGUID("player") and self:AntiSpam(4, "ToxicPool") then
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end

	function mod:SPELL_DAMAGE(sourceGUID, sourceName, _, sourceRaidFlags, _, _, _, _, spellId)
		if spellId == 14297 or spellId == 26546 then
			aq40Trash:TrackTrashAbility(sourceGUID, "ShadowStorm", sourceRaidFlags, sourceName)
		elseif spellId == 26558 or spellId == 24340 then
			aq40Trash:TrackTrashAbility(sourceGUID, "Meteor", sourceRaidFlags, sourceName)
		elseif spellId == 26554 or spellId == 8732 then
			aq40Trash:TrackTrashAbility(sourceGUID, "Thunderclap", sourceRaidFlags, sourceName)
			if self.Options.ThunderclapNameplate and self:AntiSpam(1, "Thunderclap", sourceGUID) then
				DBM.Nameplate:Show(true, sourceGUID, spellId, nil, 7)
			end
		elseif spellId == 25779 then
			aq40Trash:TrackTrashAbility(sourceGUID, "ManaBurn", sourceRaidFlags, sourceName)
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		-- 26586 (Birth) is used by a lot, here it indicates that Eye Tentacles (ghosts that don't look like Eye Tentacles at all) spawned that explode if they walk into you
		if args:IsSpell(26586) and (DBM:GetCIDFromGUID(args.sourceGUID) == 235668 or DBM:GetCIDFromGUID(args.sourceGUID) == 235528) then
			aq40Trash:ExplodingGhost(warnExplosion, warnExplosionSpecial, timerExplosion)
		end
	end

	local playerGUID = UnitGUID("player")
	function mod:SPELL_MISSED(sourceGUID, _, _, _, destGUID, destName, _, destRaidFlags, _, _, spellSchool, missType)
		if missType == "REFLECT" or missType == "DEFLECT" then
			if spellSchool == 32 or spellSchool == 16 then
				if sourceGUID == playerGUID and self:AntiSpam(3, 1) then
					warnShadowFrostReflect:Show(destName)
					warnShadowFrostReflect:Play("stopattack")
				end
				aq40Trash:TrackTrashAbility(destGUID, "ShadowFrostReflect", destRaidFlags, destName)
			elseif spellSchool == 4 or spellSchool == 64 then
				if sourceGUID == playerGUID and self:AntiSpam(3, 2) then
					warnFireArcaneReflect:Show(destName)
					warnFireArcaneReflect:Play("stopattack")
				end
				aq40Trash:TrackTrashAbility(destGUID, "FireArcaneReflect", destRaidFlags, destName)
			end
		end
	end

	function mod:SPELL_SUMMON(args)
		if args:IsSpell(17430) then
			warnAdd1:Show()
			aq40Trash:TrackTrashAbility(args.sourceGUID, "Summon1", args.sourceRaidFlags, args.sourceName)
		elseif args:IsSpell(17431) then
			warnAdd2:Show()
			aq40Trash:TrackTrashAbility(args.sourceGUID, "Summon2", args.sourceRaidFlags, args.sourceName)
		end
	end

	function mod:PLAYER_TARGET_CHANGED()
		aq40Trash:ScanTrashAbilities("target")
	end

	function mod:NAME_PLATE_UNIT_ADDED(uid)
		aq40Trash:ScanTrashAbilities(uid)
	end

	function mod:OnCombatStart()
		aq40Trash:NameplateScanningLoop()
	end

	function mod:OnCombatEnd()
		aq40Trash:UnscheduleMethod("NameplateScanningLoop")
	end

	function mod:UNIT_DIED(args)
		aq40Trash:RemoveTrackTrashAbilityMob(args.destGUID)
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 15355 then
			timerSpecWarnExplode:Stop(args.destGUID)
		end
	end
end
