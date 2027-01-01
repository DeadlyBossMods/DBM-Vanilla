local mod	= DBM:NewMod("Chillhowl", "DBM-Raids-Forever", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod.logsNeeded = true
mod:SetCreatureID(259867)
mod:SetEncounterID(3491)
mod:SetZone(3052)

mod:RegisterCombat("combat")

--Frigid Squall (10s channel, pulls players over the ice): first at 32.9-43.9 (after the opening rotation, spell queue delays it), then every 50.5-51.1 (7 pulls).
--It's the boss's only channel, so it's detected as a channel start on a hostile skull-level unit (nameplate, target, focus...) to resync.
--Furious Smash cast starts at the end of the channel and hits 11.0 after Squall starts; Snowlder Toss starts 18.1-21.3 after Squall
local warnSnowlderToss			= mod:Warning({type = "target", spellId = 1302770, color = 2, noFilter = true, legacyOption = "announce1302770target"})

mod:AddBoolOption("DodgeSnowballText", true)

local warnFrigidSquall		= mod:Warning({type = "runcount", spellId = 1302882, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn1302882runcount"})
local timerFrigidSquallCD		= mod:NewVarCountTimer("v50.5-51.1", 1302882, nil, nil, nil, 2)
local timerFuriousSmash			= mod:NewCastTimer(11, 1304936, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON, nil, 1, 5)
local timerSnowlderTossCD		= mod:NewCDTimer(18.1, 1302770, nil, nil, nil, 3)

mod:AddAuraSoundOption(1311628, nil, 1311628, 1, 2, "watchfeet", 8, 0)--Blizzard GTFO
--Tank debuff note. https://www.wowhead.com/forever/spell=1302609/bitter-cold is stacking debuff and aura api doesn't let you specify stack amount. it would alert on ALL stacks (super spammy)

mod.vb.squallCount = 0

--Snowlder Toss: the boss turns to the victim 0.18-0.42 after the cast start, while still casting, and stays on them
--until the cast ends 1.5 after the start (Rime Slam and Furious Smash end after 1.0). The cast's spell ID and the victim's
--name are secret, so the toss is recognized by its length and the victim is the target captured during the cast,
--which is only displayed, never compared.
local castStart, tossTargetName, tossTargetClass, tossTargetIsMe

-- "Dodge Snowball!": always shown on a toss, but only visible when the (secret) target is the player.
-- The game decides through SetAlphaFromBoolean; the mod never learns who was targeted. Silent, since sound can't depend on a secret.
local dodgeFrame
local function showDodgeText(isMe)
	--Future proof code against expected changes in 1.60.2
	if hasallsecretcaps and DBM:issecretvalue(isMe) and not hasallsecretcaps(isMe, Enum.SecretCapability.Toggle) then
	    if dodgeFrame then
	        dodgeFrame:Hide()
	        mod:Unschedule(dodgeFrame.Hide)
	    end
	    DBM:Debug("Chillhowl: Dodge Snowball text unavailable; target lacks Toggle", 2)
	    return
	end
	if not dodgeFrame then
		dodgeFrame = CreateFrame("Frame", nil, UIParent)
		dodgeFrame:SetSize(600, 80)
		dodgeFrame:SetPoint("CENTER", 0, 220)
		dodgeFrame:SetFrameStrata("HIGH")
		local text = dodgeFrame:CreateFontString(nil, "OVERLAY")
		text:SetFont(STANDARD_TEXT_FONT, 48, "THICKOUTLINE")
		text:SetTextColor(1, 0.2, 0.2)
		text:SetAllPoints()
		text:SetText(L.DodgeSnowball)
	end
	dodgeFrame:SetAlphaFromBoolean(isMe) -- documented defaults: fully visible if true, hidden if false
	dodgeFrame:Show()
	mod:Unschedule(dodgeFrame.Hide)
	mod:Schedule(2.5, dodgeFrame.Hide, dodgeFrame)
end

-- UnitIsUnit fails outright for unit pairs that may not be compared; nil then
local function isPlayer(unit)
	local ok, result = pcall(UnitIsUnit, unit, "player")
	if ok then return result end
end

local function isBoss(uId)
	return UnitLevel(uId) == -1 and UnitCanAttack("player", uId)
end

function mod:OnLimitedCombatStart(delay)
	self.vb.squallCount = 0
	timerFrigidSquallCD:Start("v32.9-43.9", 1)
	timerSnowlderTossCD:Start(15.4 - delay)
	castStart, tossTargetName, tossTargetClass, tossTargetIsMe = nil, nil, nil, nil
	self:RegisterShortTermEvents(true, "UNIT_SPELLCAST_CHANNEL_START_UNFILTERED", "UNIT_SPELLCAST_START_UNFILTERED",
		"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED", "UNIT_TARGET_UNFILTERED")
end

function mod:UNIT_SPELLCAST_START_UNFILTERED(uId)
	if not isBoss(uId) then return end
	-- The same cast arrives on several tokens (nameplate, target, targettarget) and sometimes restarts once
	if not castStart or GetTime() - castStart > 1.2 then
		castStart, tossTargetName, tossTargetClass, tossTargetIsMe = GetTime(), nil, nil, nil
	end
end

function mod:UNIT_TARGET_UNFILTERED(uId)
	if not isBoss(uId) then return end
	if castStart and GetTime() - castStart < 1.4 and UnitExists(uId .. "target") then
		tossTargetName, tossTargetClass = UnitName(uId .. "target"), select(2, UnitClass(uId .. "target"))
		tossTargetIsMe = isPlayer(uId .. "target")
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId)
	if not isBoss(uId) or not castStart then return end
	local castTime = GetTime() - castStart
	castStart = nil
	if castTime < 1.3 or castTime > 2 or not self:AntiSpam(3, 2) then return end
	local name, className, isMe = tossTargetName, tossTargetClass, tossTargetIsMe
	if name == nil then
		name, className, isMe = UnitName(uId .. "target"), select(2, UnitClass(uId .. "target")), isPlayer(uId .. "target")
	end
	if isMe ~= nil and self.Options.DodgeSnowballText then
		showDodgeText(isMe)
	end
	if name == nil then return end
	if className ~= nil then
		local classColor = C_ClassColor.GetClassColor(className)
		if classColor then
			name = classColor:WrapTextInColorCode(name)
		end
	end
	warnSnowlderToss:Show(name)
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

--Spell ID is secret; the unit token, level and hostility aren't. The same channel also fires for nameplate and targettarget, and restarts once mid-channel
function mod:UNIT_SPELLCAST_CHANNEL_START_UNFILTERED(uId)
	if not isBoss(uId) or not self:AntiSpam(20, 1) then return end
	self.vb.squallCount = self.vb.squallCount + 1
	warnFrigidSquall:Show(self.vb.squallCount)
	warnFrigidSquall:Play("justrun")
	timerFrigidSquallCD:Stop()
	timerFrigidSquallCD:Start(nil, self.vb.squallCount + 1)
	timerFuriousSmash:Start()
	timerSnowlderTossCD:Start()
end
