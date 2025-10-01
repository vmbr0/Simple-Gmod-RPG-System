-- RPG System - Système de Notifications Client
-- Gestion des notifications et effets visuels

-- Variables pour les notifications
local notifications = {}
local notificationQueue = {}

-- Couleurs pour les types de notifications
local notificationColors = {
    info = Color(52, 152, 219),
    success = Color(46, 204, 113),
    warning = Color(241, 196, 15),
    error = Color(231, 76, 60),
    xp = Color(155, 89, 182),
    level = Color(230, 126, 34)
}

-- Fonction pour créer une notification
local function CreateNotification(text, type, duration)
    duration = duration or 3
    
    local notification = {
        text = text,
        type = type or "info",
        startTime = CurTime(),
        duration = duration,
        alpha = 255,
        y = ScrH() - 100
    }
    
    table.insert(notifications, notification)
end

-- Fonction pour dessiner les notifications
local function DrawNotifications()
    local currentTime = CurTime()
    local yOffset = 0
    
    for i = #notifications, 1, -1 do
        local notif = notifications[i]
        local elapsed = currentTime - notif.startTime
        local progress = elapsed / notif.duration
        
        if progress >= 1 then
            table.remove(notifications, i)
        else
            -- Calculer la position et l'alpha
            local alpha = 255 * (1 - progress)
            local x = ScrW() - 400
            local y = notif.y - yOffset
            
            -- Couleur de fond
            local bgColor = notificationColors[notif.type] or notificationColors.info
            bgColor.a = alpha * 0.8
            
            -- Dessiner le fond
            draw.RoundedBox(8, x, y, 380, 50, Color(0, 0, 0, alpha * 0.7))
            draw.RoundedBox(8, x + 2, y + 2, 376, 46, bgColor)
            
            -- Dessiner le texte
            draw.SimpleText(notif.text, "DermaLarge", x + 20, y + 25, Color(255, 255, 255, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Barre de progression
            local barWidth = 376 * (1 - progress)
            draw.RoundedBox(0, x + 2, y + 46, barWidth, 4, Color(255, 255, 255, alpha * 0.5))
            
            yOffset = yOffset + 60
        end
    end
end

-- Hook pour dessiner les notifications
hook.Add("HUDPaint", "RPG_DrawNotifications", DrawNotifications)

-- Réception des notifications du serveur
net.Receive("RPG_Notification", function()
    local message = net.ReadString()
    local type = net.ReadString()
    
    CreateNotification(message, type)
end)

-- Fonction pour afficher les gains XP
local function ShowXPGain(amount, reason)
    local text = "+" .. amount .. " XP"
    if reason then
        text = text .. " (" .. reason .. ")"
    end
    
    CreateNotification(text, "xp", 2)
end

-- Fonction pour afficher les gains de niveau
local function ShowLevelUp(level)
    CreateNotification("🎉 NIVEAU " .. level .. " ATTEINT !", "level", 5)
end

-- Hook pour les effets visuels lors des gains XP
hook.Add("OnEntityCreated", "RPG_XPEffects", function(ent)
    if ent:GetClass() == "prop_physics" then
        -- Effet quand on frappe un prop
        timer.Simple(0.1, function()
            if IsValid(ent) and ent:GetVelocity():Length() > 100 then
                local effectdata = EffectData()
                effectdata:SetOrigin(ent:GetPos())
                effectdata:SetMagnitude(1)
                effectdata:SetScale(1)
                util.Effect("Impact", effectdata)
            end
        end)
    end
end)

-- Système de particules pour les gains XP
local function CreateXPParticle(pos, amount)
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(amount)
    effectdata:SetScale(1)
    util.Effect("MuzzleFlash", effectdata)
end

-- Hook pour les effets de double saut
hook.Add("OnEntityCreated", "RPG_DoubleJumpEffect", function(ent)
    if ent == LocalPlayer() then
        -- Vérifier si le joueur a fait un double saut
        timer.Simple(0.1, function()
            if IsValid(ent) and ent:GetVelocity().z > 200 then
                local effectdata = EffectData()
                effectdata:SetOrigin(ent:GetPos())
                effectdata:SetMagnitude(2)
                effectdata:SetScale(2)
                util.Effect("ThumperDust", effectdata)
            end
        end)
    end
end)

-- Système de barres de vie et mana sur l'HUD
local function DrawRPGHUD()
    if not IsValid(LocalPlayer()) then return end
    
    local ply = LocalPlayer()
    local health = ply:Health()
    local maxHealth = ply:GetMaxHealth()
    local healthPercent = health / maxHealth
    
    -- Barre de vie
    local healthBarX = 20
    local healthBarY = ScrH() - 100
    local healthBarW = 200
    local healthBarH = 20
    
    -- Fond de la barre de vie
    draw.RoundedBox(4, healthBarX, healthBarY, healthBarW, healthBarH, Color(0, 0, 0, 150))
    
    -- Barre de vie
    local healthColor = Color(231, 76, 60)
    if healthPercent > 0.6 then
        healthColor = Color(46, 204, 113)
    elseif healthPercent > 0.3 then
        healthColor = Color(241, 196, 15)
    end
    
    draw.RoundedBox(4, healthBarX, healthBarY, healthBarW * healthPercent, healthBarH, healthColor)
    
    -- Texte de la vie
    draw.SimpleText("Vie: " .. math.floor(health) .. "/" .. maxHealth, "DermaDefault", healthBarX + healthBarW/2, healthBarY + healthBarH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Barre de mana (si disponible)
    if RPG_PLAYER_DATA and RPG_PLAYER_DATA.mana then
        local mana = RPG_PLAYER_DATA.mana
        local maxMana = RPG_PLAYER_DATA.maxMana
        local manaPercent = mana / maxMana
        
        local manaBarX = 20
        local manaBarY = ScrH() - 70
        local manaBarW = 200
        local manaBarH = 15
        
        -- Fond de la barre de mana
        draw.RoundedBox(4, manaBarX, manaBarY, manaBarW, manaBarH, Color(0, 0, 0, 150))
        
        -- Barre de mana
        draw.RoundedBox(4, manaBarX, manaBarY, manaBarW * manaPercent, manaBarH, Color(52, 152, 219))
        
        -- Texte du mana
        draw.SimpleText("Mana: " .. math.floor(mana) .. "/" .. maxMana, "DermaDefault", manaBarX + manaBarW/2, manaBarY + manaBarH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Hook pour dessiner l'HUD RPG
hook.Add("HUDPaint", "RPG_DrawHUD", DrawRPGHUD)

-- Variables globales pour les données du joueur
RPG_PLAYER_DATA = {}

-- Mise à jour des données du joueur
net.Receive("RPG_SendData", function()
    RPG_PLAYER_DATA = net.ReadTable()
end)

-- Fonction pour afficher les informations de niveau
local function ShowLevelInfo()
    if not RPG_PLAYER_DATA or not RPG_PLAYER_DATA.level then return end
    
    local level = RPG_PLAYER_DATA.level
    local currentXP = RPG_PLAYER_DATA.currentXP
    local xpNeeded = RPG_PLAYER_DATA.xpNeeded
    local totalXP = currentXP + xpNeeded
    
    if totalXP > 0 then
        local xpPercent = currentXP / totalXP
        
        -- Barre de progression XP en bas à droite
        local xpBarX = ScrW() - 250
        local xpBarY = ScrH() - 50
        local xpBarW = 200
        local xpBarH = 15
        
        -- Fond de la barre XP
        draw.RoundedBox(4, xpBarX, xpBarY, xpBarW, xpBarH, Color(0, 0, 0, 150))
        
        -- Barre XP
        draw.RoundedBox(4, xpBarX, xpBarY, xpBarW * xpPercent, xpBarH, Color(155, 89, 182))
        
        -- Texte XP
        draw.SimpleText("Niveau " .. level .. " - " .. currentXP .. "/" .. totalXP .. " XP", "DermaDefault", xpBarX + xpBarW/2, xpBarY + xpBarH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Hook pour afficher les informations de niveau
hook.Add("HUDPaint", "RPG_DrawLevelInfo", ShowLevelInfo)

-- Fonction pour créer des effets de particules
local function CreateParticleEffect(pos, effect, scale)
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(scale or 1)
    effectdata:SetScale(scale or 1)
    util.Effect(effect, effectdata)
end

-- Export des fonctions pour utilisation dans d'autres fichiers
_G.RPG_ShowXPGain = ShowXPGain
_G.RPG_ShowLevelUp = ShowLevelUp
_G.RPG_CreateNotification = CreateNotification
_G.RPG_CreateParticleEffect = CreateParticleEffect

print("[RPG System] Système de notifications client initialisé !")
