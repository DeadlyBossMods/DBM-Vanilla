local mod	= DBM:NewMod("HyjalSummitTrash", "DBM-Raids-Forever", 2)

mod:SetRevision("@file-date-integer@")
mod:SetZone(2981)

mod.isTrashMod = true

mod:RegisterSafeEvents(
	"UNIT_ENTERED_VEHICLE player",
	"UNIT_EXITED_VEHICLE player"
)

--Gossip options put you on flying vehicles: they're not taxis, so DBM-FlightTimers doesn't time them. Times are from entering to
--leaving the vehicle; vehicle GUIDs aren't secret. A ride can send a second UNIT_ENTERED_VEHICLE for the same vehicle midway.
local flights = {
	[260756] = "v40.1-41.7",--gossip 138832 (6 rides)
	[260729] = "v60.7-61.2",--gossip 138822, hippogryph "Please return me to the surface." (5 rides)
	[260757] = "v30.7-30.8",--gossip 138833 (1 ride, 30.75 s)
}
local timerFlight		= mod:NewTimer("v40.1-41.7", "TimerFlight", "136106", nil, nil, 6)
timerFlight.startLarge = true
local currentVehicle

--Blackthorne Ranger (265272): Rain of Arrows is a ground effect without a cast bar; it pulses a short damage debuff on everyone in it
mod:AddAuraSoundOption(1323243, true, 1323243, 1, 2, "watchfeet", 8, 0)--Rain of Arrows GTFO

function mod:UNIT_ENTERED_VEHICLE(_, _, _, _, vehicleGUID)
	local duration = flights[self:GetCIDFromGUID(vehicleGUID)]
	if duration and vehicleGUID ~= currentVehicle then
		currentVehicle = vehicleGUID
		timerFlight:Start(duration)
	end
end

function mod:UNIT_EXITED_VEHICLE()
	currentVehicle = nil
	timerFlight:Stop()
end
