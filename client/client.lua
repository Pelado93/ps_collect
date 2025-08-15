local RSGCore = exports['rsg-core']:GetCoreObject()
local spawnedPeds = {}
local currentDialog = nil
local blips = {}


local ShowLevelDialog, ShowSuccessDialog, ShowInitialDialog

local function CreateBlip(coords, name)
    local blip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, coords)
    SetBlipSprite(blip, Config.Blip.sprite, true)
    
    Citizen.InvokeNative(0x9CB1A1623062F402, blip, name)
    return blip
end

local function HasAllRequiredItems(items)
    for _, item in ipairs(items) do
        if not RSGCore.Functions.HasItem(item.item, item.amount) then
            return false
        end
    end
    return true
end   

local function FormatItemsList(items)
    local text = ""
    for i, item in ipairs(items) do
        text = text .. item.label .. " (x" .. item.amount .. ")"
        if i < #items then
            text = text .. ", "
        end
    end
    return text
end

local function SafeShowDialog(dialogData)
    CreateThread(function()
        if currentDialog then
            exports["rco-dialogs"]:hideDialog()
            Wait(500)
        end
        currentDialog = true
        exports["rco-dialogs"]:showDialog(dialogData)
    end)
end

local function SafeHideDialog()
    CreateThread(function()
        if currentDialog then
            exports["rco-dialogs"]:hideDialog()
            currentDialog = false
            Wait(500)
        end
    end)
end

ShowLevelDialog = function(npcEntity, level)
    CreateThread(function()
        local levelData = Config.CollectionLevels[level]
        if not levelData then return end

        RSGCore.Functions.TriggerCallback('ps_collect:server:getPlayerLevel', function(currentLevel)
            local itemsList = FormatItemsList(levelData.required_items)
            Wait(500)

            SafeShowDialog({
                npc = npcEntity,
                title = { text = levelData.title },
                name = { text = Config.Texts.npc_name },
                message = { 
                    text = levelData.description .. "\nI need: " .. itemsList, 
                    typeEffect = 40 
                },
                buttons = {
                    {
                        message = Config.Texts.buttons.already_have,
                        onSelect = function()
                            if HasAllRequiredItems(levelData.required_items) then
                                TriggerServerEvent('ps_collect:server:deliverItems', {
                                    level = level,
                                    required_items = levelData.required_items,
                                    reward = levelData.reward
                                })
                                SafeHideDialog()
                            else
                                SafeHideDialog()
                                Wait(500)
                                SafeShowDialog({
                                    npc = npcEntity,
                                    title = { text = Config.Texts.dialogs.error.title },
                                    name = { text = Config.Texts.npc_name },
                                    message = { 
                                        text = Config.Texts.dialogs.error.message, 
                                        typeEffect = 40 
                                    },
                                    buttons = {
                                        {
                                            message = Config.Texts.buttons.come_back,
                                            onSelect = function()
                                                SafeHideDialog()
                                            end
                                        }
                                    }
                                })
                            end
                        end
                    },
                    {
                        message = Config.Texts.buttons.will_search,
                        onSelect = function() SafeHideDialog() end
                    },
                    {
                        message = Config.Texts.buttons.cant_now,
                        onSelect = function() SafeHideDialog() end
                    }
                }
            })
        end)
    end)
end

ShowSuccessDialog = function(npcEntity, nextLevel)
    SafeShowDialog({
        npc = npcEntity,
        title = { text = Config.Texts.dialogs.success.title },
        name = { text = Config.Texts.npc_name },
        message = { 
            text = nextLevel and Config.Texts.dialogs.success.next_level or Config.Texts.dialogs.success.message,
            typeEffect = 40 
        },
        buttons = nextLevel and {
            {
                message = Config.Texts.buttons.next_mission,
                onSelect = function()
                    SafeHideDialog()
                    Wait(500)
                    ShowLevelDialog(npcEntity, nextLevel)
                end
            },
            {
                message = Config.Texts.buttons.maybe_later,
                onSelect = function() SafeHideDialog() end
            }
        } or {
            {
                message = Config.Texts.buttons.thanks,
                onSelect = function() SafeHideDialog() end
            }
        }
    })
end

ShowInitialDialog = function(ped)
    RSGCore.Functions.TriggerCallback('ps_collect:server:getPlayerLevel', function(currentLevel)
        if currentLevel > 1 then
            SafeShowDialog({
                npc = ped,
                title = { text = Config.Texts.dialogs.continue.title },
                name = { text = Config.Texts.npc_name },
                message = { 
                    text = Config.Texts.dialogs.continue.message, 
                    typeEffect = 40 
                },
                buttons = {
                    {
                        message = Config.Texts.buttons.continue,
                        onSelect = function()
                            SafeHideDialog()
                            Wait(500)
                            ShowLevelDialog(ped, currentLevel)
                        end
                    },
                    {
                        message = Config.Texts.buttons.maybe_later,
                        onSelect = function() SafeHideDialog() end
                    }
                }
            })
        else
            SafeShowDialog({
                npc = ped,
                title = { text = Config.Texts.dialogs.initial.title },
                name = { text = Config.Texts.npc_name },
                message = { 
                    text = Config.Texts.dialogs.initial.message, 
                    typeEffect = 40 
                },
                buttons = {
                    {
                        message = Config.Texts.buttons.yes,
                        onSelect = function()
                            SafeHideDialog()
                            Wait(500)
                            ShowLevelDialog(ped, 1)
                        end
                    },
                    {
                        message = Config.Texts.buttons.no,
                        onSelect = function() SafeHideDialog() end
                    }
                }
            })
        end
    end)
end

CreateThread(function()
    for k, v in pairs(Config.NPCLocations) do
        if v.showblip then
            blips[k] = CreateBlip(v.npccoords.xyz, Config.Texts.npc_name)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(500)
        for k,v in pairs(Config.NPCLocations) do
            local distance = #(GetEntityCoords(PlayerPedId()) - v.npccoords.xyz)

            if distance < Config.DistanceSpawn and not spawnedPeds[k] then
                local ped = NearPed(v.npcmodel, v.npccoords)
                spawnedPeds[k] = { spawnedPed = ped }
                
                exports.ox_target:addLocalEntity(ped, {
                    {
                        name = 'collector_menu',
                        icon = 'fas fa-hand',
                        label = Config.Texts.target_label,
                        distance = 2.5,
                        onSelect = function()
                            ShowInitialDialog(ped)
                        end
                    }
                })
            elseif distance >= Config.DistanceSpawn and spawnedPeds[k] then
                exports.ox_target:removeLocalEntity(spawnedPeds[k].spawnedPed)
                if Config.FadeIn then
                    for i = 255, 0, -51 do
                        Wait(50)
                        SetEntityAlpha(spawnedPeds[k].spawnedPed, i, false)
                    end
                end
                DeletePed(spawnedPeds[k].spawnedPed)
                spawnedPeds[k] = nil
            end
        end
    end
end)

function NearPed(npcmodel, npccoords)
    RequestModel(npcmodel)
    while not HasModelLoaded(npcmodel) do Wait(50) end
    
    local ped = CreatePed(npcmodel, npccoords.x, npccoords.y, npccoords.z - 1.0, npccoords.w, false, false, 0, 0)
    SetEntityAlpha(ped, 0, false)
    SetRandomOutfitVariation(ped, true)
    SetEntityCanBeDamaged(ped, false)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedRelationshipGroupHash(ped, GetPedRelationshipGroupHash(ped))
    SetRelationshipBetweenGroups(1, GetPedRelationshipGroupHash(ped), `PLAYER`)
    
    if Config.FadeIn then
        for i = 0, 255, 51 do
            Wait(50)
            SetEntityAlpha(ped, i, false)
        end
    end
    return ped
end

RegisterNetEvent('ps_collect:client:deliverySuccess', function(completedLevel)
    local nextLevel = completedLevel + 1
    if Config.CollectionLevels[nextLevel] then
        Wait(1000)
        for k,v in pairs(spawnedPeds) do
            if v.spawnedPed then
                ShowSuccessDialog(v.spawnedPed, nextLevel)
                break
            end
        end
    else
        for k,v in pairs(spawnedPeds) do
            if v.spawnedPed then
                ShowSuccessDialog(v.spawnedPed)
                break
            end
        end
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for k, v in pairs(blips) do
        RemoveBlip(v)
    end

    for k,v in pairs(spawnedPeds) do
        exports.ox_target:removeLocalEntity(v.spawnedPed)
        DeletePed(v.spawnedPed)
        spawnedPeds[k] = nil
    end
end) 


 