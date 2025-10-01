-- RPG System - Menu Client
-- Interface utilisateur pour le système RPG

-- Variables du menu
local rpgMenuOpen = false
local rpgFrame = nil
local playerData = {}
local statButtons = {}

-- Couleurs du thème
local colors = {
    primary = Color(41, 128, 185),
    secondary = Color(52, 73, 94),
    success = Color(46, 204, 113),
    warning = Color(241, 196, 15),
    danger = Color(231, 76, 60),
    dark = Color(44, 62, 80),
    light = Color(236, 240, 241),
    text = Color(255, 255, 255)
}

-- Fonction pour créer le menu principal
local function CreateRPGMenu()
    if rpgFrame then
        rpgFrame:Remove()
    end
    
    -- Frame principal
    rpgFrame = vgui.Create("DFrame")
    rpgFrame:SetSize(800, 600)
    rpgFrame:Center()
    rpgFrame:SetTitle("")
    rpgFrame:SetDraggable(true)
    rpgFrame:ShowCloseButton(true)
    rpgFrame:MakePopup()
    rpgFrame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, colors.dark)
        draw.RoundedBox(8, 2, 2, w-4, 30, colors.primary)
        
        -- Titre
        draw.SimpleText("SYSTÈME RPG", "DermaLarge", w/2, 15, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Panel de contenu
    local contentPanel = vgui.Create("DPanel", rpgFrame)
    contentPanel:SetPos(10, 40)
    contentPanel:SetSize(780, 550)
    contentPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(52, 73, 94, 200))
    end
    
    -- Informations du joueur
    CreatePlayerInfoPanel(contentPanel)
    
    -- Panel des stats
    CreateStatsPanel(contentPanel)
    
    -- Panel des actions
    CreateActionsPanel(contentPanel)
end

-- Fonction pour créer le panel d'informations du joueur
local function CreatePlayerInfoPanel(parent)
    local infoPanel = vgui.Create("DPanel", parent)
    infoPanel:SetPos(10, 10)
    infoPanel:SetSize(760, 120)
    infoPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, colors.secondary)
        
        -- Barre de progression XP
        local xpProgress = 0
        local currentXP = tonumber(playerData.currentXP or 0) or 0
        local xpNeeded = tonumber(playerData.xpNeeded or 0) or 0
        if xpNeeded > 0 then
            xpProgress = currentXP / (currentXP + xpNeeded)
        end
        
        -- Fond de la barre XP
        draw.RoundedBox(2, 20, 80, w-40, 20, Color(0, 0, 0, 100))
        -- Barre XP
        draw.RoundedBox(2, 20, 80, (w-40) * xpProgress, 20, colors.success)
        -- Bordure de la barre XP
        draw.RoundedBox(2, 20, 80, w-40, 20, Color(255, 255, 255, 50))
    end
    
    -- Labels d'informations
    local levelLabel = vgui.Create("DLabel", infoPanel)
    levelLabel:SetPos(20, 15)
    levelLabel:SetSize(200, 20)
    levelLabel:SetText("Niveau: " .. (playerData.level or 1))
    levelLabel:SetTextColor(colors.text)
    levelLabel:SetFont("DermaLarge")
    
    local xpLabel = vgui.Create("DLabel", infoPanel)
    xpLabel:SetPos(20, 40)
    xpLabel:SetSize(400, 20)
    xpLabel:SetText("XP: " .. (playerData.currentXP or 0) .. " / " .. ((playerData.currentXP or 0) + (playerData.xpNeeded or 0)))
    xpLabel:SetTextColor(colors.light)
    xpLabel:SetFont("DermaDefault")
    
    local pointsLabel = vgui.Create("DLabel", infoPanel)
    pointsLabel:SetPos(20, 60)
    pointsLabel:SetSize(200, 20)
    pointsLabel:SetText("Points disponibles: " .. (playerData.statPoints or 0))
    pointsLabel:SetTextColor(colors.warning)
    pointsLabel:SetFont("DermaDefault")
    
    -- Informations de vie et mana
    local healthLabel = vgui.Create("DLabel", infoPanel)
    healthLabel:SetPos(400, 15)
    healthLabel:SetSize(200, 20)
    healthLabel:SetText("Vie: " .. (playerData.health or 100) .. " / " .. (playerData.maxHealth or 100))
    healthLabel:SetTextColor(colors.danger)
    healthLabel:SetFont("DermaDefault")
    
    local manaLabel = vgui.Create("DLabel", infoPanel)
    manaLabel:SetPos(400, 35)
    manaLabel:SetSize(200, 20)
    manaLabel:SetText("Mana: " .. (playerData.mana or 100) .. " / " .. (playerData.maxMana or 100))
    manaLabel:SetTextColor(colors.primary)
    manaLabel:SetFont("DermaDefault")
    
    -- Barre de vie
    local healthProgress = ((playerData.health or 100) / (playerData.maxHealth or 100))
    local healthBar = vgui.Create("DPanel", infoPanel)
    healthBar:SetPos(400, 55)
    healthBar:SetSize(200, 15)
    healthBar.Paint = function(self, w, h)
        draw.RoundedBox(2, 0, 0, w, h, Color(0, 0, 0, 100))
        draw.RoundedBox(2, 0, 0, w * healthProgress, h, colors.danger)
    end
    
    -- Barre de mana
    local manaProgress = (playerData.mana or 100) / (playerData.maxMana or 100)
    local manaBar = vgui.Create("DPanel", infoPanel)
    manaBar:SetPos(400, 75)
    manaBar:SetSize(200, 15)
    manaBar.Paint = function(self, w, h)
        draw.RoundedBox(2, 0, 0, w, h, Color(0, 0, 0, 100))
        draw.RoundedBox(2, 0, 0, w * manaProgress, h, colors.primary)
    end
end

-- Fonction pour créer le panel des stats
local function CreateStatsPanel(parent)
    local statsPanel = vgui.Create("DPanel", parent)
    statsPanel:SetPos(10, 140)
    statsPanel:SetSize(760, 300)
    statsPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, colors.secondary)
        
        -- Titre
        draw.SimpleText("STATISTIQUES", "DermaLarge", w/2, 15, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Stats disponibles
    local stats = {
        {name = "Vitesse", key = "speed", desc = "Augmente la vitesse de déplacement", icon = "🏃"},
        {name = "Force", key = "force", desc = "Augmente les dégâts infligés", icon = "💪"},
        {name = "Agilité", key = "agility", desc = "Augmente la vitesse de saut et permet le double saut", icon = "🦘"},
        {name = "Vitalité", key = "vitality", desc = "Augmente la vie maximale", icon = "❤️"},
        {name = "Intelligence", key = "intelligence", desc = "Augmente le mana et la régénération", icon = "🧠"}
    }
    
    for i, stat in ipairs(stats) do
        local y = 50 + (i-1) * 50
        
        -- Panel de stat
        local statPanel = vgui.Create("DPanel", statsPanel)
        statPanel:SetPos(10, y)
        statPanel:SetSize(740, 45)
        statPanel.Paint = function(self, w, h)
            local isLocked = stat.key == "intelligence" and (playerData.level or 1) < 20
            local bgColor = isLocked and Color(100, 100, 100, 100) or colors.dark
            
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
            
            if isLocked then
                draw.SimpleText("🔒 DÉBLOQUÉ AU NIVEAU 20", "DermaDefault", w/2, h/2, colors.warning, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        
        -- Icône
        local iconLabel = vgui.Create("DLabel", statPanel)
        iconLabel:SetPos(10, 10)
        iconLabel:SetSize(30, 25)
        iconLabel:SetText(stat.icon)
        iconLabel:SetTextColor(colors.text)
        iconLabel:SetFont("DermaLarge")
        
        -- Nom de la stat
        local nameLabel = vgui.Create("DLabel", statPanel)
        nameLabel:SetPos(50, 5)
        nameLabel:SetSize(150, 20)
        nameLabel:SetText(stat.name)
        nameLabel:SetTextColor(colors.text)
        nameLabel:SetFont("DermaDefault")
        
        -- Description
        local descLabel = vgui.Create("DLabel", statPanel)
        descLabel:SetPos(50, 20)
        descLabel:SetSize(300, 20)
        descLabel:SetText(stat.desc)
        descLabel:SetTextColor(colors.light)
        descLabel:SetFont("DermaDefault")
        
        -- Niveau actuel
        local levelLabel = vgui.Create("DLabel", statPanel)
        levelLabel:SetPos(400, 15)
        levelLabel:SetSize(100, 20)
        levelLabel:SetText("Niveau: " .. (playerData.stats and playerData.stats[stat.key] or 0))
        levelLabel:SetTextColor(colors.success)
        levelLabel:SetFont("DermaDefault")
        
        -- Boutons d'ajout
        if stat.key ~= "intelligence" or (playerData.level or 1) >= 20 then
            local addButton = vgui.Create("DButton", statPanel)
            addButton:SetPos(550, 10)
            addButton:SetSize(80, 25)
            addButton:SetText("+1")
            addButton:SetTextColor(colors.text)
            addButton.Paint = function(self, w, h)
                local canAdd = (playerData.statPoints or 0) > 0
                local bgColor = canAdd and colors.success or colors.dark
                draw.RoundedBox(4, 0, 0, w, h, bgColor)
            end
            addButton.DoClick = function()
                if (playerData.statPoints or 0) > 0 then
                    RunConsoleCommand("rpg_addstat", stat.key, "1")
                    UpdatePlayerData()
                end
            end
            
            local add5Button = vgui.Create("DButton", statPanel)
            add5Button:SetPos(640, 10)
            add5Button:SetSize(80, 25)
            add5Button:SetText("+5")
            add5Button:SetTextColor(colors.text)
            add5Button.Paint = function(self, w, h)
                local canAdd = (playerData.statPoints or 0) >= 5
                local bgColor = canAdd and colors.warning or colors.dark
                draw.RoundedBox(4, 0, 0, w, h, bgColor)
            end
            add5Button.DoClick = function()
                if (playerData.statPoints or 0) >= 5 then
                    RunConsoleCommand("rpg_addstat", stat.key, "5")
                    UpdatePlayerData()
                end
            end
        end
    end
end

-- Fonction pour créer le panel des actions
local function CreateActionsPanel(parent)
    local actionsPanel = vgui.Create("DPanel", parent)
    actionsPanel:SetPos(10, 450)
    actionsPanel:SetSize(760, 90)
    actionsPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, colors.secondary)
        
        -- Titre
        draw.SimpleText("ACTIONS", "DermaLarge", w/2, 15, colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Bouton de fermeture
    local closeButton = vgui.Create("DButton", actionsPanel)
    closeButton:SetPos(650, 50)
    closeButton:SetSize(100, 30)
    closeButton:SetText("Fermer")
    closeButton:SetTextColor(colors.text)
    closeButton.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, colors.danger)
    end
    closeButton.DoClick = function()
        rpgFrame:Close()
    end
    
    -- Bouton de rafraîchissement
    local refreshButton = vgui.Create("DButton", actionsPanel)
    refreshButton:SetPos(540, 50)
    refreshButton:SetSize(100, 30)
    refreshButton:SetText("Actualiser")
    refreshButton:SetTextColor(colors.text)
    refreshButton.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, colors.primary)
    end
    refreshButton.DoClick = function()
        UpdatePlayerData()
    end
    
    -- Informations sur les gains XP
    local xpInfoLabel = vgui.Create("DLabel", actionsPanel)
    xpInfoLabel:SetPos(10, 35)
    xpInfoLabel:SetSize(500, 20)
    xpInfoLabel:SetText("💡 Gagnez de l'XP en jouant, courant, tuant des joueurs de niveau supérieur, ou en frappant des props !")
    xpInfoLabel:SetTextColor(colors.light)
    xpInfoLabel:SetFont("DermaDefault")
end

-- Fonction pour mettre à jour les données du joueur
function UpdatePlayerData()
    if not IsValid(LocalPlayer()) then return end
    
    -- Demander les données au serveur
    net.Start("RPG_RequestData")
    net.SendToServer()
end

-- Fonction pour ouvrir/fermer le menu
local function ToggleRPGMenu()
    if rpgMenuOpen then
        if rpgFrame then
            rpgFrame:Close()
        end
        rpgMenuOpen = false
    else
        UpdatePlayerData()
        CreateRPGMenu()
        rpgMenuOpen = true
    end
end

-- Hook pour la touche K
hook.Add("PlayerButtonDown", "RPG_MenuKey", function(ply, button)
    if ply == LocalPlayer() and button == KEY_K then
        ToggleRPGMenu()
    end
end)

-- Réseau pour recevoir les données du serveur
net.Receive("RPG_SendData", function()
    playerData = net.ReadTable()
    
    if rpgMenuOpen and rpgFrame then
        -- Recréer le menu avec les nouvelles données
        CreateRPGMenu()
    end
end)

-- Réseau pour ouvrir le menu depuis le serveur
net.Receive("RPG_OpenMenu", function()
    if not rpgMenuOpen then
        UpdatePlayerData()
        CreateRPGMenu()
        rpgMenuOpen = true
    else
        -- Si déjà ouvert, forcer un rafraîchissement
        UpdatePlayerData()
    end
end)

-- Hook pour fermer le menu quand le joueur meurt
hook.Add("OnEntityCreated", "RPG_CloseMenuOnDeath", function(ent)
    if ent == LocalPlayer() and rpgMenuOpen then
        if rpgFrame then
            rpgFrame:Close()
        end
        rpgMenuOpen = false
    end
end)

print("[RPG System] Menu client initialisé !")
