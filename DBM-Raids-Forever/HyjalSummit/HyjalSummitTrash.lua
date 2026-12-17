local mod	= DBM:NewMod("HyjalSummitTrash", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod:SetZone(2981)

mod.isTrashMod = true

mod:RegisterEvents(
	"UNIT_ENTERED_VEHICLE player",
	"UNIT_EXITED_VEHICLE player"
)

--A gossip option (138832) puts you on a flying vehicle (260756): it's not a taxi, so DBM-FlightTimers doesn't time it.
--6 rides took 40.1-41.7 s from entering to leaving the vehicle; its GUID isn't secret.
local timerFlight		= mod:NewTimer("v40.1-41.7", "TimerFlight", "136106", nil, nil, 6)

--Blackthorne Ranger (265272): Rain of Arrows is a ground effect without a cast bar; it pulses a short damage debuff on everyone in it
mod:AddAuraSoundOption(1323243, true, 1323243, 1, 2, "watchfeet", 8, 0)--Rain of Arrows GTFO

function mod:UNIT_ENTERED_VEHICLE(_, _, _, _, vehicleGUID)
	if self:GetCIDFromGUID(vehicleGUID) == 260756 then
		timerFlight:Start()
	end
end

function mod:UNIT_EXITED_VEHICLE()
	timerFlight:Stop()
end
