-- Magic System - Notifications Client
-- Système de notifications et effets visuels pour la magie

-- Variables pour les notifications
local magicNotifications = {}
local magicNotificationQueue = {}

-- Couleurs pour les types de notifications magiques
local magicNotificationColors = {
    info = Color(100, 150, 255),
    success = Color(100, 255, 100),
    warning = Color(255, 200, 100),
    error = Color(255, 100, 100),
    mana = Color(100, 150, 255),
    spell = Color(200, 100, 255),
    element = Color(255, 150, 100)
}

-- Fonction pour créer une notification magique
local function CreateMagicNotification(text, type, duration)
    duration = duration or 3
    
    local notification = {
        text = text,
        type = type or "info",
        startTime = CurTime(),
        duration = duration,
        alpha = 255,
        y = ScrH() - 100
    }
    
    table.insert(magicNotifications, notification)
end

-- Fonction pour dessiner les notifications magiques
local function DrawMagicNotifications()
    local currentTime = CurTime()
    local yOffset = 0
    
    for i = #magicNotifications, 1, -1 do
        local notif = magicNotifications[i]
        local elapsed = currentTime - notif.startTime
        local progress = elapsed / notif.duration
        
        if progress >= 1 then
            table.remove(magicNotifications, i)
        else
            -- Calculer la position et l'alpha
            local alpha = 255 * (1 - progress)
            local x = ScrW() - 400
            local y = notif.y - yOffset
            
            -- Couleur de fond
            local bgColor = magicNotificationColors[notif.type] or magicNotificationColors.info
            bgColor.a = alpha * 0.8
            
            -- Dessiner le fond avec effet magique
            draw.RoundedBox(8, x, y, 380, 50, Color(0, 0, 0, alpha * 0.7))
            draw.RoundedBox(8, x + 2, y + 2, 376, 46, bgColor)
            
            -- Effet de brillance magique
            draw.RoundedBox(8, x + 2, y + 2, 376, 46, Color(255, 255, 255, alpha * 0.1))
            
            -- Dessiner le texte
            draw.SimpleText(notif.text, "DermaLarge", x + 20, y + 25, Color(255, 255, 255, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Barre de progression magique
            local barWidth = 376 * (1 - progress)
            draw.RoundedBox(0, x + 2, y + 46, barWidth, 4, Color(255, 255, 255, alpha * 0.5))
            
            yOffset = yOffset + 60
        end
    end
end

-- Hook pour dessiner les notifications magiques
hook.Add("HUDPaint", "Magic_DrawNotifications", DrawMagicNotifications)

-- Réception des notifications du serveur
net.Receive("Magic_Notification", function()
    local message = net.ReadString()
    local type = net.ReadString()
    
    CreateMagicNotification(message, type)
end)

-- Fonction pour afficher les gains de mana
local function ShowManaGain(amount, reason)
    local text = "+" .. amount .. " Mana"
    if reason then
        text = text .. " (" .. reason .. ")"
    end
    
    CreateMagicNotification(text, "mana", 2)
end

-- Fonction pour afficher les sorts appris
local function ShowSpellLearned(spellName, element)
    local elementInfo = GetElementInfo(element)
    local text = "✨ " .. spellName .. " (" .. elementInfo.name .. ")"
    
    CreateMagicNotification(text, "spell", 4)
end

-- Fonction pour afficher les sorts lancés
local function ShowSpellCast(spellName, manaCost)
    local text = "🔮 " .. spellName .. " (-" .. manaCost .. " mana)"
    
    CreateMagicNotification(text, "spell", 2)
end

-- Système de barres de mana sur l'HUD
local function DrawMagicHUD()
    if not IsValid(LocalPlayer()) then return end
    
    local ply = LocalPlayer()
    local mana = MAGIC_PLAYER_DATA and MAGIC_PLAYER_DATA.mana or 0
    local maxMana = MAGIC_PLAYER_DATA and MAGIC_PLAYER_DATA.maxMana or 100
    local manaPercent = mana / maxMana
    
    -- Barre de mana
    local manaBarX = 20
    local manaBarY = ScrH() - 140
    local manaBarW = 200
    local manaBarH = 20
    
    -- Fond de la barre de mana
    draw.RoundedBox(4, manaBarX, manaBarY, manaBarW, manaBarH, Color(0, 0, 0, 150))
    
    -- Barre de mana avec effet magique
    draw.RoundedBox(4, manaBarX, manaBarY, manaBarW * manaPercent, manaBarH, Color(100, 150, 255))
    
    -- Effet de brillance
    draw.RoundedBox(4, manaBarX, manaBarY, manaBarW * manaPercent, manaBarH, Color(255, 255, 255, 50))
    
    -- Texte du mana
    draw.SimpleText("Mana: " .. math.floor(mana) .. "/" .. maxMana, "DermaDefault", manaBarX + manaBarW/2, manaBarY + manaBarH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Points de compétence
    local skillPoints = MAGIC_PLAYER_DATA and MAGIC_PLAYER_DATA.skillPoints or 0
    if skillPoints > 0 then
        local skillX = 20
        local skillY = ScrH() - 170
        local skillW = 200
        local skillH = 20
        
        -- Fond
        draw.RoundedBox(4, skillX, skillY, skillW, skillH, Color(0, 0, 0, 150))
        
        -- Barre de points de compétence
        draw.RoundedBox(4, skillX, skillY, skillW, skillH, Color(255, 200, 100))
        
        -- Texte
        draw.SimpleText("Points: " .. skillPoints, "DermaDefault", skillX + skillW/2, skillY + skillH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Hook pour dessiner l'HUD magique
hook.Add("HUDPaint", "Magic_DrawHUD", DrawMagicHUD)

-- Variables globales pour les données du joueur
MAGIC_PLAYER_DATA = {}

-- Mise à jour des données du joueur
net.Receive("Magic_SendData", function()
    MAGIC_PLAYER_DATA = net.ReadTable()
end)

-- Fonction pour afficher les informations de sorts
local function ShowSpellInfo()
    if not MAGIC_PLAYER_DATA or not MAGIC_PLAYER_DATA.spells then return end
    
    -- Afficher les sorts appris en bas à droite
    local x = ScrW() - 300
    local y = ScrH() - 200
    local w = 280
    local h = 150
    
    -- Fond
    draw.RoundedBox(4, x, y, w, h, Color(0, 0, 0, 150))
    
    -- Titre
    draw.SimpleText("SORTS APPRIS", "DermaDefault", x + w/2, y + 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Compter les sorts appris
    local totalSpells = 0
    for element, circles in pairs(MAGIC_PLAYER_DATA.spells) do
        for circle, spells in pairs(circles) do
            for spellIndex, learned in pairs(spells) do
                if learned then
                    totalSpells = totalSpells + 1
                end
            end
        end
    end
    
    -- Afficher le nombre total
    draw.SimpleText("Total: " .. totalSpells .. " sorts", "DermaDefault", x + w/2, y + 30, Color(200, 200, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Afficher les sorts par élément
    local yOffset = 50
    for element, circles in pairs(MAGIC_PLAYER_DATA.spells) do
        local elementSpells = 0
        for circle, spells in pairs(circles) do
            for spellIndex, learned in pairs(spells) do
                if learned then
                    elementSpells = elementSpells + 1
                end
            end
        end
        
        if elementSpells > 0 then
            local elementInfo = GetElementInfo(element)
            draw.SimpleText(elementInfo.icon .. " " .. elementInfo.name .. ": " .. elementSpells, "DermaDefault", x + 10, y + yOffset, elementInfo.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            yOffset = yOffset + 20
        end
    end
end

-- Hook pour afficher les informations de sorts
hook.Add("HUDPaint", "Magic_DrawSpellInfo", ShowSpellInfo)

-- Fonction pour créer des effets de particules magiques
local function CreateMagicParticleEffect(pos, element, scale)
    scale = scale or 1.0
    local elementInfo = GetElementInfo(element)
    if not elementInfo then return end
    
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(scale)
    effectdata:SetScale(scale)
    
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
end

-- Hook pour les effets de sorts
hook.Add("OnEntityCreated", "Magic_SpellEffects", function(ent)
    if ent:GetClass() == "prop_physics" and ent.MagicElement then
        -- Effet quand un sort est lancé
        timer.Simple(0.1, function()
            if IsValid(ent) then
                CreateMagicParticleEffect(ent:GetPos(), ent.MagicElement, 1)
            end
        end)
    end
end)

-- Système de sons magiques
local function PlayMagicSound(soundName, volume)
    volume = volume or 1.0
    local soundFile = "ambient/energy/" .. soundName .. ".wav"
    surface.PlaySound(soundFile)
end

-- Fonction pour afficher les effets de buffs
local function ShowBuffEffects()
    if not IsValid(LocalPlayer()) then return end
    
    local ply = LocalPlayer()
    local steamid = ply:SteamID()
    
    if not MAGIC_PLAYER_DATA or not MAGIC_PLAYER_DATA.activeEffects then return end
    
    local x = 20
    local y = ScrH() - 300
    local w = 200
    local h = 100
    
    -- Fond
    draw.RoundedBox(4, x, y, w, h, Color(0, 0, 0, 150))
    
    -- Titre
    draw.SimpleText("EFFETS ACTIFS", "DermaDefault", x + w/2, y + 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Afficher les effets
    local yOffset = 30
    for effectName, effectData in pairs(MAGIC_PLAYER_DATA.activeEffects) do
        local remaining = effectData.duration - (CurTime() - effectData.startTime)
        if remaining > 0 then
            draw.SimpleText(effectName .. ": " .. math.ceil(remaining) .. "s", "DermaDefault", x + 10, y + yOffset, Color(200, 255, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            yOffset = yOffset + 20
        end
    end
end

-- Hook pour afficher les effets de buffs
hook.Add("HUDPaint", "Magic_DrawBuffEffects", ShowBuffEffects)

-- Export des fonctions pour utilisation dans d'autres fichiers
_G.Magic_ShowManaGain = ShowManaGain
_G.Magic_ShowSpellLearned = ShowSpellLearned
_G.Magic_ShowSpellCast = ShowSpellCast
_G.Magic_CreateNotification = CreateMagicNotification
_G.Magic_CreateParticleEffect = CreateMagicParticleEffect
_G.Magic_PlaySound = PlayMagicSound

print("[Magic System] Système de notifications client initialisé !")
