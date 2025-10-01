-- Effets Visuels et Sonores pour les Voleurs
-- Système d'effets pour les techniques de voleur et Flux d'Ombre

local ROGUE_EFFECTS = {}

-- Configuration des effets par courant
ROGUE_EFFECTS.CURRENT_EFFECTS = {
    ["ombre"] = {
        color = Color(100, 50, 150),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(100, 50, 150, 100)
    },
    ["faucon"] = {
        color = Color(150, 100, 50),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(150, 100, 50, 100)
    },
    ["eclair"] = {
        color = Color(255, 200, 100),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 200, 100, 100)
    }
}

-- Fonction pour obtenir les effets d'un courant
function GetRogueCurrentEffects(currentName)
    return ROGUE_EFFECTS.CURRENT_EFFECTS[currentName] or ROGUE_EFFECTS.CURRENT_EFFECTS["ombre"]
end

-- Fonction pour créer un effet de particules
function CreateRogueParticleEffect(pos, currentName, intensity)
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(intensity or 1)
    effectdata:SetScale(intensity or 1)
    util.Effect(effects.particle, effectdata)
end

-- Fonction pour jouer un son de voleur
function PlayRogueSound(pos, currentName, volume)
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    local soundFile = effects.sound .. math.random(1, 6) .. ".wav"
    sound.Play(soundFile, pos, volume or 75, 100, 1)
end

-- Fonction pour créer un effet d'invisibilité
function CreateRogueInvisibilityEffect(ply, currentName, intensity)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 30)
    
    -- Effet d'invisibilité (particules sombres)
    for i = 0, 8 do
        local angle = (i / 8) * math.pi * 2
        local x = math.cos(angle) * 60
        local y = math.sin(angle) * 60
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

-- Fonction pour créer un effet de dash
function CreateRogueDashEffect(startPos, endPos, currentName, intensity)
    local effects = GetRogueCurrentEffects(currentName)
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
        PlayRogueSound(endPos, currentName, 75)
    end)
end

-- Fonction pour créer un effet d'illusion
function CreateRogueIllusionEffect(pos, currentName, intensity)
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    -- Effet d'illusion (particules multiples)
    for i = 0, 5 do
        local angle = (i / 5) * math.pi * 2
        local x = math.cos(angle) * 40
        local y = math.sin(angle) * 40
        local illusionPos = pos + Vector(x, y, 0)
        
        timer.Simple(i * 0.2, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(illusionPos)
            effectdata:SetMagnitude(intensity or 1)
            effectdata:SetScale(intensity or 1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
end

-- Fonction pour créer un effet de perception
function CreateRoguePerceptionEffect(ply, currentName, intensity)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 50)
    
    -- Effet de perception (cercle de détection)
    for radius = 50, 200, 25 do
        timer.Simple((radius - 50) / 25 * 0.1, function()
            for i = 0, 12 do
                local angle = (i / 12) * math.pi * 2
                local x = math.cos(angle) * radius
                local y = math.sin(angle) * radius
                local detectionPos = pos + Vector(x, y, 0)
                
                local effectdata = EffectData()
                effectdata:SetOrigin(detectionPos)
                effectdata:SetMagnitude(intensity or 1)
                effectdata:SetScale(intensity or 1)
                util.Effect("MuzzleFlash", effectdata)
            end
        end)
    end
end

-- Fonction pour créer un effet de camouflage
function CreateRogueCamouflageEffect(ply, currentName, intensity)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 30)
    
    -- Effet de camouflage (particules environnementales)
    for i = 0, 10 do
        local angle = (i / 10) * math.pi * 2
        local x = math.cos(angle) * 80
        local y = math.sin(angle) * 80
        local camouflagePos = pos + Vector(x, y, 0)
        
        timer.Simple(i * 0.1, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(camouflagePos)
            effectdata:SetMagnitude(intensity or 1)
            effectdata:SetScale(intensity or 1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
end

-- Fonction pour créer un effet de traversée
function CreateRogueTraverseEffect(startPos, endPos, currentName, intensity)
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    local direction = (endPos - startPos):GetNormalized()
    local distance = startPos:Distance(endPos)
    local steps = math.floor(distance / 20)
    
    for i = 0, steps do
        local pos = startPos + (direction * (i * 20))
        
        timer.Simple(i * 0.03, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(pos)
            effectdata:SetMagnitude(intensity or 1)
            effectdata:SetScale(intensity or 1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
    
    -- Son de traversée
    timer.Simple(0.1, function()
        PlayRogueSound(endPos, currentName, 100)
    end)
end

-- Fonction pour créer un effet de vitesse
function CreateRogueSpeedEffect(ply, currentName, intensity)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local effects = GetRogueCurrentEffects(currentName)
    if not effects then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 20)
    
    -- Effet de vitesse (traînée)
    for i = 0, 3 do
        local speedPos = pos + Vector(0, 0, i * 10)
        
        timer.Simple(i * 0.1, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(speedPos)
            effectdata:SetMagnitude(intensity or 1)
            effectdata:SetScale(intensity or 1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
end

-- Hook pour les effets de techniques de voleur
hook.Add("RogueTechniqueExecuted", "Rogue_TechniqueEffects", function(ply, technique, currentName)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local pos = ply:GetPos()
    
    -- Effet de base
    CreateRogueParticleEffect(pos, currentName, 1)
    PlayRogueSound(pos, currentName, 75)
    
    -- Effets spécifiques selon le type
    if technique.effect == "shadow_blend" or technique.effect == "fleet_invisibility" or technique.effect == "perfect_invisibility" then
        CreateRogueInvisibilityEffect(ply, currentName, 1)
    elseif technique.effect == "quick_dash" or technique.effect == "double_dash" or technique.effect == "multiple_dash" then
        local endPos = pos + ply:GetForward() * 200
        CreateRogueDashEffect(pos, endPos, currentName, 1)
    elseif technique.effect == "minor_illusion" or technique.effect == "disturbing_illusions" or technique.effect == "multiple_shadows" then
        CreateRogueIllusionEffect(pos, currentName, 1)
    elseif technique.effect == "immediate_detection" or technique.effect == "enhanced_detection" or technique.effect == "ultimate_perception" then
        CreateRoguePerceptionEffect(ply, currentName, 1)
    elseif technique.effect == "partial_camouflage" or technique.effect == "shadow_fusion" then
        CreateRogueCamouflageEffect(ply, currentName, 1)
    elseif technique.effect == "light_obstacle_pass" or technique.effect == "shadow_transcendence" or technique.effect == "physical_transcendence" then
        local endPos = pos + ply:GetForward() * 100
        CreateRogueTraverseEffect(pos, endPos, currentName, 1)
    elseif technique.effect == "extended_sprint" or technique.effect == "supreme_mobility" then
        CreateRogueSpeedEffect(ply, currentName, 1)
    end
end)

-- Hook pour les effets de Flux d'Ombre actif
hook.Add("HUDPaint", "Rogue_ActiveFluxEffects", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    -- Vérifier si le Flux d'Ombre est actif
    if ply.ActiveShadowFlux then
        local currentName = ply.RogueCurrent or "ombre"
        local intensity = ply.ShadowIntensity or 1
        
        -- Effet de halo autour du joueur
        CreateRogueParticleEffect(ply:GetPos() + Vector(0, 0, 30), currentName, intensity * 0.5)
    end
end)

-- Hook pour les effets de mouvement
hook.Add("PlayerFootstep", "Rogue_MovementEffects", function(ply, pos, foot, sound, volume, rf)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    -- Effet de mouvement furtif
    if ply.ActiveShadowFlux then
        CreateRogueParticleEffect(pos, ply.RogueCurrent or "ombre", 0.3)
    end
end)

-- Fonctions globales pour les autres systèmes
function Rogue_CreateInvisibilityEffect(ply, currentName, intensity)
    CreateRogueInvisibilityEffect(ply, currentName, intensity)
end

function Rogue_CreateDashEffect(startPos, endPos, currentName, intensity)
    CreateRogueDashEffect(startPos, endPos, currentName, intensity)
end

function Rogue_CreateIllusionEffect(pos, currentName, intensity)
    CreateRogueIllusionEffect(pos, currentName, intensity)
end

function Rogue_CreatePerceptionEffect(ply, currentName, intensity)
    CreateRoguePerceptionEffect(ply, currentName, intensity)
end

function Rogue_CreateCamouflageEffect(ply, currentName, intensity)
    CreateRogueCamouflageEffect(ply, currentName, intensity)
end

function Rogue_CreateTraverseEffect(startPos, endPos, currentName, intensity)
    CreateRogueTraverseEffect(startPos, endPos, currentName, intensity)
end

function Rogue_CreateSpeedEffect(ply, currentName, intensity)
    CreateRogueSpeedEffect(ply, currentName, intensity)
end

function Rogue_PlaySound(pos, currentName, volume)
    PlayRogueSound(pos, currentName, volume)
end

print("[RPG Rogue Effects] Système d'effets visuels et sonores de voleur chargé !")
