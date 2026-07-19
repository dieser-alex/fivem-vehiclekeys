local vehicles = {}

local function getIdentifier(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:find('license:') then return id end
    end
end

local function isDriver(src, netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    return DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == GetPlayerPed(src)
end

RegisterNetEvent('fivem-vehiclekeys:server:claimVehicleKeys', function(netId)
    netId = tonumber(netId)
    local src = source
    local identifier = getIdentifier(src)
    if not netId or not identifier or not isDriver(src, netId) then return end

    local vehicle = vehicles[netId]
    local isOwner

    if not vehicle then
        vehicle = { owner = identifier, locked = false }
        vehicles[netId] = vehicle
        isOwner = true
        TriggerClientEvent('fivem-vehiclekeys:client:showNotification', src, 'keysReceived')
    else
        isOwner = vehicle.owner == identifier
        if not isOwner then
            TriggerClientEvent('fivem-vehiclekeys:client:showNotification', src, 'notYourKeys')
        end
    end

    TriggerClientEvent('fivem-vehiclekeys:client:setVehicleOwner', src, netId, isOwner)
    TriggerClientEvent('fivem-vehiclekeys:client:syncVehicleLockState', src, netId, vehicle.locked)
end)

RegisterNetEvent('fivem-vehiclekeys:server:toggleVehicleLock', function(netId)
    netId = tonumber(netId)
    local src = source
    local identifier = getIdentifier(src)
    local vehicle = vehicles[netId]

    if not vehicle or not identifier or vehicle.owner ~= identifier then
        TriggerClientEvent('fivem-vehiclekeys:client:showNotification', src, 'notYourKeys')
        return
    end

    vehicle.locked = not vehicle.locked

    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) then
        Entity(entity).state:set('vehicleLocked', vehicle.locked, true)
    end
end)