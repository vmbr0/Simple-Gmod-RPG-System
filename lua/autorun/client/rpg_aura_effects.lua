-- Effets Visuels et Sonores d'Aura
-- Système d'effets pour les techniques d'Aura

local AURA_EFFECTS = {}

-- Configuration des effets par voie
AURA_EFFECTS.PATH_EFFECTS = {
    ["bastion"] = {
        color = Color(100, 150, 255),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(100, 150, 255, 100)
    },
    ["destructeur"] = {
        color = Color(255, 100, 100),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 100, 100, 100)
    },
    ["celere"] = {
        color = Color(255, 255, 100),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 255, 100, 100)
    },
    ["common"] = {
        color = Color(255, 255, 255),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 255, 255, 100)
    }
}

-- Fonction pour obtenir les effets d'une voie
function GetAuraPathEffects(pathName)
    return AURA_EFFECTS.PATH_EFFECTS[pathName] or AURA_EFFECTS.PATH_EFFECTS["common"]
end

-- Fonction pour créer un effet de particules
function CreateAuraParticleEffect(pos, pathName, intensity)
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(intensity or 1)
    effectdata:SetScale(intensity or 1)
    util.Effect(effects.particle, effectdata)
end

-- Fonction pour jouer un son d'Aura
function PlayAuraSound(pos, pathName, volume)
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local soundFile = effects.sound .. math.random(1, 6) .. ".wav"
    sound.Play(soundFile, pos, volume or 75, 100, 1)
end

-- Fonction pour créer un halo d'Aura autour d'un joueur
function CreateAuraHalo(ply, pathName, intensity)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 50)
    local color = effects.glow_color
    color.a = (intensity or 1) * 100
    
    -- Créer un effet de halo
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(intensity or 1)
    effectdata:SetScale(intensity or 1)
    util.Effect("MuzzleFlash", effectdata)
end

-- Fonction pour créer un effet de slash
function CreateAuraSlashEffect(startPos, endPos, pathName, intensity)
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local direction = (endPos - startPos):GetNormalized()
    local distance = startPos:Distance(endPos)
    local steps = math.floor(distance / 50)
    
    for i = 0, steps do
        local pos = startPos + (direction * (i * 50))
        
        local effectdata = EffectData()
        effectdata:SetOrigin(pos)
        effectdata:SetMagnitude(intensity or 1)
        effectdata:SetScale(intensity or 1)
        util.Effect("MuzzleFlash", effectdata)
        
        timer.Simple(i * 0.05, function()
            PlayAuraSound(pos, pathName, 50)
        end)
    end
end

-- Fonction pour créer un effet de zone
function CreateAuraZoneEffect(centerPos, radius, pathName, intensity)
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local points = 8
    for i = 0, points - 1 do
        local angle = (i / points) * math.pi * 2
        local x = math.cos(angle) * radius
        local y = math.sin(angle) * radius
        local pos = centerPos + Vector(x, y, 0)
        
        local effectdata = EffectData()
        effectdata:SetOrigin(pos)
        effectdata:SetMagnitude(intensity or 1)
        effectdata:SetScale(intensity or 1)
        util.Effect("MuzzleFlash", effectdata)
    end
end

-- Fonction pour créer un effet de dash
function CreateAuraDashEffect(startPos, endPos, pathName, intensity)
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local direction = (endPos - startPos):GetNormalized()
    local distance = startPos:Distance(endPos)
    local steps = math.floor(distance / 25)
    
    for i = 0, steps do
        local pos = startPos + (direction * (i * 25))
        
        timer.Simple(i * 0.02, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(pos)
            effectdata:SetMagnitude(intensity or 1)
            effectdata:SetScale(intensity or 1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
    
    -- Son de dash
    timer.Simple(0.1, function()
        PlayAuraSound(endPos, pathName, 75)
    end)
end

-- Fonction pour créer un effet de bouclier
function CreateAuraShieldEffect(ply, pathName, intensity)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 30)
    
    -- Créer un effet de bouclier circulaire
    CreateAuraZoneEffect(pos, 100, pathName, intensity)
    
    -- Effet de particules autour du joueur
    for i = 0, 12 do
        local angle = (i / 12) * math.pi * 2
        local x = math.cos(angle) * 80
        local y = math.sin(angle) * 80
        local particlePos = pos + Vector(x, y, 0)
        
        timer.Simple(i * 0.1, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(particlePos)
            effectdata:SetMagnitude(intensity or 1)
            effectdata:SetScale(intensity or 1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
end

-- Fonction pour créer un effet de stun
function CreateAuraStunEffect(target, pathName, intensity)
    if not IsValid(target) then return end
    
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local pos = target:GetPos() + Vector(0, 0, 50)
    
    -- Effet de stun (étoiles)
    for i = 0, 5 do
        local angle = (i / 5) * math.pi * 2
        local x = math.cos(angle) * 30
        local y = math.sin(angle) * 30
        local starPos = pos + Vector(x, y, 0)
        
        timer.Simple(i * 0.1, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(starPos)
            effectdata:SetMagnitude(intensity or 1)
            effectdata:SetScale(intensity or 1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
    
    -- Son de stun
    PlayAuraSound(pos, pathName, 100)
end

-- Fonction pour créer un effet de knockback
function CreateAuraKnockbackEffect(centerPos, pathName, intensity)
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    -- Effet de vague de choc
    for radius = 50, 200, 25 do
        timer.Simple((radius - 50) / 25 * 0.1, function()
            CreateAuraZoneEffect(centerPos, radius, pathName, intensity)
        end)
    end
    
    -- Son de knockback
    PlayAuraSound(centerPos, pathName, 100)
end

-- Fonction pour créer un effet de brûlure
function CreateAuraBurnEffect(target, pathName, intensity)
    if not IsValid(target) then return end
    
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local pos = target:GetPos() + Vector(0, 0, 30)
    
    -- Effet de flammes
    for i = 0, 3 do
        timer.Simple(i * 0.5, function()
            if IsValid(target) then
                local effectdata = EffectData()
                effectdata:SetOrigin(pos)
                effectdata:SetMagnitude(intensity or 1)
                effectdata:SetScale(intensity or 1)
                util.Effect("MuzzleFlash", effectdata)
            end
        end)
    end
end

-- Fonction pour créer un effet de soin
function CreateAuraHealEffect(target, pathName, intensity)
    if not IsValid(target) then return end
    
    local effects = GetAuraPathEffects(pathName)
    if not effects then return end
    
    local pos = target:GetPos() + Vector(0, 0, 30)
    
    -- Effet de soin (particules vertes)
    for i = 0, 5 do
        timer.Simple(i * 0.2, function()
            if IsValid(target) then
                local effectdata = EffectData()
                effectdata:SetOrigin(pos)
                effectdata:SetMagnitude(intensity or 1)
                effectdata:SetScale(intensity or 1)
                util.Effect("MuzzleFlash", effectdata)
            end
        end)
    end
end

-- Hook pour les effets d'Aura actifs
hook.Add("HUDPaint", "Aura_ActiveEffects", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    -- Vérifier si l'Aura est active
    if ply.AuraActive then
        local pathName = ply.AuraPath or "common"
        local intensity = ply.AuraIntensity or 1
        
        -- Effet de halo autour du joueur
        CreateAuraHalo(ply, pathName, intensity)
    end
end)

-- Hook pour les effets de dégâts
hook.Add("EntityTakeDamage", "Aura_DamageEffects", function(target, dmginfo)
    if not IsValid(target) or not target:IsPlayer() then return end
    
    local attacker = dmginfo:GetAttacker()
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    
    -- Effet de dégâts d'Aura
    if attacker.AuraMeleeBoost then
        CreateAuraSlashEffect(attacker:GetPos(), target:GetPos(), attacker.AuraPath or "common", 1)
    end
    
    -- Effet de réduction de dégâts
    if target.AuraDamageReduction then
        CreateAuraShieldEffect(target, target.AuraPath or "common", 0.5)
    end
end)

-- Hook pour les effets de mouvement
hook.Add("PlayerFootstep", "Aura_MovementEffects", function(ply, pos, foot, sound, volume, rf)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    -- Effet de vitesse d'Aura
    if ply.AuraSpeedBoost then
        CreateAuraParticleEffect(pos, ply.AuraPath or "common", 0.3)
    end
end)

-- Fonctions globales pour les SWEPs
function Aura_CreateSlashEffect(startPos, endPos, pathName, intensity)
    CreateAuraSlashEffect(startPos, endPos, pathName, intensity)
end

function Aura_CreateZoneEffect(centerPos, radius, pathName, intensity)
    CreateAuraZoneEffect(centerPos, radius, pathName, intensity)
end

function Aura_CreateDashEffect(startPos, endPos, pathName, intensity)
    CreateAuraDashEffect(startPos, endPos, pathName, intensity)
end

function Aura_CreateShieldEffect(ply, pathName, intensity)
    CreateAuraShieldEffect(ply, pathName, intensity)
end

function Aura_CreateStunEffect(target, pathName, intensity)
    CreateAuraStunEffect(target, pathName, intensity)
end

function Aura_CreateKnockbackEffect(centerPos, pathName, intensity)
    CreateAuraKnockbackEffect(centerPos, pathName, intensity)
end

function Aura_CreateBurnEffect(target, pathName, intensity)
    CreateAuraBurnEffect(target, pathName, intensity)
end

function Aura_CreateHealEffect(target, pathName, intensity)
    CreateAuraHealEffect(target, pathName, intensity)
end

function Aura_PlaySound(pos, pathName, volume)
    PlayAuraSound(pos, pathName, volume)
end

print("[RPG Aura Effects] Système d'effets visuels et sonores d'Aura chargé !")
