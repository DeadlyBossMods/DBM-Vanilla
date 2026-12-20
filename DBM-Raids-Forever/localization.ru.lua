if GetLocale() ~= "ruRU" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "Хладовой"
}

L:SetOptionLocalization{
	DodgeSnowballText = "Показывать крупный текст \"Уклоняйтесь от снежка!\", когда $spell:1302770 выбирает вас целью (без звука: игра скрывает имя цели)"
}

L:SetMiscLocalization{
	DodgeSnowball = "Уклоняйтесь от снежка!"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "Кхалит Ткачиха Ужаса"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "Аметракс"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "Старейшина Чащекоготь"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "Torment of the Sayaad" -- CHECK
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "Дел'линар Лесная Песнь"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "Чародейская сфера (%s) - перекройте, группа 1",--AI translated (check me)
	SpecWarnOrbGroup2 = "Чародейская сфера (%s) - перекройте, группа 2"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "Спецпредупреждение \"перекройте\" для $spell:1295752 для группы 1 (нечётные сферы: 1, 3, 5, ...)",--AI translated (check me)
	SpecWarnOrbGroup2 = "Спецпредупреждение \"перекройте\" для $spell:1295752 для группы 2 (чётные сферы: 2, 4, 6, ...)"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "Соня Священная Тьма"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "Umbrinoth" -- CHECK
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "Купель скорби"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "Трэш: Обитель"--AI translated (check me)
}

-----------------------------
--  Hyjal Summit (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Bandalar")

L:SetGeneralLocalization{
	name = "Бандалар"
}

L = DBM:GetModLocalization("OldGloomlurker")

L:SetGeneralLocalization{
	name = "Старый мглистый скрытень"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "Затерянный во времени батальон"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "Сильвестра Сумрачная Песня"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "Анара Холодный Ветер"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "Старейшина Миндерел"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "Следопыт Штиль"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "Древо Гниения"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "Гаралис Пучинный"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "Катрис Одержимая"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "Совет Шипов"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "Нифий Грань Сна"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "Дикий Король"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "Трэш: Вершина Хиджала"--AI translated (check me)
}

L:SetTimerLocalization{
	TimerFlight = "Полёт"--AI translated (check me)
}

L:SetOptionLocalization{
	TimerFlight = "Отсчёт времени полёта"--AI translated (check me)
}
