local ESX = exports['essentialmode']:getSharedObject()

CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `irp_clothes-faction-managment` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `job` varchar(50) NOT NULL,
            `grade` int(11) NOT NULL DEFAULT 0,
            `division` varchar(100) DEFAULT NULL,
            `gender` varchar(10) DEFAULT NULL,
            `label` varchar(100) NOT NULL,
            `outfit_data` longtext NOT NULL,
            `creator_identifier` varchar(100) NOT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `idx_job` (`job`),
            KEY `idx_job_grade` (`job`, `grade`),
            KEY `idx_job_division` (`job`, `division`),
            KEY `idx_job_gender` (`job`, `gender`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ]], {}, function()
        print('^2[irp_clothes-faction-managment]^0 Database table `irp_clothes-faction-managment` ready!')
    end)
end)

local function HasManageAccess(xPlayer, jobName)
    if not xPlayer then return false end
    local job = xPlayer.job
    if job.name ~= jobName then return false end
    local minGrade = Config.ManageGrades[jobName]
    if not minGrade then return false end
    return job.grade >= minGrade
end

local function SafeString(val)
    if not val or val == '' then return nil end
    return tostring(val)
end

ESX.RegisterServerCallback('irp_clothes-faction-managment:getOutfits', function(source, cb, jobName)
    if not jobName or jobName == '' then
        cb({})
        return
    end

    MySQL.query(
        'SELECT id, job, grade, division, gender, label, outfit_data, creator_identifier, created_at FROM irp_clothes-faction-managment WHERE job = ? ORDER BY grade ASC, id ASC',
        { jobName },
        function(results)
            if not results then
                cb({})
                return
            end

            local outfits = {}
            for _, row in ipairs(results) do
                local decoded = json.decode(row.outfit_data)
                if decoded then
                    table.insert(outfits, {
                        id          = row.id,
                        job         = row.job,
                        grade       = row.grade,
                        division    = row.division or '',
                        gender      = row.gender or '',
                        label       = row.label,
                        outfit_data = decoded,
                        creator     = row.creator_identifier,
                        created_at  = tostring(row.created_at),
                    })
                end
            end

            cb(outfits)
        end
    )
end)

ESX.RegisterServerCallback('irp_clothes-faction-managment:getManageOutfits', function(source, cb, jobName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(nil) return end

    if not HasManageAccess(xPlayer, jobName) then
        cb(nil)
        return
    end

    MySQL.query(
        'SELECT id, job, grade, division, gender, label, outfit_data, creator_identifier, created_at FROM irp_clothes-faction-managment WHERE job = ? ORDER BY grade ASC, id ASC',
        { jobName },
        function(results)
            if not results then cb({}) return end

            local outfits = {}
            for _, row in ipairs(results) do
                local decoded = json.decode(row.outfit_data)
                if decoded then
                    table.insert(outfits, {
                        id          = row.id,
                        job         = row.job,
                        grade       = row.grade,
                        division    = row.division or '',
                        gender      = row.gender or '',
                        label       = row.label,
                        outfit_data = decoded,
                        creator     = row.creator_identifier,
                        created_at  = tostring(row.created_at),
                    })
                end
            end

            cb(outfits)
        end
    )
end)

RegisterNetEvent('irp_clothes-faction-managment:saveOutfit')
AddEventHandler('irp_clothes-faction-managment:saveOutfit', function(jobName, grade, division, label, outfitData, gender)
    local source  = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not HasManageAccess(xPlayer, jobName) then
        TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'You do not have permission!', 'error')
        return
    end

    if not jobName or not label or not outfitData then
        TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'Invalid data!', 'error')
        return
    end

    local encoded      = json.encode(outfitData)
    local identifier   = xPlayer.identifier
    local divisionVal  = SafeString(division)
    local genderVal    = SafeString(gender)
    local gradeVal     = tonumber(grade) or 0

    MySQL.insert(
        'INSERT INTO irp_clothes-faction-managment (job, grade, division, gender, label, outfit_data, creator_identifier) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { jobName, gradeVal, divisionVal, genderVal, label, encoded, identifier },
        function(insertId)
            if insertId then
                print('^2[irp_clothes-faction-managment]^0 SAVED | ID:' .. insertId .. ' | Job:' .. jobName .. ' | Grade:' .. gradeVal .. ' | Division:' .. (divisionVal or 'none') .. ' | Gender:' .. (genderVal or 'any') .. ' | Label:' .. label .. ' | By:' .. identifier)
                TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'Outfit saved: ' .. label .. ' [ID: ' .. insertId .. ']', 'success')
            else
                TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'Failed to save outfit!', 'error')
            end
        end
    )
end)

RegisterNetEvent('irp_clothes-faction-managment:deleteOutfit')
AddEventHandler('irp_clothes-faction-managment:deleteOutfit', function(outfitId, jobName)
    local source  = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not HasManageAccess(xPlayer, jobName) then
        TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'You do not have permission!', 'error')
        return
    end

    if not outfitId or not jobName then
        TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'Invalid data!', 'error')
        return
    end

    MySQL.query(
        'SELECT id, label FROM irp_clothes-faction-managment WHERE id = ? AND job = ?',
        { outfitId, jobName },
        function(results)
            if not results or #results == 0 then
                TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'Outfit not found!', 'error')
                return
            end

            local outfitLabel = results[1].label

            MySQL.update(
                'DELETE FROM irp_clothes-faction-managment WHERE id = ? AND job = ?',
                { outfitId, jobName },
                function(affected)
                    if affected and affected > 0 then
                        print('^1[irp_clothes-faction-managment]^0 DELETED | ID:' .. outfitId .. ' | Label:' .. outfitLabel .. ' | Job:' .. jobName .. ' | By:' .. xPlayer.identifier)
                        TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'Deleted: ' .. outfitLabel, 'success')
                        TriggerClientEvent('irp_clothes-faction-managment:refreshMenu', source)
                    else
                        TriggerClientEvent('irp_clothes-faction-managment:notify', source, 'Failed to delete!', 'error')
                    end
                end
            )
        end
    )
end)
