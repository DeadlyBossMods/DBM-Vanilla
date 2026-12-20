if GetLocale() ~= "deDE" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "Frostheuler"
}

L:SetOptionLocalization{
	DodgeSnowballText = "Großen Text \"Schneeball ausweichen!\" anzeigen, wenn $spell:1302770 Dich als Ziel auswählt (kein Ton: Das Spiel verbirgt, wer das Ziel ist)"
}

L:SetMiscLocalization{
	DodgeSnowball = "Schneeball ausweichen!"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "Khalith die Schreckensspinnerin"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "Amethrax"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "Ältester Tangleclaw"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "Torment of the Sayaad" -- CHECK
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "Del'lynar Sangholz"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "Arkane Kugel (%s) - soaken, Gruppe 1",--AI translated (check me)
	SpecWarnOrbGroup2 = "Arkane Kugel (%s) - soaken, Gruppe 2"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "Spezialwarnung zum Soaken von $spell:1295752 für Gruppe 1 (ungerade Kugeln: 1, 3, 5, ...)",--AI translated (check me)
	SpecWarnOrbGroup2 = "Spezialwarnung zum Soaken von $spell:1295752 für Gruppe 2 (gerade Kugeln: 2, 4, 6, ...)"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "Sonya Darkhallow"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "Umbrinoth" -- CHECK
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "Brunnen des Kummers"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "Tiefengrabhügel Trash"--AI translated (check me)
}

-----------------------------
--  Hyjal Summit (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Bandalar")

L:SetGeneralLocalization{
	name = "Bandalar"
}

L = DBM:GetModLocalization("OldGloomlurker")

L:SetGeneralLocalization{
	name = "Alter Finsterlauerer"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "Zeitverlorenes Bataillon"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "Sylvestris Dusksong"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "Anara Chillwind"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "Ältester Minderel"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "Fährtenleser Stillwind"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "Urtum des Verfalls"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "Gharalis der Abgründige"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "Kathris die Verwunschene"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "Rat der Dornen"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "Nythus der Traumgebundene"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "Der Wildniskönig"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "Hyjalgipfel Trash"--AI translated (check me)
}

L:SetTimerLocalization{
	TimerFlight = "Flug"--AI translated (check me)
}

L:SetOptionLocalization{
	TimerFlight = "Timer für den Flug anzeigen"--AI translated (check me)
}
