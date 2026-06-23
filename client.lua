local ESX = exports['essentialmode']:getSharedObject()

local cachedOutfits = {}
local lastFetch = {}
local CACHE_TTL = 30000

local function GetSex(ped)
    if GetEntityModel(ped) == GetHashKey('mp_f_freemode_01') then
        return 1
    end
    return 0
end

local function GetGenderString(ped)
    if GetEntityModel(ped) == GetHashKey('mp_f_freemode_01') then
        return 'female'
    end
    return 'male'
end

local function GetPedOutfit(ped)
    return {
        tshirt_1    = GetPedDrawableVariation(ped, 8),
        tshirt_2    = GetPedTextureVariation(ped, 8),
        torso_1     = GetPedDrawableVariation(ped, 11),
        torso_2     = GetPedTextureVariation(ped, 11),
        decals_1    = GetPedDrawableVariation(ped, 10),
        decals_2    = GetPedTextureVariation(ped, 10),
        arms        = GetPedDrawableVariation(ped, 3),
        arms_2      = GetPedTextureVariation(ped, 3),
        pants_1     = GetPedDrawableVariation(ped, 4),
        pants_2     = GetPedTextureVariation(ped, 4),
        shoes_1     = GetPedDrawableVariation(ped, 6),
        shoes_2     = GetPedTextureVariation(ped, 6),
        chain_1     = GetPedDrawableVariation(ped, 7),
        chain_2     = GetPedTextureVariation(ped, 7),
        bproof_1    = GetPedDrawableVariation(ped, 9),
        bproof_2    = GetPedTextureVariation(ped, 9),
        helmet_1    = GetPedPropIndex(ped, 0),
        helmet_2    = GetPedPropTextureIndex(ped, 0),
        glasses_1   = GetPedPropIndex(ped, 1),
        glasses_2   = GetPedPropTextureIndex(ped, 1),
        ears_1      = GetPedPropIndex(ped, 2),
        ears_2      = GetPedPropTextureIndex(ped, 2),
        watches_1   = GetPedPropIndex(ped, 6),
        watches_2   = GetPedPropTextureIndex(ped, 6),
        bracelets_1 = GetPedPropIndex(ped, 7),
        bracelets_2 = GetPedPropTextureIndex(ped, 7),
    }
end

local function SetPedOutfit(ped, outfit)
    SetPedComponentVariation(ped, 8,  outfit.tshirt_1 or 0,  outfit.tshirt_2 or 0,  2)
    SetPedComponentVariation(ped, 11, outfit.torso_1 or 0,   outfit.torso_2 or 0,   2)
    SetPedComponentVariation(ped, 10, outfit.decals_1 or 0,  outfit.decals_2 or 0,  2)
    SetPedComponentVariation(ped, 3,  outfit.arms or 0,      outfit.arms_2 or 0,    2)
    SetPedComponentVariation(ped, 4,  outfit.pants_1 or 0,   outfit.pants_2 or 0,   2)
    SetPedComponentVariation(ped, 6,  outfit.shoes_1 or 0,   outfit.shoes_2 or 0,   2)
    SetPedComponentVariation(ped, 7,  outfit.chain_1 or 0,   outfit.chain_2 or 0,   2)
    SetPedComponentVariation(ped, 9,  outfit.bproof_1 or 0,  outfit.bproof_2 or 0,  2)

    if outfit.helmet_1 and outfit.helmet_1 >= 0 then
        SetPedPropIndex(ped, 0, outfit.helmet_1, outfit.helmet_2 or 0, true)
    else
        ClearPedProp(ped, 0)
    end
    if outfit.glasses_1 and outfit.glasses_1 >= 0 then
        SetPedPropIndex(ped, 1, outfit.glasses_1, outfit.glasses_2 or 0, true)
    else
        ClearPedProp(ped, 1)
    end
    if outfit.ears_1 and outfit.ears_1 >= 0 then
        SetPedPropIndex(ped, 2, outfit.ears_1, outfit.ears_2 or 0, true)
    else
        ClearPedProp(ped, 2)
    end
    if outfit.watches_1 and outfit.watches_1 >= 0 then
        SetPedPropIndex(ped, 6, outfit.watches_1, outfit.watches_2 or 0, true)
    else
        ClearPedProp(ped, 6)
    end
    if outfit.bracelets_1 and outfit.bracelets_1 >= 0 then
        SetPedPropIndex(ped, 7, outfit.bracelets_1, outfit.bracelets_2 or 0, true)
    else
        ClearPedProp(ped, 7)
    end
end

local function TriggerInventory(outfit, jobTag)
    local ped = PlayerPedId()
    local sex = GetSex(ped)
                                         
    TriggerServerEvent(Config.InventoryTriggers.pants,   sex, outfit.pants_1 or 0,    outfit.pants_2 or 0,   'PD')
    TriggerServerEvent(Config.InventoryTriggers.shoes,   sex, outfit.shoes_1 or 0,    outfit.shoes_2 or 0,   'PD')
    TriggerServerEvent(Config.InventoryTriggers.tshirt,  sex, outfit.tshirt_1 or 0,   outfit.tshirt_2 or 0,  'PD')
    TriggerServerEvent(Config.InventoryTriggers.arms,    sex, outfit.arms or 0,       outfit.arms_2 or 0,    'PD')
    TriggerServerEvent(Config.InventoryTriggers.glasses, sex, outfit.glasses_1 or -1, outfit.glasses_2 or 0, 'PD')
    TriggerServerEvent(Config.InventoryTriggers.hat,     sex, outfit.helmet_1 or -1,  outfit.helmet_2 or 0,  'PD')
    TriggerServerEvent(Config.InventoryTriggers.tie,     sex, outfit.chain_1 or 0,    outfit.chain_2 or 0,   'PD')
    TriggerServerEvent(Config.InventoryTriggers.jacket,  sex, outfit.torso_1 or 0,    outfit.torso_2 or 0,   'PD')
    TriggerServerEvent(Config.InventoryTriggers.armor,   sex, outfit.bproof_1 or 0,   outfit.bproof_2 or 0,  'PD')
    TriggerServerEvent(Config.InventoryTriggers.armlet,  sex, outfit.decals_1 or 0,   outfit.decals_2 or 0,  'PD')

    Citizen.CreateThread(function()
        TriggerServerEvent(Config.InventoryTriggers.restore)
    end)
end

local function HasDivisionAccess(playerData, jobName, divisionName)
    if not playerData then return false end
    if not playerData.divisions then return false end
    if not playerData.divisions[jobName] then return false end
    
    local divVal = playerData.divisions[jobName][divisionName]
    
    if divVal == nil then return false end
    if divVal == false then return false end
    if divVal == 0 then return false end
    
    return true
end

local function HasManageAccess(playerData, jobName)
    if playerData.job.name ~= jobName then return false end
    local minGrade = Config.ManageGrades[jobName]
    if not minGrade then return false end
    return playerData.job.grade >= minGrade
end

local function FetchOutfits(jobName, forceRefresh, cb)
    local now = GetGameTimer()
    if not forceRefresh
        and cachedOutfits[jobName]
        and lastFetch[jobName]
        and (now - lastFetch[jobName]) < CACHE_TTL
    then
        cb(cachedOutfits[jobName])
        return
    end
    ESX.TriggerServerCallback('irp_clothes-faction-managment:getOutfits', function(outfits)
        cachedOutfits[jobName] = outfits
        lastFetch[jobName]     = GetGameTimer()
        cb(outfits)
    end, jobName)
end

local function InvalidateCache(jobName)
    cachedOutfits[jobName] = nil
    lastFetch[jobName]     = nil
end

local function ApplyOutfit(outfitEntry, jobName)
    local ped        = PlayerPedId()
    local outfit     = outfitEntry.outfit_data
    local jobLabel   = Config.JobLabels[jobName] or jobName:upper()

    SetPedOutfit(ped, outfit)

    if Config.itemCloth[jobName] then
        TriggerInventory(outfit, jobLabel)
    end

    lib.notify({
        title       = jobLabel,
        description = 'Applied: ' .. outfitEntry.label,
        type        = 'success',
        icon        = Config.JobIcons[jobName] or 'shirt',
    })
end

local function BuildAndShowMenu(jobName, outfits, playerData)
    if not outfits or #outfits == 0 then
        lib.notify({ title = 'Clothes', description = 'No outfits available!', type = 'error' })
        return
    end

    local ped          = PlayerPedId()
    local playerGender = GetGenderString(ped)
    local playerGrade  = playerData.job.grade
    local jobLabel     = Config.JobLabels[jobName] or jobName:upper()
    local options      = {}
    local gradeMap     = {}
    local generalList  = {}
    local divisionMap  = {}

    for _, entry in ipairs(outfits) do
        if entry.gender and entry.gender ~= '' and entry.gender ~= playerGender then
            goto continue
        end

        if entry.division and entry.division ~= '' then
            if not divisionMap[entry.division] then
                divisionMap[entry.division] = {}
            end
            table.insert(divisionMap[entry.division], entry)
        elseif entry.grade == -1 then
            table.insert(generalList, entry)
        else
            if not gradeMap[entry.grade] then
                gradeMap[entry.grade] = {}
            end
            table.insert(gradeMap[entry.grade], entry)
        end

        ::continue::
    end

    if #generalList > 0 then
        table.insert(options, {
            title    = 'General Outfits',
            icon     = 'shirt',
            disabled = true,
        })
        for _, entry in ipairs(generalList) do
            local e = entry
            table.insert(options, {
                title       = e.label,
                description = 'ID: ' .. e.id .. '  |  Gender: ' .. (e.gender ~= '' and e.gender or 'any'),
                icon        = 'shirt',
                onSelect    = function() ApplyOutfit(e, jobName) end,
            })
        end
    end

    if gradeMap[playerGrade] and #gradeMap[playerGrade] > 0 then
        local gradeLabel = Config.GradeLabels[playerGrade] or ('Grade ' .. playerGrade)
        table.insert(options, {
            title    = gradeLabel .. ' Outfits',
            icon     = 'star',
            disabled = true,
        })
        for _, entry in ipairs(gradeMap[playerGrade]) do
            local e = entry
            table.insert(options, {
                title       = e.label,
                description = 'ID: ' .. e.id .. '  |  Grade: ' .. playerGrade .. '  |  Gender: ' .. (e.gender ~= '' and e.gender or 'any'),
                icon        = 'shirt',
                onSelect    = function() ApplyOutfit(e, jobName) end,
            })
        end
    end

    if Config.Divisions[jobName] then
        for divKey, divLabel in pairs(Config.Divisions[jobName]) do
            local hasAccess  = HasDivisionAccess(playerData, jobName, divKey)
            local divEntries = divisionMap[divKey]

            if divEntries and #divEntries > 0 then
                table.insert(options, {
                    title    = divLabel .. ' Division',
                    icon     = 'shield-halved',
                    disabled = true,
                })

                for _, entry in ipairs(divEntries) do
                    local e          = entry
                    local gradeLabel = Config.GradeLabels[e.grade] or ('Grade ' .. e.grade)

                    if hasAccess then
                        table.insert(options, {
                            title       = e.label,
                            description = 'ID: ' .. e.id .. '  |  ' .. gradeLabel .. '  |  Gender: ' .. (e.gender ~= '' and e.gender or 'any'),
                            icon        = 'shield-halved',
                            onSelect    = function() ApplyOutfit(e, jobName) end,
                        })
                    else
                        table.insert(options, {
                            title       = e.label,
                            description = 'No access to ' .. divLabel .. ' division',
                            icon        = 'lock',
                            disabled    = true,
                        })
                    end
                end
            end
        end
    end

    if #options == 0 then
        lib.notify({ title = jobLabel, description = 'No accessible outfits for your rank!', type = 'error' })
        return
    end

    lib.registerContext({
        id      = 'irp_clothes-faction-managment_menu_' .. jobName,
        title   = jobLabel .. ' — Outfit Selection',
        options = options,
    })
    lib.showContext('irp_clothes-faction-managment_menu_' .. jobName)
end

local function BuildAndShowManageMenu(jobName, outfits, genderFilter)
    local jobLabel = Config.JobLabels[jobName] or jobName:upper()
    local options  = {}

    if not outfits or #outfits == 0 then
        lib.notify({ title = jobLabel, description = 'No outfits to manage!', type = 'error' })
        return
    end

    for _, entry in ipairs(outfits) do
        if genderFilter and genderFilter ~= '' then
            if entry.gender ~= genderFilter then
                goto continue
            end
        end

        local e          = entry
        local divText    = (e.division and e.division ~= '') and (' | DIV: ' .. e.division:upper()) or ''
        local gradeLabel = Config.GradeLabels[e.grade] or ('Grade ' .. e.grade)
        local genderText = (e.gender and e.gender ~= '') and (' | ' .. e.gender:upper()) or ' | ANY'

        table.insert(options, {
            title       = '[' .. e.id .. '] ' .. e.label,
            description = gradeLabel .. divText .. genderText,
            icon        = 'trash',
            onSelect    = function()
                Citizen.CreateThread(function()
                    local confirmed = lib.alertDialog({
                        header   = 'Delete Outfit',
                        content  = 'Delete **' .. e.label .. '** (ID: ' .. e.id .. ') from **' .. jobLabel .. '**?\n\nThis cannot be undone.',
                        centered = true,
                        cancel   = true,
                    })
                    if confirmed == 'confirm' then
                        TriggerServerEvent('irp_clothes-faction-managment:deleteOutfit', e.id, jobName)
                    end
                end)
            end,
        })

        ::continue::
    end

    if #options == 0 then
        lib.notify({ title = jobLabel, description = 'No outfits found for this filter!', type = 'error' })
        return
    end

    lib.registerContext({
        id      = 'irp_manage_clothes_' .. jobName,
        title   = jobLabel .. ' — Manage (' .. (genderFilter ~= '' and genderFilter:upper() or 'ALL') .. ')',
        options = options,
    })
    lib.showContext('irp_manage_clothes_' .. jobName)
end
local function OpenSetClothInput(playerData)
    local jobName  = playerData.job.name
    local jobLabel = Config.JobLabels[jobName] or jobName:upper()

    local divisionOptions = {{ value = '', label = 'None' }}
    if Config.Divisions[jobName] then
        for divKey, divLabel in pairs(Config.Divisions[jobName]) do
            table.insert(divisionOptions, { value = divKey, label = divLabel })
        end
    end

    local input = lib.inputDialog(jobLabel .. ' — Save Outfit', {
        {
            type        = 'number',
            label       = 'Grade',
            description = 'Enter grade number (-1 for general)',
            default     = playerData.job.grade,
            min         = -1,
            max         = 20,
            required    = true,
        },
        {
            type        = 'input',
            label       = 'Outfit Label',
            description = 'Name for this outfit',
            placeholder = 'e.g. Patrol Uniform',
            required    = true,
            min         = 2,
            max         = 50,
        },
        {
            type        = 'select',
            label       = 'Division (Optional)',
            description = 'Leave as None if not division-specific',
            options     = divisionOptions,
        },
    })

    if not input then return end

    local grade    = tonumber(input[1])
    local label    = tostring(input[2])
    local division = tostring(input[3] or '')

    if not grade then
        lib.notify({ title = 'SetCloth', description = 'Grade must be a valid number!', type = 'error' })
        return
    end

    if not label or label == '' then
        lib.notify({ title = 'SetCloth', description = 'Label cannot be empty!', type = 'error' })
        return
    end

    local ped    = PlayerPedId()
    local outfit = GetPedOutfit(ped)
    local gender = GetGenderString(ped)

    TriggerServerEvent('irp_clothes-faction-managment:saveOutfit', jobName, grade, division, label, outfit, gender)
end

RegisterNetEvent('irp_clothes-faction-managment:openMenu')
AddEventHandler('irp_clothes-faction-managment:openMenu', function(jobName)
    local playerData = ESX.GetPlayerData()

    if not jobName or jobName == '' then
        jobName = playerData.job.name
    end

    if not Config.AllowedJobs[jobName] then
        lib.notify({ title = 'Clothes', description = 'No outfits available for this job!', type = 'error' })
        return
    end

    if playerData.job.name ~= jobName then
        lib.notify({ title = 'Clothes', description = 'You are not in this department!', type = 'error' })
        return
    end

    FetchOutfits(jobName, false, function(outfits)
        BuildAndShowMenu(jobName, outfits, playerData)
    end)
end)

RegisterNetEvent('irp_clothes-faction-managment:refreshMenu')
AddEventHandler('irp_clothes-faction-managment:refreshMenu', function()
    local playerData = ESX.GetPlayerData()
    InvalidateCache(playerData.job.name)
end)

RegisterNetEvent('irp_clothes-faction-managment:notify')
AddEventHandler('irp_clothes-faction-managment:notify', function(msg, ntype)
    lib.notify({ title = 'Clothes', description = msg, type = ntype or 'inform' })
end)

RegisterCommand('setcloth', function(_, args)
    local playerData = ESX.GetPlayerData()
    local jobName    = playerData.job.name

    if not Config.AllowedJobs[jobName] then
        lib.notify({ title = 'SetCloth', description = 'Your job is not allowed!', type = 'error' })
        return
    end

    if not HasManageAccess(playerData, jobName) then
        lib.notify({ title = 'SetCloth', description = 'You do not have permission!', type = 'error' })
        return
    end

    if #args == 0 then
        OpenSetClothInput(playerData)
        return
    end

    local grade    = tonumber(args[1])
    local label    = args[2]
    local division = ''

    if args[3] then
        if Config.Divisions[jobName] and Config.Divisions[jobName][args[3]:lower()] then
            division = args[3]:lower()
        else
            lib.notify({ title = 'SetCloth', description = 'Invalid division: ' .. args[3], type = 'error' })
            return
        end
    end

    if not grade then
        lib.notify({ title = 'SetCloth', description = 'Usage: /setcloth [grade] [label] (optional: [division])', type = 'error' })
        return
    end

    if not label or label == '' then
        lib.notify({ title = 'SetCloth', description = 'Label is required!', type = 'error' })
        return
    end

    local ped    = PlayerPedId()
    local outfit = GetPedOutfit(ped)
    local gender = GetGenderString(ped)

    TriggerServerEvent('irp_clothes-faction-managment:saveOutfit', jobName, grade, division, label, outfit, gender)
end, false)

RegisterCommand('factioncloth', function(_, args)
    local playerData   = ESX.GetPlayerData()
    local jobName      = playerData.job.name
    local genderFilter = (args[1] and (args[1]:lower() == 'female' or args[1]:lower() == 'male')) and args[1]:lower() or ''

    if not Config.AllowedJobs[jobName] then
        lib.notify({ title = 'FactionCloth', description = 'Your job has no managed outfits!', type = 'error' })
        return
    end

    if not HasManageAccess(playerData, jobName) then
        lib.notify({ title = 'FactionCloth', description = 'You do not have permission to manage outfits!', type = 'error' })
        return
    end

    ESX.TriggerServerCallback('irp_clothes-faction-managment:getManageOutfits', function(outfits)
        if outfits == nil then
            lib.notify({ title = 'FactionCloth', description = 'Access denied!', type = 'error' })
            return
        end
        BuildAndShowManageMenu(jobName, outfits, genderFilter)
    end, jobName)
end, false)

RegisterCommand('checkmenu', function(_, args)
TriggerEvent('irp_clothes-faction-managment:openMenu', args[1])
end, false)