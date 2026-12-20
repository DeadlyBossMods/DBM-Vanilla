if GetLocale() ~= "zhCN" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "寒嚎"
}

L:SetOptionLocalization{
	DodgeSnowballText = "当 $spell:1302770 以你为目标时显示大型\"躲开雪球！\"文字（无声音：游戏会隐藏目标是谁）"
}

L:SetMiscLocalization{
	DodgeSnowball = "躲开雪球！"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "恐网者卡利斯"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "阿梅斯拉克斯"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "长者纠爪"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "Torment of the Sayaad" -- CHECK
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "德利纳尔·歌木"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "奥术宝珠 (%s) - 快分担伤害，第1组",--AI translated (check me)
	SpecWarnOrbGroup2 = "奥术宝珠 (%s) - 快分担伤害，第2组"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "特殊警告：第1组需要分担$spell:1295752伤害时（单数宝珠：1、3、5……）",--AI translated (check me)
	SpecWarnOrbGroup2 = "特殊警告：第2组需要分担$spell:1295752伤害时（双数宝珠：2、4、6……）"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "索尼娅·暗影之谷"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "Umbrinoth" -- CHECK
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "悲伤之井"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "深穴小怪"--AI translated (check me)
}

-----------------------------
--  Hyjal Summit (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Bandalar")

L:SetGeneralLocalization{
	name = "班达拉尔"
}

L = DBM:GetModLocalization("OldGloomlurker")

L:SetGeneralLocalization{
	name = "老暮暗潜伏者"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "迷时军团"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "希尔维斯翠丝·暮歌"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "阿娜拉·寒风"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "长者敏德雷尔"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "追踪者静风"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "腐朽古树"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "深渊者加拉里斯"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "鬼影缠身的卡斯里斯"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "荆棘议会"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "缚梦者尼苏斯"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "荒野之王"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "海加尔峰小怪"--AI translated (check me)
}

L:SetTimerLocalization{
	TimerFlight = "飞行"--AI translated (check me)
}

L:SetOptionLocalization{
	TimerFlight = "计时条：飞行"--AI translated (check me)
}
