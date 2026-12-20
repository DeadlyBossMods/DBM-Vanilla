local mod	= DBM:NewMod("BarrowDeepsTrash", "DBM-Raids-Forever", 1)

mod:SetRevision("@file-date-integer@")
mod:SetZone(3052)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true--Effigies cast Mark of the Raven during Sonya Darkhallow (aura sounds stay registered for the zone anyway)

--Hoarfrost Revenant (260151): Blizzard is a ground effect without a cast bar; it pulses a damage debuff on everyone in it
mod:AddAuraSoundOption(1300329, true, 1300329, 1, 2, "watchfeet", 8, 0)--Blizzard GTFO
--Guardian Effigy (271484; 272552 and 272553 during Sonya Darkhallow): Mark of the Raven, a 3.0 s cast 14.6-15.1 apart per Effigy; with its start an unnamed helper (271664) fixates a player for about 12 s
--("The Guardian Effigy is fixating its gaze on you!", not in the combat log), and the Effigy tracks line of sight. Players hit get a short
--Arcane DoT (1310753)
mod:AddAuraSoundOption(1308908, true, 1308908, 1, 1, "fixateyou", 19, 0)--Mark of the Raven fixate on you
mod:AddAuraSoundOption(1310753, true, 1308908, 1, 2, "watchfeet", 8, 0)--Mark of the Raven DoT GTFO
--Oghma (277691): Hurricane (cast 1289129) leaves a ground effect that pulses a damage debuff on everyone in it (same debuff as Council of Thorns')
mod:AddAuraSoundOption(1289130, true, 1289130, 1, 2, "watchfeet", 8, 0)--Hurricane GTFO
