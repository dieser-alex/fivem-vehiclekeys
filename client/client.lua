local busy, lastVehicle = false, nil
local ownedVehicles, lockState = {}, {}
local notifyCounter = 0

local function notify(key)
    if not Config.Notifications or not Config.Locales[key] then return end
    notifyCounter = (notifyCounter + 1) % 10

    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(Config.Locales[key] .. string.rep(' ', notifyCounter))
    EndTextCommandThefeedPostTicker(false, true)
end

local function getClosestVehicle(coords)
    local closest, closestDist = nil, Config.InteractDistance
    for _, v in ipairs(GetGamePool('CVehicle')) do
        local dist = #(coords - GetEntityCoords(v))
        if dist <= closestDist then
            closest, closestDist = v, dist
        end
    end
    return closest
end

local function runLockEffects(vehicle, locked)
    local playerPed = PlayerPedId()

    SetVehicleDoorsLocked(vehicle, locked and 2 or 1)

    if Config.EnableSound then
        PlaySoundFrontend(-1, locked and 'Remote_Control_Close' or 'Remote_Control_Open', 'PI_Menu_Sounds', true)
    end

    if Config.EnableAnimation and not IsPedInAnyVehicle(playerPed, false) then
        local animDict, animName = 'anim@mp_player_intmenu@key_fob@', 'fob_click'
        RequestAnimDict(animDict)
        local attempts = 0
        while not HasAnimDictLoaded(animDict) and attempts < 50 do
            Wait(0)
            attempts = attempts + 1
        end
        if HasAnimDictLoaded(animDict) then
            TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, Config.ToggleAnimationDuration, 49, 0, false, false, false)
        end
    end

    if Config.EnableLights then
        local interval = math.floor(Config.ToggleAnimationDuration / 4)
        for i = 1, 4 do
            if DoesEntityExist(vehicle) then
                SetVehicleLights(vehicle, i % 2 == 1 and 2 or 0)
            end
            Wait(interval)
        end
    else
        Wait(Config.ToggleAnimationDuration)
    end

    busy = false
end

RegisterNetEvent('fivem-vehiclekeys:client:showNotification', function(key)
    notify(key)
    if key == 'notYourKeys' then busy = false end
end)

RegisterNetEvent('fivem-vehiclekeys:client:setVehicleOwner', function(netId, isOwner)
    ownedVehicles[netId] = isOwner
end)

RegisterNetEvent('fivem-vehiclekeys:client:syncVehicleLockState', function(netId, locked)
    lockState[netId] = locked
end)

AddStateBagChangeHandler('vehicleLocked', '', function(bagName, _, value)
    local vehicle = GetEntityFromStateBagName(bagName)
    if DoesEntityExist(vehicle) then
        SetVehicleDoorsLocked(vehicle, value and 2 or 1)
    end
end)

RegisterCommand(Config.KeybindCommand, function()
    if busy then return end

    local vehicle = getClosestVehicle(GetEntityCoords(PlayerPedId()))
    if not vehicle then return notify('noVehicleNearby') end

    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    if not ownedVehicles[netId] then return notify('notYourKeys') end

    busy = true
    local newLocked = not lockState[netId]
    lockState[netId] = newLocked

    notify(newLocked and 'locked' or 'unlocked')
    TriggerServerEvent('fivem-vehiclekeys:server:toggleVehicleLock', netId)
    CreateThread(function() runLockEffects(vehicle, newLocked) end)
end, false)

RegisterKeyMapping(Config.KeybindCommand, 'Fahrzeug auf-/zuschließen', 'keyboard', Config.KeybindDefaultKey)

CreateThread(function()
    while true do
        Wait(300)
        local playerPed = PlayerPedId()
        local vehicle = IsPedInAnyVehicle(playerPed, false) and GetVehiclePedIsIn(playerPed, false) or nil

        if vehicle ~= lastVehicle then
            if vehicle and GetPedInVehicleSeat(vehicle, -1) == playerPed then
                TriggerServerEvent('fivem-vehiclekeys:server:claimVehicleKeys', NetworkGetNetworkIdFromEntity(vehicle))
            end
            lastVehicle = vehicle
        end
    end
end)