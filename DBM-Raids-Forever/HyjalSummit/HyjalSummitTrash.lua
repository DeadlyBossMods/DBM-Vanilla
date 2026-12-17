local mod	= DBM:NewMod("HyjalSummitTrash", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod:SetZone(2981)

mod.isTrashMod = true

--Blackthorne Ranger (265272): Rain of Arrows is a ground effect without a cast bar; it pulses a short damage debuff on everyone in it
mod:AddAuraSoundOption(1323243, true, 1323243, 1, 2, "watchfeet", 8, 0)--Rain of Arrows GTFO
