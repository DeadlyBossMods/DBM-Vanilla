if GetLocale() ~= "zhTW" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "寒嘯"
}

L:SetOptionLocalization{
	DodgeSnowballText = "當 $spell:1302770 以你為目標時顯示大型\"躲開雪球！\"文字（無聲音：遊戲會隱藏目標是誰）"
}

L:SetMiscLocalization{
	DodgeSnowball = "躲開雪球！"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "『驚懼紡織者』卡利斯"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "紫晶雷克斯"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "纏爪長者"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "Torment of the Sayaad" -- CHECK
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "德萊納‧歌木"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "秘法光球 (%s) - 踩圈分擔，第1組",--AI translated (check me)
	SpecWarnOrbGroup2 = "秘法光球 (%s) - 踩圈分擔，第2組"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "特別提示：第1組需要去踩圈分擔$spell:1295752時（單數光球：1、3、5……）",--AI translated (check me)
	SpecWarnOrbGroup2 = "特別提示：第2組需要去踩圈分擔$spell:1295752時（雙數光球：2、4、6……）"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "宋雅‧暗聖"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "Umbrinoth" -- CHECK
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "悲傷之井"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "地深獸穴小怪"--AI translated (check me)
}

-----------------------------
--  Hyjal Summit (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Bandalar")

L:SetGeneralLocalization{
	name = "邦達拉爾"
}

L = DBM:GetModLocalization("OldGloomlurker")

L:SetGeneralLocalization{
	name = "老幽潛者"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "時光流逝軍團"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "席兒維絲翠‧暮歌"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "安娜拉‧冰風"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "明德瑞"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "追蹤者靜風"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "腐朽古樹"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "『深淵』嘉拉利斯"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "陰森的卡思莉絲"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "荊棘議會"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "『夢縛者』奈瑟斯"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "荒野之王"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "海加爾山之巔小怪"--AI translated (check me)
}

L:SetTimerLocalization{
	TimerFlight = "飛行"--AI translated (check me)
}

L:SetOptionLocalization{
	TimerFlight = "計時條：飛行"--AI translated (check me)
}
