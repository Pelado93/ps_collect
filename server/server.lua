local RSGCore = exports['rsg-core']:GetCoreObject()

local function HasAllRequiredItems(player, items)
    for _, item in ipairs(items) do
        local hasItem = player.Functions.GetItemByName(item.item)
        if not hasItem or hasItem.amount < item.amount then
            return false
        end
    end
    return true
end

RSGCore.Functions.CreateCallback('ps_collect:server:getPlayerLevel', function(source, cb)
    local Player = RSGCore.Functions.GetPlayer(source)
    if not Player then return cb(1) end

    exports.oxmysql:execute('SELECT current_level FROM ps_collect WHERE citizenid = ?', {
        Player.PlayerData.citizenid
    }, function(result)
        if result[1] then cb(result[1].current_level) return end
        
        exports.oxmysql:execute('INSERT INTO ps_collect (citizenid, current_level) VALUES (?, ?)', {
            Player.PlayerData.citizenid, 1
        }, function() cb(1) end)
    end)
end)

RegisterNetEvent('ps_collect:server:deliverItems', function(data)
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    if not Player then return end
    

    if not HasAllRequiredItems(Player, data.required_items) then
        TriggerClientEvent('ox_lib:notify', src, {
            title = Config.Texts.notifications.error.title,
            description = Config.Texts.notifications.error.missing_items,
            type = 'error'
        })
        return
    end
    
    exports.oxmysql:execute('SELECT current_level FROM ps_collect WHERE citizenid = ?', {
        Player.PlayerData.citizenid
    }, function(result)
        local currentLevel = result[1] and result[1].current_level or 1
        
        if currentLevel ~= data.level then
            TriggerClientEvent('ox_lib:notify', src, {
                title = Config.Texts.notifications.error.title,
                description = Config.Texts.notifications.error.wrong_level,
                type = 'error'
            })
            return
        end

        for _, item in ipairs(data.required_items) do
            Player.Functions.RemoveItem(item.item, item.amount)
        end

        Player.Functions.AddMoney('cash', data.reward)
        
        exports.oxmysql:execute(result[1] and 
            'UPDATE ps_collect SET current_level = ? WHERE citizenid = ?' or 
            'INSERT INTO ps_collect (citizenid, current_level) VALUES (?, ?)', {
            currentLevel + 1, Player.PlayerData.citizenid
        })
        
        TriggerClientEvent('ox_lib:notify', src, {
            title = Config.Texts.notifications.success.title,
            description = string.format(Config.Texts.notifications.success.completed, data.level, data.reward),
            type = 'success'
        })
        TriggerClientEvent('ps_collect:client:deliverySuccess', src, data.level)
    end)
end) 