-- RPG System - Système de Gain XP
-- Mécaniques de gain XP : course, kills, frappe de props

-- Variables pour le suivi de la course
local playerRunningStates = {}
local playerPropHitStates = {}

-- Fonction pour vérifier si un joueur court
local function IsPlayerRunning(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    local vel = ply:GetVelocity()
    local speed = vel:Length()
    local runSpeed = ply:GetRunSpeed()
    
    return speed > (runSpeed * 0.7) -- Considéré comme "courir" à 70% de la vitesse de course
end

-- Fonction pour vérifier si un joueur frappe un prop
local function IsPlayerHittingProp(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    local tr = ply:GetEyeTrace()
    local ent = tr.Entity
    
    if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_physics_multiplayer") then
        return true
    end
    
    return false
end

-- Timer pour le suivi de la course et des props
timer.Create("RPG_RunningTracker", 0.1, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if not IsValid(ply) or not ply:IsPlayer() then continue end
        
        local steamid = ply:SteamID()
        if not RPG_PLAYERS[steamid] then continue end
        
        local data = RPG_PLAYERS[steamid]
        local currentTime = CurTime()
        
        -- Suivi de la course
        if IsPlayerRunning(ply) then
            if not playerRunningStates[steamid] then
                playerRunningStates[steamid] = currentTime
                data.lastRunningCheck = currentTime
            else
                local runningTime = currentTime - playerRunningStates[steamid]
                if runningTime >= 1.0 then -- Donner XP toutes les secondes
                    local xpGain = math.floor(RPG_CONFIG.XP_RUNNING * runningTime)
                    if xpGain > 0 then
                        AddXP(ply, xpGain, "Course")
                    end
                    playerRunningStates[steamid] = currentTime
                end
            end
        else
            playerRunningStates[steamid] = nil
        end
        
        -- Suivi des frappes de props
        if ply:KeyDown(IN_ATTACK) and IsPlayerHittingProp(ply) then
            if not playerPropHitStates[steamid] then
                playerPropHitStates[steamid] = currentTime
                data.lastPropHit = currentTime
            else
                local hitTime = currentTime - playerPropHitStates[steamid]
                if hitTime >= 1.0 then -- Donner XP toutes les secondes
                    local xpGain = math.floor(RPG_CONFIG.XP_PROP_HIT * hitTime)
                    if xpGain > 0 then
                        AddXP(ply, xpGain, "Frappe de prop")
                    end
                    playerPropHitStates[steamid] = currentTime
                end
            end
        else
            playerPropHitStates[steamid] = nil
        end
    end
end)

-- Hook pour les kills de joueurs
hook.Add("PlayerDeath", "RPG_PlayerKill", function(victim, inflictor, attacker)
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if not IsValid(victim) or not victim:IsPlayer() then return end
    if attacker == victim then return end -- Suicide
    
    local attackerSteamID = attacker:SteamID()
    local victimSteamID = victim:SteamID()
    
    if not RPG_PLAYERS[attackerSteamID] or not RPG_PLAYERS[victimSteamID] then return end
    
    local attackerLevel = GetLevelFromXP(RPG_PLAYERS[attackerSteamID].totalXP)
    local victimLevel = GetLevelFromXP(RPG_PLAYERS[victimSteamID].totalXP)
    
    -- Calculer l'XP basé sur la différence de niveau
    if victimLevel > attackerLevel then
        local levelDiff = victimLevel - attackerLevel
        local xpGain = RPG_CONFIG.XP_KILL_BONUS * levelDiff
        
        AddXP(attacker, xpGain, "Kill de joueur niveau " .. victimLevel)
        
        -- Notification spéciale pour kill de niveau supérieur
        attacker:ChatPrint("💀 Kill de joueur de niveau supérieur ! +" .. xpGain .. " XP")
    end
end)

-- Hook pour les dégâts avec bonus de force
hook.Add("EntityTakeDamage", "RPG_DamageBonus", function(target, dmgInfo)
    local attacker = dmgInfo:GetAttacker()
    
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if not IsValid(target) then return end
    
    local steamid = attacker:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = RPG_PLAYERS[steamid]
    local forceMultiplier = 1 + (data.stats.force * RPG_CONFIG.FORCE_MULTIPLIER)
    
    -- Appliquer le bonus de dégâts
    local originalDamage = dmgInfo:GetDamage()
    local newDamage = originalDamage * forceMultiplier
    dmgInfo:SetDamage(newDamage)
    
    -- Notification si dégâts significatifs
    if newDamage > originalDamage * 1.1 then
        attacker:ChatPrint("⚔️ Bonus de force : +" .. math.floor((newDamage - originalDamage)) .. " dégâts")
    end
end)

-- Hook pour le double saut (agilité)
hook.Add("OnPlayerHitGround", "RPG_DoubleJump", function(ply, inWater, onFloater, speed)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = RPG_PLAYERS[steamid]
    
    -- Réinitialiser le double saut quand le joueur touche le sol
    if data.canDoubleJump then
        data.canDoubleJump = false
    end
end)

-- Hook pour la gestion du double saut
hook.Add("KeyPress", "RPG_DoubleJumpKey", function(ply, key)
    if key ~= IN_JUMP then return end
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = RPG_PLAYERS[steamid]
    
    -- Vérifier si le joueur a assez d'agilité pour le double saut
    if data.stats.agility >= 10 then
        if not ply:OnGround() and not data.canDoubleJump then
            -- Effectuer le double saut
            local vel = ply:GetVelocity()
            vel.z = 300 * (1 + data.stats.agility * RPG_CONFIG.AGILITY_MULTIPLIER)
            ply:SetVelocity(vel)
            
            data.canDoubleJump = true
            
            -- Effet visuel
            local effectdata = EffectData()
            effectdata:SetOrigin(ply:GetPos())
            effectdata:SetMagnitude(1)
            effectdata:SetScale(1)
            util.Effect("ThumperDust", effectdata)
            
            ply:ChatPrint("🦘 Double saut !")
        end
    end
end)

-- Hook pour la gestion du mana lors de l'utilisation d'armes
hook.Add("PlayerSwitchWeapon", "RPG_ManaUsage", function(ply, oldWeapon, newWeapon)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = RPG_PLAYERS[steamid]
    
    -- Consommer du mana pour certaines armes
    if IsValid(newWeapon) then
        local weaponClass = newWeapon:GetClass()
        local manaCost = 0
        
        -- Définir les coûts de mana par arme
        if weaponClass == "weapon_rpg" then
            manaCost = 20
        elseif weaponClass == "weapon_crossbow" then
            manaCost = 15
        elseif weaponClass == "weapon_slam" then
            manaCost = 25
        end
        
        if manaCost > 0 and data.mana >= manaCost then
            data.mana = data.mana - manaCost
            ply:ChatPrint("🔮 Mana utilisé : -" .. manaCost .. " (" .. math.floor(data.mana) .. "/" .. data.maxMana .. ")")
        elseif manaCost > 0 and data.mana < manaCost then
            ply:ChatPrint("❌ Mana insuffisant ! (" .. math.floor(data.mana) .. "/" .. manaCost .. " requis)")
            return false -- Empêcher le changement d'arme
        end
    end
end)

-- Commande pour afficher les stats d'un joueur
concommand.Add("rpg_stats", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = RPG_PLAYERS[steamid]
    local level = GetLevelFromXP(data.totalXP)
    local currentXP = GetCurrentLevelXP(data.totalXP)
    local xpNeeded = GetXPNeededForNextLevel(data.totalXP)
    
    ply:ChatPrint("=== STATS RPG ===")
    ply:ChatPrint("Niveau: " .. level .. "/" .. RPG_CONFIG.MAX_LEVEL)
    ply:ChatPrint("XP: " .. currentXP .. "/" .. (currentXP + xpNeeded))
    ply:ChatPrint("Points disponibles: " .. data.statPoints)
    ply:ChatPrint("Vie: " .. math.floor(ply:Health()) .. "/" .. ply:GetMaxHealth())
    ply:ChatPrint("Mana: " .. math.floor(data.mana) .. "/" .. data.maxMana)
    ply:ChatPrint("=== STATS ===")
    ply:ChatPrint("Vitesse: " .. data.stats.speed)
    ply:ChatPrint("Force: " .. data.stats.force)
    ply:ChatPrint("Agilité: " .. data.stats.agility)
    ply:ChatPrint("Vitalité: " .. data.stats.vitality)
    ply:ChatPrint("Intelligence: " .. data.stats.intelligence)
end)

-- Commande pour ajouter des points de stats
concommand.Add("rpg_addstat", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not args[1] or not args[2] then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = RPG_PLAYERS[steamid]
    local statName = args[1]
    local amount = tonumber(args[2])
    
    if not amount or amount <= 0 then return end
    if data.statPoints < amount then
        ply:ChatPrint("❌ Points de stats insuffisants !")
        return
    end
    
    -- Vérifier si l'intelligence est débloquée (niveau 20)
    if statName == "intelligence" then
        local level = GetLevelFromXP(data.totalXP)
        if level < 20 then
            ply:ChatPrint("❌ L'intelligence se débloque au niveau 20 !")
            return
        end
    end
    
    -- Ajouter les points
    if data.stats[statName] then
        data.stats[statName] = data.stats[statName] + amount
        data.statPoints = data.statPoints - amount
        
        -- Appliquer les nouveaux stats
        ApplyPlayerStats(ply)
        
        ply:ChatPrint("✅ +" .. amount .. " points en " .. statName)
        SavePlayerData(ply)
    else
        ply:ChatPrint("❌ Stat invalide !")
    end
end)

print("[RPG System] Système de gain XP initialisé !")
