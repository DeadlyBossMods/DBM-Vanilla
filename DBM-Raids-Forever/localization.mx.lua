if GetLocale() ~= "esMX" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "Aullahelada"
}

L:SetOptionLocalization{
	DodgeSnowballText = "Mostrar un texto grande de \"¡Esquiva la bola de nieve!\" cuando $spell:1302770 te elija como objetivo (sin sonido: el juego oculta quién es el objetivo)"
}

L:SetMiscLocalization{
	DodgeSnowball = "¡Esquiva la bola de nieve!"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "Khalith, la Hiladora de pavor"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "Amethrax"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "Anciano Zarpanudo"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "Torment of the Sayaad" -- CHECK
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "Del'lynar Xilocanto"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "Orbe arcano (%s) - ¡Absorbe! Grupo 1",--AI translated (check me)
	SpecWarnOrbGroup2 = "Orbe arcano (%s) - ¡Absorbe! Grupo 2"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "Mostrar anuncio especial para absorber $spell:1295752 para el grupo 1 (orbes impares: 1, 3, 5, ...)",--AI translated (check me)
	SpecWarnOrbGroup2 = "Mostrar anuncio especial para absorber $spell:1295752 para el grupo 2 (orbes pares: 2, 4, 6, ...)"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "Sonya Santoscuro"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "Umbrinoth" -- CHECK
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "Pozo de lamento"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "Las Cavernas del Túmulo: Bichos"--AI translated (check me)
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
	name = "Antiguo acechador penumbroso"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "Batallón Perdido en el Tiempo"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "Sylvestris Cantocaso"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "Anara Viento Gélido"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "Ancestro Minderel"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "Rastreador Ventoleve"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "Anciano de la descomposición"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "Gharalis, el Abisal"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "Kathris, la Atormentada"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "Consejo de Espinas"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "Nythus, el Atasueños"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "El Rey Salvaje"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "La Cima Hyjal: Bichos"--AI translated (check me)
}

L:SetTimerLocalization{
	TimerFlight = "Vuelo"--AI translated (check me)
}

L:SetOptionLocalization{
	TimerFlight = "Mostrar temporizador para el vuelo"--AI translated (check me)
}
