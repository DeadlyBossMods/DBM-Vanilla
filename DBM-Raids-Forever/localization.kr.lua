if GetLocale() ~= "koKR" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "한기포효"
}

L:SetOptionLocalization{
	DodgeSnowballText = "$spell:1302770 대상이 내가 되면 \"눈바위 피하세요!\" 텍스트를 크게 표시 (소리 없음: 게임에서 대상자를 숨김)"
}

L:SetMiscLocalization{
	DodgeSnowball = "눈바위 피하세요!"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "공포직공 칼리스"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "아메스랙스"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "장로 얽힌발톱"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "라부스와 달리사"
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "델리나르 송우드"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "신비의 보주 (%s) - 맞으세요, 1그룹",--AI translated (check me)
	SpecWarnOrbGroup2 = "신비의 보주 (%s) - 맞으세요, 2그룹"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "1그룹용 $spell:1295752 맞기 특수 알림 보기 (홀수 보주: 1, 3, 5, ...)",--AI translated (check me)
	SpecWarnOrbGroup2 = "2그룹용 $spell:1295752 맞기 특수 알림 보기 (짝수 보주: 2, 4, 6, ...)"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "소냐 다크할로우"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "움브리노스"
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "슬픔의 샘"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "지하굴 일반몹"--AI translated (check me)
}

-----------------------------
--  Hyjal Summit (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Bandalar")

L:SetGeneralLocalization{
	name = "정상의 수호자 반달라"
}

L = DBM:GetModLocalization("OldGloomlurker")

L:SetGeneralLocalization{
	name = "늙은 암울잠복자"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "잃어버린 시간의 대대"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "실베스트리스와 폭풍망령"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "월식의 여사제"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "알라로의 회복"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "추적자 스틸윈드"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "부패의 고대정령"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "심연의 가랄리스"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "귀신 들린 카스리스"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "가시 의회"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "꿈결속자 니투스"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "야생왕"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "하이잘 정상 일반몹"
}

L:SetTimerLocalization{
	TimerFlight = "비행"
}

L:SetOptionLocalization{
	TimerFlight = "비행 타이머 표시"
}
