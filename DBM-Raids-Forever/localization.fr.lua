if GetLocale() ~= "frFR" then return end
local L

-----------------------------
--  The Barrow Deeps (Forever)  --
-----------------------------
L = DBM:GetModLocalization("Chillhowl")

L:SetGeneralLocalization{
	name = "Froidhurle"
}

L:SetOptionLocalization{
	DodgeSnowballText = "Afficher un grand texte \"Esquivez la boule de neige !\" quand $spell:1302770 vous prend pour cible (pas de son : le jeu masque la cible)"
}

L:SetMiscLocalization{
	DodgeSnowball = "Esquivez la boule de neige !"
}

L = DBM:GetModLocalization("KhaliththeDreadspinner")

L:SetGeneralLocalization{
	name = "Khalith la Tisseffroi"
}

L = DBM:GetModLocalization("Amethrax")

L:SetGeneralLocalization{
	name = "Améthrax"
}

L = DBM:GetModLocalization("ElderTangleclaw")

L:SetGeneralLocalization{
	name = "Ancien Griffe-nouée"
}

L = DBM:GetModLocalization("TormentoftheSayaad")

L:SetGeneralLocalization{
	name = "Torment of the Sayaad" -- CHECK
}

L = DBM:GetModLocalization("DellynarSongwood")

L:SetGeneralLocalization{
	name = "Del’lynar Chantebois"
}

L:SetWarningLocalization{
	SpecWarnOrbGroup1 = "Orbe arcanique (%s) - Absorbez, groupe 1",--AI translated (check me)
	SpecWarnOrbGroup2 = "Orbe arcanique (%s) - Absorbez, groupe 2"--AI translated (check me)
}

L:SetOptionLocalization{
	SpecWarnOrbGroup1 = "Afficher une annonce spéciale pour absorber $spell:1295752 pour le groupe 1 (orbes impairs : 1, 3, 5, ...)",--AI translated (check me)
	SpecWarnOrbGroup2 = "Afficher une annonce spéciale pour absorber $spell:1295752 pour le groupe 2 (orbes pairs : 2, 4, 6, ...)"--AI translated (check me)
}

L = DBM:GetModLocalization("SonyaDarkhallow")

L:SetGeneralLocalization{
	name = "Sonya Sanctombre"
}

L = DBM:GetModLocalization("Umbrinoth")

L:SetGeneralLocalization{
	name = "Umbrinoth" -- CHECK
}

L = DBM:GetModLocalization("WellofSorrow")

L:SetGeneralLocalization{
	name = "Puits du chagrin"
}

L = DBM:GetModLocalization("BarrowDeepsTrash")

L:SetGeneralLocalization{
	name = "Les profondeurs des Saisons : Ennemis communs"--AI translated (check me)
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
	name = "Vieux Sombrerôdeur"
}

L = DBM:GetModLocalization("TimeLostBattalion")

L:SetGeneralLocalization{
	name = "Bataillon perdu dans le temps"
}

L = DBM:GetModLocalization("SylvestrisandStormwraith")

L:SetGeneralLocalization{
	name = "Sylvestris Chandelaube"
}

L = DBM:GetModLocalization("PriestessoftheEclipse")

L:SetGeneralLocalization{
	name = "Anara Noroît"
}

L = DBM:GetModLocalization("RestorationofAlaro")

L:SetGeneralLocalization{
	name = "Ancien Minderel"
}

L = DBM:GetModLocalization("TrackerStillwind")

L:SetGeneralLocalization{
	name = "Pisteur Mortebrise"
}

L = DBM:GetModLocalization("AncientofDecay")

L:SetGeneralLocalization{
	name = "Ancien de la putréfaction"
}

L = DBM:GetModLocalization("GharalistheAbyssal")

L:SetGeneralLocalization{
	name = "Gharalis l’Abyssal"
}

L = DBM:GetModLocalization("KathristheHaunted")

L:SetGeneralLocalization{
	name = "Kathris la Hantée"
}

L = DBM:GetModLocalization("CouncilofThorns")

L:SetGeneralLocalization{
	name = "Conseil des Épines"
}

L = DBM:GetModLocalization("NythustheDreambound")

L:SetGeneralLocalization{
	name = "Nythus le Ligerêve"
}

L = DBM:GetModLocalization("TheWildKing")

L:SetGeneralLocalization{
	name = "Le roi sauvage"
}

L = DBM:GetModLocalization("HyjalSummitTrash")

L:SetGeneralLocalization{
	name = "Sommet d’Hyjal : Ennemis communs"--AI translated (check me)
}

L:SetTimerLocalization{
	TimerFlight = "Vol"--AI translated (check me)
}

L:SetOptionLocalization{
	TimerFlight = "Afficher un chronomètre pour le vol"--AI translated (check me)
}
