if GetLocale() ~= "ptBR" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "Bradofrio"
}

L:SetOptionLocalization{
	DodgeSnowballText = "Exibir um texto grande de \"Desvie da bola de neve!\" quando $spell:1302770 tiver você como alvo (sem som: o jogo oculta quem é o alvo)"
}

L:SetMiscLocalization{
	DodgeSnowball = "Desvie da bola de neve!"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "Khalitha, a Girateia"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "Amethrax"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "Ancião Garrosca"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "Torment of the Sayaad" -- CHECK
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "Del'lynar Cantadeira"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "Orbe Arcano (%s) - Absorva, grupo 1",--AI translated (check me)
	SpecWarnOrbGroup2 = "Orbe Arcano (%s) - Absorva, grupo 2"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "Exibir anúncio especial para absorver $spell:1295752 para o grupo 1 (orbes ímpares: 1, 3, 5, ...)",--AI translated (check me)
	SpecWarnOrbGroup2 = "Exibir anúncio especial para absorver $spell:1295752 para o grupo 2 (orbes pares: 2, 4, 6, ...)"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "Sonya Santumbra"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "Umbrinoth" -- CHECK
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "Poço dos Lamentos"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "Profundezas Tumulares: Lixo"--AI translated (check me)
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
	name = "Velho Espreitreva"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "Batalhão Perdido no Tempo"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "Sylvestris Melipoente"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "Anara Ventogelante"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "Minderel Ancião"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "Rastreador Brisacalma"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "Anciente da Decomposição"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "Gharalis, o Abissal"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "Kathris, a Assombrada"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "Concílio dos Espinhos"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "Nythus, o Atado aos Sonhos"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "O Rei Selvagem"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "Pico Hyjal: Lixo"--AI translated (check me)
}

L:SetTimerLocalization{
	TimerFlight = "Voo"--AI translated (check me)
}

L:SetOptionLocalization{
	TimerFlight = "Exibir cronômetro para o voo"--AI translated (check me)
}
