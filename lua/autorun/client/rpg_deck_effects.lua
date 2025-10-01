-- Effets Visuels et Sonores pour les Decks
-- Système d'effets pour les techniques d'Aura et de Magie

local DECK_EFFECTS = {}

-- Configuration des effets par type
DECK_EFFECTS.TECHNIQUE_EFFECTS = {
    ["aura"] = {
        color = Color(255, 255, 255),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 255, 255, 100)
    },
    ["magic"] = {
        color = Color(255, 150, 255),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 150, 255, 100)
    }
}

-- Configuration des effets par voie/élément
DECK_EFFECTS.PATH_EFFECTS = {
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
    ["fire"] = {
        color = Color(255, 100, 100),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 100, 100, 100)
    },
    ["water"] = {
        color = Color(100, 150, 255),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(100, 150, 255, 100)
    },
    ["earth"] = {
        color = Color(150, 100, 50),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(150, 100, 50, 100)
    },
    ["air"] = {
        color = Color(200, 200, 200),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(200, 200, 200, 100)
    },
    ["ice"] = {
        color = Color(150, 200, 255),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(150, 200, 255, 100)
    },
    ["lightning"] = {
        color = Color(255, 255, 100),
        particle = "MuzzleFlash",
        sound = "ambient/energy/spark",
        glow_color = Color(255, 255, 100, 100)
    }
}

-- Fonction pour obtenir les effets d'une technique
function GetTechniqueEffects(technique, techniqueType)
    local effects = DECK_EFFECTS.TECHNIQUE_EFFECTS[techniqueType] or DECK_EFFECTS.TECHNIQUE_EFFECTS["aura"]
    
    if techniqueType == "aura" and technique.path then
        local pathEffects = DECK_EFFECTS.PATH_EFFECTS[technique.path]
        if pathEffects then
            effects = pathEffects
        end
    elseif techniqueType == "magic" and technique.element then
        local elementEffects = DECK_EFFECTS.PATH_EFFECTS[technique.element]
        if elementEffects then
            effects = elementEffects
        end
    end
    
    return effects
end

-- Fonction pour créer un effet de particules
function CreateTechniqueParticleEffect(pos, technique, techniqueType, intensity)
    local effects = GetTechniqueEffects(technique, techniqueType)
    if not effects then return end
    
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(intensity or 1)
    effectdata:SetScale(intensity or 1)
    util.Effect(effects.particle, effectdata)
end

-- Fonction pour jouer un son de technique
function PlayTechniqueSound(pos, technique, techniqueType, volume)
    local effects = GetTechniqueEffects(technique, techniqueType)
    if not effects then return end
    
    local soundFile = effects.sound .. math.random(1, 6) .. ".wav"
    sound.Play(soundFile, pos, volume or 75, 100, 1)
end

-- Fonction pour créer un effet de slash
function CreateTechniqueSlashEffect(startPos, endPos, technique, techniqueType, intensity)
    local effects = GetTechniqueEffects(technique, techniqueType)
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
            PlayTechniqueSound(pos, technique, techniqueType, 50)
        end)
    end
end

-- Fonction pour créer un effet de zone
function CreateTechniqueZoneEffect(centerPos, radius, technique, techniqueType, intensity)
    local effects = GetTechniqueEffects(technique, techniqueType)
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

-- Fonction pour créer un effet de projectile
function CreateTechniqueProjectileEffect(startPos, endPos, technique, techniqueType, intensity)
    local effects = GetTechniqueEffects(technique, techniqueType)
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
    
    -- Son de projectile
    timer.Simple(0.1, function()
        PlayTechniqueSound(endPos, technique, techniqueType, 75)
    end)
end

-- Fonction pour créer un effet de buff
function CreateTechniqueBuffEffect(ply, technique, techniqueType, intensity)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local effects = GetTechniqueEffects(technique, techniqueType)
    if not effects then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 30)
    
    -- Effet de buff autour du joueur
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

-- Fonction pour créer un effet de soin
function CreateTechniqueHealEffect(target, technique, techniqueType, intensity)
    if not IsValid(target) then return end
    
    local effects = GetTechniqueEffects(technique, techniqueType)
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

-- Fonction pour créer un effet de dégâts
function CreateTechniqueDamageEffect(target, technique, techniqueType, intensity)
    if not IsValid(target) then return end
    
    local effects = GetTechniqueEffects(technique, techniqueType)
    if not effects then return end
    
    local pos = target:GetPos() + Vector(0, 0, 30)
    
    -- Effet de dégâts
    for i = 0, 3 do
        timer.Simple(i * 0.3, function()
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

-- Fonction pour créer un effet de changement de deck
function CreateDeckSwitchEffect(ply, deckIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local pos = ply:GetPos() + Vector(0, 0, 50)
    
    -- Effet de changement de deck
    for i = 0, 8 do
        local angle = (i / 8) * math.pi * 2
        local x = math.cos(angle) * 100
        local y = math.sin(angle) * 100
        local particlePos = pos + Vector(x, y, 0)
        
        timer.Simple(i * 0.1, function()
            local effectdata = EffectData()
            effectdata:SetOrigin(particlePos)
            effectdata:SetMagnitude(1)
            effectdata:SetScale(1)
            util.Effect("MuzzleFlash", effectdata)
        end)
    end
    
    -- Son de changement de deck
    sound.Play("buttons/button15.wav", pos, 75, 100, 1)
end

-- Hook pour les effets de techniques
hook.Add("TechniqueExecuted", "Deck_TechniqueEffects", function(ply, technique, techniqueType)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local pos = ply:GetPos()
    
    -- Effet de base
    CreateTechniqueParticleEffect(pos, technique, techniqueType, 1)
    PlayTechniqueSound(pos, technique, techniqueType, 75)
    
    -- Effets spécifiques selon le type
    if technique.effect == "damage_reduction" or technique.effect == "resistance_boost" then
        CreateTechniqueBuffEffect(ply, technique, techniqueType, 1)
    elseif technique.effect == "speed_boost" then
        CreateTechniqueBuffEffect(ply, technique, techniqueType, 0.8)
    elseif technique.effect == "heal" then
        CreateTechniqueHealEffect(ply, technique, techniqueType, 1)
    elseif technique.effect == "fire_damage" or technique.effect == "damage_boost" then
        CreateTechniqueDamageEffect(ply, technique, techniqueType, 1)
    elseif technique.effect == "ranged_slash" or technique.effect == "ultimate_slash" then
        local endPos = pos + ply:GetForward() * 200
        CreateTechniqueSlashEffect(pos, endPos, technique, techniqueType, 1)
    elseif technique.effect == "fireball" or technique.effect == "rock_throw" then
        local endPos = pos + ply:GetForward() * 300
        CreateTechniqueProjectileEffect(pos, endPos, technique, techniqueType, 1)
    elseif technique.effect == "fire_wall" or technique.effect == "stone_wall" then
        CreateTechniqueZoneEffect(pos, 150, technique, techniqueType, 1)
    end
end)

-- Hook pour les effets de changement de deck
hook.Add("DeckSwitched", "Deck_SwitchEffects", function(ply, deckIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    CreateDeckSwitchEffect(ply, deckIndex)
end)

-- Hook pour les effets de cooldown
hook.Add("HUDPaint", "Deck_CooldownEffects", function()
    if not IsValid(LocalPlayer()) then return end
    
    local ply = LocalPlayer()
    if not ply.DeckData then return end
    
    local deckData = ply.DeckData
    local currentDeck = deckData.decks[deckData.current_deck]
    if not currentDeck then return end
    
    -- Effet de cooldown pour les techniques
    for bindIndex = 1, 5 do
        local techniqueData = currentDeck.techniques[bindIndex]
        if techniqueData then
            local cooldown = deckData.cooldowns[bindIndex]
            if cooldown > CurTime() then
                local timeLeft = cooldown - CurTime()
                if timeLeft < 1 and timeLeft > 0 then
                    -- Effet de fin de cooldown
                    local pos = ply:GetPos() + Vector(0, 0, 30)
                    CreateTechniqueParticleEffect(pos, {icon = "⚡"}, "aura", 0.5)
                end
            end
        end
    end
end)

-- Fonctions globales pour les autres systèmes
function Deck_CreateSlashEffect(startPos, endPos, technique, techniqueType, intensity)
    CreateTechniqueSlashEffect(startPos, endPos, technique, techniqueType, intensity)
end

function Deck_CreateZoneEffect(centerPos, radius, technique, techniqueType, intensity)
    CreateTechniqueZoneEffect(centerPos, radius, technique, techniqueType, intensity)
end

function Deck_CreateProjectileEffect(startPos, endPos, technique, techniqueType, intensity)
    CreateTechniqueProjectileEffect(startPos, endPos, technique, techniqueType, intensity)
end

function Deck_CreateBuffEffect(ply, technique, techniqueType, intensity)
    CreateTechniqueBuffEffect(ply, technique, techniqueType, intensity)
end

function Deck_CreateHealEffect(target, technique, techniqueType, intensity)
    CreateTechniqueHealEffect(target, technique, techniqueType, intensity)
end

function Deck_CreateDamageEffect(target, technique, techniqueType, intensity)
    CreateTechniqueDamageEffect(target, technique, techniqueType, intensity)
end

function Deck_PlaySound(pos, technique, techniqueType, volume)
    PlayTechniqueSound(pos, technique, techniqueType, volume)
end

print("[RPG Deck Effects] Système d'effets visuels et sonores de deck chargé !")
