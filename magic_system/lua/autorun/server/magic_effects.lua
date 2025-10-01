-- Magic System - Effets Magiques
-- Système d'effets visuels et de gameplay pour les sorts

-- Fonction pour créer un projectile magique
function CreateMagicProjectile(ply, element, power)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    -- Créer l'entité projectile
    local projectile = ents.Create("prop_physics")
    if not IsValid(projectile) then return end
    
    projectile:SetModel("models/weapons/w_missile.mdl")
    projectile:SetPos(ply:GetPos() + ply:GetForward() * 50 + Vector(0, 0, 50))
    projectile:SetAngles(ply:GetAngles())
    projectile:Spawn()
    
    -- Propriétés physiques
    local phys = projectile:GetPhysicsObject()
    if IsValid(phys) then
        phys:SetVelocity(ply:GetForward() * 1000)
        phys:SetMass(1)
    end
    
    -- Propriétés magiques
    projectile.MagicElement = element
    projectile.MagicPower = power
    projectile.MagicOwner = ply
    projectile.MagicLifetime = CurTime() + 5
    
    -- Effet visuel
    CreateSpellEffects(ply, element, {effect = "projectile"})
    
    -- Hook pour la collision
    projectile:CallOnRemove("MagicProjectileCollision", function()
        -- Créer une explosion magique
        CreateMagicExplosion(projectile:GetPos(), element, power)
    end)
    
    -- Supprimer après 5 secondes
    timer.Simple(5, function()
        if IsValid(projectile) then
            projectile:Remove()
        end
    end)
end

-- Fonction pour créer une explosion magique
function CreateMagicExplosion(pos, element, power)
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    -- Effet visuel
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(power / 10)
    effectdata:SetScale(2)
    
    if element == "FIRE" then
        util.Effect("Explosion", effectdata)
    elseif element == "WATER" then
        util.Effect("WaterSplash", effectdata)
    elseif element == "EARTH" then
        util.Effect("ThumperDust", effectdata)
    elseif element == "AIR" then
        util.Effect("MuzzleFlash", effectdata)
    elseif element == "ICE" then
        util.Effect("GlassImpact", effectdata)
    elseif element == "LIGHTNING" then
        util.Effect("StunstickImpact", effectdata)
    end
    
    -- Dégâts dans la zone
    for _, ent in pairs(ents.FindInSphere(pos, power)) do
        if IsValid(ent) and ent:IsPlayer() and ent ~= LocalPlayer() then
            local dmg = DamageInfo()
            dmg:SetDamage(power)
            dmg:SetAttacker(LocalPlayer())
            dmg:SetDamageType(DMG_BURN)
            ent:TakeDamageInfo(dmg)
        end
    end
    
    -- Son
    local soundName = "ambient/explosions/explode_" .. math.random(1, 9) .. ".wav"
    sound.Play(soundName, pos, 100, 100, 1)
end

-- Fonction pour créer un mur magique
function CreateMagicWall(ply, element, power)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    local pos = ply:GetPos() + ply:GetForward() * 100
    local ang = ply:GetAngles()
    
    -- Créer le mur
    local wall = ents.Create("prop_physics")
    if not IsValid(wall) then return end
    
    wall:SetModel("models/props_c17/concrete_barrier001a.mdl")
    wall:SetPos(pos)
    wall:SetAngles(ang)
    wall:Spawn()
    
    -- Propriétés magiques
    wall.MagicElement = element
    wall.MagicPower = power
    wall.MagicOwner = ply
    wall.MagicLifetime = CurTime() + 30
    
    -- Effet visuel
    CreateSpellEffects(ply, element, {effect = "wall"})
    
    -- Supprimer après 30 secondes
    timer.Simple(30, function()
        if IsValid(wall) then
            wall:Remove()
        end
    end)
end

-- Fonction pour créer une invocation
function CreateMagicSummon(ply, element, power)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    local pos = ply:GetPos() + ply:GetForward() * 150
    
    -- Créer l'invocation
    local summon = ents.Create("npc_combine_s")
    if not IsValid(summon) then return end
    
    summon:SetPos(pos)
    summon:Spawn()
    
    -- Propriétés magiques
    summon.MagicElement = element
    summon.MagicPower = power
    summon.MagicOwner = ply
    summon.MagicLifetime = CurTime() + 60
    
    -- Améliorer les stats selon l'élément
    if element == "FIRE" then
        summon:SetHealth(summon:GetMaxHealth() * 2)
        summon:SetKeyValue("damagefilter", "fire")
    elseif element == "WATER" then
        summon:SetHealth(summon:GetMaxHealth() * 1.5)
        summon:SetKeyValue("damagefilter", "water")
    elseif element == "EARTH" then
        summon:SetHealth(summon:GetMaxHealth() * 3)
        summon:SetKeyValue("damagefilter", "earth")
    elseif element == "AIR" then
        summon:SetHealth(summon:GetMaxHealth() * 1.2)
        summon:SetKeyValue("damagefilter", "air")
    elseif element == "ICE" then
        summon:SetHealth(summon:GetMaxHealth() * 1.8)
        summon:SetKeyValue("damagefilter", "ice")
    elseif element == "LIGHTNING" then
        summon:SetHealth(summon:GetMaxHealth() * 1.5)
        summon:SetKeyValue("damagefilter", "lightning")
    end
    
    -- Effet visuel
    CreateSpellEffects(ply, element, {effect = "summon"})
    
    -- Supprimer après 60 secondes
    timer.Simple(60, function()
        if IsValid(summon) then
            summon:Remove()
        end
    end)
end

-- Fonction pour créer une zone d'effet
function CreateMagicAOE(ply, element, power)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    local pos = ply:GetPos()
    local radius = power * 2
    
    -- Effet visuel
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(radius)
    effectdata:SetScale(1)
    
    if element == "FIRE" then
        util.Effect("Explosion", effectdata)
    elseif element == "WATER" then
        util.Effect("WaterSplash", effectdata)
    elseif element == "EARTH" then
        util.Effect("ThumperDust", effectdata)
    elseif element == "AIR" then
        util.Effect("MuzzleFlash", effectdata)
    elseif element == "ICE" then
        util.Effect("GlassImpact", effectdata)
    elseif element == "LIGHTNING" then
        util.Effect("StunstickImpact", effectdata)
    end
    
    -- Effet sur les joueurs dans la zone
    for _, ent in pairs(ents.FindInSphere(pos, radius)) do
        if IsValid(ent) and ent:IsPlayer() then
            if element == "FIRE" then
                -- Dégâts de feu
                local dmg = DamageInfo()
                dmg:SetDamage(power / 2)
                dmg:SetAttacker(ply)
                dmg:SetDamageType(DMG_BURN)
                ent:TakeDamageInfo(dmg)
            elseif element == "WATER" then
                -- Guérison
                ent:SetHealth(math.min(ent:GetMaxHealth(), ent:Health() + power / 2))
            elseif element == "EARTH" then
                -- Ralentissement
                ent:SetWalkSpeed(ent:GetWalkSpeed() * 0.5)
                ent:SetRunSpeed(ent:GetRunSpeed() * 0.5)
                timer.Simple(5, function()
                    if IsValid(ent) then
                        ent:SetWalkSpeed(200)
                        ent:SetRunSpeed(400)
                    end
                end)
            elseif element == "AIR" then
                -- Vitesse
                ent:SetWalkSpeed(ent:GetWalkSpeed() * 1.5)
                ent:SetRunSpeed(ent:GetRunSpeed() * 1.5)
                timer.Simple(10, function()
                    if IsValid(ent) then
                        ent:SetWalkSpeed(200)
                        ent:SetRunSpeed(400)
                    end
                end)
            elseif element == "ICE" then
                -- Gel
                ent:SetWalkSpeed(ent:GetWalkSpeed() * 0.3)
                ent:SetRunSpeed(ent:GetRunSpeed() * 0.3)
                timer.Simple(8, function()
                    if IsValid(ent) then
                        ent:SetWalkSpeed(200)
                        ent:SetRunSpeed(400)
                    end
                end)
            elseif element == "LIGHTNING" then
                -- Dégâts électriques
                local dmg = DamageInfo()
                dmg:SetDamage(power / 3)
                dmg:SetAttacker(ply)
                dmg:SetDamageType(DMG_SHOCK)
                ent:TakeDamageInfo(dmg)
            end
        end
    end
end

-- Fonction pour appliquer un buff magique
function ApplyMagicBuff(ply, element, power, duration)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return end
    
    -- Ajouter l'effet
    MAGIC_PLAYERS[steamid].activeEffects[element .. "_buff"] = {
        power = power,
        duration = duration,
        startTime = CurTime()
    }
    
    -- Appliquer l'effet selon l'élément
    if element == "FIRE" then
        -- Bonus de dégâts
        ply:SetWalkSpeed(ply:GetWalkSpeed() * 1.2)
        ply:SetRunSpeed(ply:GetRunSpeed() * 1.2)
    elseif element == "WATER" then
        -- Régénération de vie
        timer.Create("WaterBuff_" .. steamid, 1, duration, function()
            if IsValid(ply) then
                ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + power / 10))
            end
        end)
    elseif element == "EARTH" then
        -- Résistance aux dégâts
        ply:SetMaxHealth(ply:GetMaxHealth() + power)
        ply:SetHealth(ply:Health() + power)
    elseif element == "AIR" then
        -- Vitesse et saut
        ply:SetWalkSpeed(ply:GetWalkSpeed() * 1.5)
        ply:SetRunSpeed(ply:GetRunSpeed() * 1.5)
        ply:SetJumpPower(ply:GetJumpPower() * 1.5)
    elseif element == "ICE" then
        -- Résistance au gel
        ply:SetWalkSpeed(ply:GetWalkSpeed() * 0.8)
        ply:SetRunSpeed(ply:GetRunSpeed() * 0.8)
    elseif element == "LIGHTNING" then
        -- Vitesse et dégâts
        ply:SetWalkSpeed(ply:GetWalkSpeed() * 1.3)
        ply:SetRunSpeed(ply:GetRunSpeed() * 1.3)
    end
    
    -- Supprimer l'effet après la durée
    timer.Simple(duration, function()
        if IsValid(ply) then
            RemoveMagicBuff(ply, element)
        end
    end)
end

-- Fonction pour supprimer un buff magique
function RemoveMagicBuff(ply, element)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return end
    
    -- Supprimer l'effet
    MAGIC_PLAYERS[steamid].activeEffects[element .. "_buff"] = nil
    
    -- Restaurer les stats
    if element == "FIRE" then
        ply:SetWalkSpeed(200)
        ply:SetRunSpeed(400)
    elseif element == "WATER" then
        timer.Remove("WaterBuff_" .. steamid)
    elseif element == "EARTH" then
        ply:SetMaxHealth(ply:GetMaxHealth() - 50)
        ply:SetHealth(ply:Health() - 50)
    elseif element == "AIR" then
        ply:SetWalkSpeed(200)
        ply:SetRunSpeed(400)
        ply:SetJumpPower(200)
    elseif element == "ICE" then
        ply:SetWalkSpeed(200)
        ply:SetRunSpeed(400)
    elseif element == "LIGHTNING" then
        ply:SetWalkSpeed(200)
        ply:SetRunSpeed(400)
    end
end

-- Fonction pour appliquer une armure magique
function ApplyMagicArmor(ply, element, power, duration)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return end
    
    -- Ajouter l'effet
    MAGIC_PLAYERS[steamid].activeEffects[element .. "_armor"] = {
        power = power,
        duration = duration,
        startTime = CurTime()
    }
    
    -- Appliquer l'armure selon l'élément
    if element == "FIRE" then
        -- Armure de feu qui brûle les attaquants
        ply:SetMaxHealth(ply:GetMaxHealth() + power)
        ply:SetHealth(ply:Health() + power)
    elseif element == "WATER" then
        -- Armure de guérison
        ply:SetMaxHealth(ply:GetMaxHealth() + power)
        ply:SetHealth(ply:Health() + power)
    elseif element == "EARTH" then
        -- Armure de pierre
        ply:SetMaxHealth(ply:GetMaxHealth() + power * 2)
        ply:SetHealth(ply:Health() + power * 2)
    elseif element == "AIR" then
        -- Armure de vent
        ply:SetMaxHealth(ply:GetMaxHealth() + power)
        ply:SetHealth(ply:Health() + power)
    elseif element == "ICE" then
        -- Armure de glace
        ply:SetMaxHealth(ply:GetMaxHealth() + power)
        ply:SetHealth(ply:Health() + power)
    elseif element == "LIGHTNING" then
        -- Armure électrique
        ply:SetMaxHealth(ply:GetMaxHealth() + power)
        ply:SetHealth(ply:Health() + power)
    end
    
    -- Supprimer l'effet après la durée
    timer.Simple(duration, function()
        if IsValid(ply) then
            RemoveMagicArmor(ply, element)
        end
    end)
end

-- Fonction pour supprimer une armure magique
function RemoveMagicArmor(ply, element)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return end
    
    -- Supprimer l'effet
    MAGIC_PLAYERS[steamid].activeEffects[element .. "_armor"] = nil
    
    -- Restaurer les stats
    if element == "FIRE" then
        ply:SetMaxHealth(ply:GetMaxHealth() - 50)
        ply:SetHealth(ply:Health() - 50)
    elseif element == "WATER" then
        ply:SetMaxHealth(ply:GetMaxHealth() - 50)
        ply:SetHealth(ply:Health() - 50)
    elseif element == "EARTH" then
        ply:SetMaxHealth(ply:GetMaxHealth() - 100)
        ply:SetHealth(ply:Health() - 100)
    elseif element == "AIR" then
        ply:SetMaxHealth(ply:GetMaxHealth() - 50)
        ply:SetHealth(ply:Health() - 50)
    elseif element == "ICE" then
        ply:SetMaxHealth(ply:GetMaxHealth() - 50)
        ply:SetHealth(ply:Health() - 50)
    elseif element == "LIGHTNING" then
        ply:SetMaxHealth(ply:GetMaxHealth() - 50)
        ply:SetHealth(ply:Health() - 50)
    end
end

-- Fonction pour créer les effets visuels
function CreateSpellEffects(ply, element, spellInfo)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 50)
    
    -- Effet visuel selon l'élément
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(1)
    effectdata:SetScale(1)
    
    if element == "FIRE" then
        util.Effect("MuzzleFlash", effectdata)
    elseif element == "WATER" then
        util.Effect("WaterSplash", effectdata)
    elseif element == "EARTH" then
        util.Effect("ThumperDust", effectdata)
    elseif element == "AIR" then
        util.Effect("MuzzleFlash", effectdata)
    elseif element == "ICE" then
        util.Effect("GlassImpact", effectdata)
    elseif element == "LIGHTNING" then
        util.Effect("StunstickImpact", effectdata)
    end
    
    -- Son selon l'élément
    local soundName = "ambient/energy/spark" .. math.random(1, 6) .. ".wav"
    sound.Play(soundName, pos, 100, 100, 1)
end

-- Timer pour nettoyer les effets expirés
timer.Create("Magic_CleanupEffects", 1, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if not IsValid(ply) or not ply:IsPlayer() then continue end
        
        local steamid = ply:SteamID()
        if not MAGIC_PLAYERS[steamid] then continue end
        
        local data = MAGIC_PLAYERS[steamid]
        
        -- Nettoyer les effets expirés
        for effectName, effectData in pairs(data.activeEffects) do
            if CurTime() - effectData.startTime > effectData.duration then
                data.activeEffects[effectName] = nil
            end
        end
    end
end)

print("[Magic System] Système d'effets magiques initialisé !")
