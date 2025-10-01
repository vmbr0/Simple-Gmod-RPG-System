-- Magic System - Interface Utilisateur
-- Interface pour l'arbre de compétences magiques

-- Variables du menu
local magicMenuOpen = false
local magicFrame = nil
local playerMagicData = {}
local currentElement = "FIRE"
local currentCircle = 1

-- Couleurs du thème magique
local magicColors = {
    primary = Color(100, 50, 200),
    secondary = Color(50, 25, 100),
    fire = Color(255, 100, 100),
    water = Color(100, 150, 255),
    earth = Color(139, 69, 19),
    air = Color(200, 200, 255),
    ice = Color(150, 200, 255),
    lightning = Color(255, 255, 100),
    dark = Color(20, 20, 40),
    light = Color(240, 240, 255),
    text = Color(255, 255, 255),
    mana = Color(100, 150, 255),
    skill = Color(255, 200, 100)
}

-- Fonction pour créer le menu principal
local function CreateMagicMenu()
    if magicFrame then
        magicFrame:Remove()
    end
    
    -- Frame principal
    magicFrame = vgui.Create("DFrame")
    magicFrame:SetSize(1000, 700)
    magicFrame:Center()
    magicFrame:SetTitle("")
    magicFrame:SetDraggable(true)
    magicFrame:ShowCloseButton(true)
    magicFrame:MakePopup()
    magicFrame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, magicColors.dark)
        draw.RoundedBox(8, 2, 2, w-4, 40, magicColors.primary)
        
        -- Titre
        draw.SimpleText("ARBRE DE COMPÉTENCES MAGIQUES", "DermaLarge", w/2, 20, magicColors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Panel de contenu
    local contentPanel = vgui.Create("DPanel", magicFrame)
    contentPanel:SetPos(10, 50)
    contentPanel:SetSize(980, 640)
    contentPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(30, 30, 60, 200))
    end
    
    -- Créer les sections
    CreateElementSelector(contentPanel)
    CreateCircleSelector(contentPanel)
    CreateSpellTree(contentPanel)
    CreatePlayerInfo(contentPanel)
    CreateSpellInfo(contentPanel)
end

-- Fonction pour créer le sélecteur d'éléments
local function CreateElementSelector(parent)
    local elementPanel = vgui.Create("DPanel", parent)
    elementPanel:SetPos(10, 10)
    elementPanel:SetSize(960, 60)
    elementPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, magicColors.secondary)
    end
    
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    local elementNames = {"🔥 Feu", "🌊 Eau", "⛰️ Pierre", "🌪️ Vent", "❄️ Glace", "⚡ Foudre"}
    
    for i, element in ipairs(elements) do
        local btn = vgui.Create("DButton", elementPanel)
        btn:SetPos(10 + (i-1) * 150, 10)
        btn:SetSize(140, 40)
        btn:SetText(elementNames[i])
        btn:SetTextColor(magicColors.text)
        
        local isSelected = currentElement == element
        local btnColor = isSelected and magicColors.primary or magicColors.dark
        
        btn.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, btnColor)
            if isSelected then
                draw.RoundedBox(4, 2, 2, w-4, h-4, Color(255, 255, 255, 50))
            end
        end
        
        btn.DoClick = function()
            currentElement = element
            CreateMagicMenu() -- Recréer le menu
        end
    end
end

-- Fonction pour créer le sélecteur de cercles
local function CreateCircleSelector(parent)
    local circlePanel = vgui.Create("DPanel", parent)
    circlePanel:SetPos(10, 80)
    circlePanel:SetSize(960, 50)
    circlePanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, magicColors.secondary)
    end
    
    for circle = 1, 7 do
        local btn = vgui.Create("DButton", circlePanel)
        btn:SetPos(10 + (circle-1) * 130, 5)
        btn:SetSize(120, 40)
        btn:SetText("Cercle " .. circle)
        btn:SetTextColor(magicColors.text)
        
        local isSelected = currentCircle == circle
        local btnColor = isSelected and magicColors.primary or magicColors.dark
        
        btn.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, btnColor)
            if isSelected then
                draw.RoundedBox(4, 2, 2, w-4, h-4, Color(255, 255, 255, 50))
            end
        end
        
        btn.DoClick = function()
            currentCircle = circle
            CreateMagicMenu() -- Recréer le menu
        end
    end
end

-- Fonction pour créer l'arbre de sorts
local function CreateSpellTree(parent)
    local treePanel = vgui.Create("DPanel", parent)
    treePanel:SetPos(10, 140)
    treePanel:SetSize(600, 400)
    treePanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, magicColors.secondary)
        
        -- Titre
        local elementInfo = GetElementInfo(currentElement)
        draw.SimpleText(elementInfo.name .. " - Cercle " .. currentCircle, "DermaLarge", w/2, 20, magicColors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Obtenir les sorts du cercle actuel
    local spells = MAGIC_SPELLS[currentElement] and MAGIC_SPELLS[currentElement][currentCircle] or {}
    
    for i, spell in ipairs(spells) do
        local spellPanel = vgui.Create("DPanel", treePanel)
        spellPanel:SetPos(20, 50 + (i-1) * 80)
        spellPanel:SetSize(560, 70)
        
        local isLearned = playerMagicData.spells and 
                         playerMagicData.spells[currentElement] and 
                         playerMagicData.spells[currentElement][currentCircle] and 
                         playerMagicData.spells[currentElement][currentCircle][i]
        
        local panelColor = isLearned and Color(50, 100, 50, 200) or magicColors.dark
        
        spellPanel.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, panelColor)
            
            -- Bordure si appris
            if isLearned then
                draw.RoundedBox(4, 2, 2, w-4, h-4, Color(100, 200, 100, 100))
            end
        end
        
        -- Nom du sort
        local nameLabel = vgui.Create("DLabel", spellPanel)
        nameLabel:SetPos(10, 5)
        nameLabel:SetSize(300, 20)
        nameLabel:SetText(spell.name)
        nameLabel:SetTextColor(magicColors.text)
        nameLabel:SetFont("DermaDefault")
        
        -- Description
        local descLabel = vgui.Create("DLabel", spellPanel)
        descLabel:SetPos(10, 25)
        descLabel:SetSize(400, 20)
        descLabel:SetText(spell.description)
        descLabel:SetTextColor(magicColors.light)
        descLabel:SetFont("DermaDefault")
        
        -- Coût en mana
        local manaLabel = vgui.Create("DLabel", spellPanel)
        manaLabel:SetPos(10, 45)
        manaLabel:SetSize(200, 20)
        manaLabel:SetText("Mana: " .. spell.mana_cost)
        manaLabel:SetTextColor(magicColors.mana)
        manaLabel:SetFont("DermaDefault")
        
        -- Bouton d'apprentissage
        if not isLearned then
            local learnBtn = vgui.Create("DButton", spellPanel)
            learnBtn:SetPos(450, 20)
            learnBtn:SetSize(100, 30)
            learnBtn:SetText("Apprendre")
            learnBtn:SetTextColor(magicColors.text)
            learnBtn.Paint = function(self, w, h)
                local canLearn = (playerMagicData.skillPoints or 0) > 0
                local btnColor = canLearn and magicColors.skill or magicColors.dark
                draw.RoundedBox(4, 0, 0, w, h, btnColor)
            end
            learnBtn.DoClick = function()
                if (playerMagicData.skillPoints or 0) > 0 then
                    RunConsoleCommand("magic_learn_spell", currentElement, currentCircle, i)
                    UpdateMagicData()
                else
                    LocalPlayer():ChatPrint("❌ Points de compétence insuffisants !")
                end
            end
        else
            local learnedLabel = vgui.Create("DLabel", spellPanel)
            learnedLabel:SetPos(450, 25)
            learnedLabel:SetSize(100, 20)
            learnedLabel:SetText("✅ Appris")
            learnedLabel:SetTextColor(Color(100, 255, 100))
            learnedLabel:SetFont("DermaDefault")
        end
    end
end

-- Fonction pour créer les informations du joueur
local function CreatePlayerInfo(parent)
    local infoPanel = vgui.Create("DPanel", parent)
    infoPanel:SetPos(620, 140)
    infoPanel:SetSize(350, 200)
    infoPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, magicColors.secondary)
        
        -- Titre
        draw.SimpleText("INFORMATIONS", "DermaLarge", w/2, 15, magicColors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Mana
    local manaLabel = vgui.Create("DLabel", infoPanel)
    manaLabel:SetPos(20, 40)
    manaLabel:SetSize(300, 20)
    manaLabel:SetText("Mana: " .. (playerMagicData.mana or 0) .. " / " .. (playerMagicData.maxMana or 100))
    manaLabel:SetTextColor(magicColors.mana)
    manaLabel:SetFont("DermaDefault")
    
    -- Barre de mana
    local manaBar = vgui.Create("DPanel", infoPanel)
    manaBar:SetPos(20, 60)
    manaBar:SetSize(300, 20)
    manaBar.Paint = function(self, w, h)
        local manaPercent = (playerMagicData.mana or 0) / (playerMagicData.maxMana or 100)
        draw.RoundedBox(2, 0, 0, w, h, Color(0, 0, 0, 150))
        draw.RoundedBox(2, 0, 0, w * manaPercent, h, magicColors.mana)
    end
    
    -- Points de compétence
    local skillLabel = vgui.Create("DLabel", infoPanel)
    skillLabel:SetPos(20, 90)
    skillLabel:SetSize(300, 20)
    skillLabel:SetText("Points de compétence: " .. (playerMagicData.skillPoints or 0))
    skillLabel:SetTextColor(magicColors.skill)
    skillLabel:SetFont("DermaDefault")
    
    -- Niveau actuel
    local levelLabel = vgui.Create("DLabel", infoPanel)
    levelLabel:SetPos(20, 110)
    levelLabel:SetSize(300, 20)
    levelLabel:SetText("Niveau: " .. (playerMagicData.level or 1))
    levelLabel:SetTextColor(magicColors.text)
    levelLabel:SetFont("DermaDefault")
    
    -- Bouton de fermeture
    local closeBtn = vgui.Create("DButton", infoPanel)
    closeBtn:SetPos(20, 140)
    closeBtn:SetSize(100, 30)
    closeBtn:SetText("Fermer")
    closeBtn:SetTextColor(magicColors.text)
    closeBtn.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(200, 50, 50))
    end
    closeBtn.DoClick = function()
        magicFrame:Close()
    end
    
    -- Bouton de rafraîchissement
    local refreshBtn = vgui.Create("DButton", infoPanel)
    refreshBtn:SetPos(130, 140)
    refreshBtn:SetSize(100, 30)
    refreshBtn:SetText("Actualiser")
    refreshBtn:SetTextColor(magicColors.text)
    refreshBtn.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, magicColors.primary)
    end
    refreshBtn.DoClick = function()
        UpdateMagicData()
    end
end

-- Fonction pour créer les informations sur les sorts
local function CreateSpellInfo(parent)
    local spellInfoPanel = vgui.Create("DPanel", parent)
    spellInfoPanel:SetPos(620, 350)
    spellInfoPanel:SetSize(350, 280)
    spellInfoPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, magicColors.secondary)
        
        -- Titre
        draw.SimpleText("INFORMATIONS SORT", "DermaLarge", w/2, 15, magicColors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Informations sur le cercle actuel
    local circleInfo = GetCircleInfo(currentCircle)
    if circleInfo then
        local levelReqLabel = vgui.Create("DLabel", spellInfoPanel)
        levelReqLabel:SetPos(20, 40)
        levelReqLabel:SetSize(300, 20)
        levelReqLabel:SetText("Niveau requis: " .. circleInfo.level_required)
        levelReqLabel:SetTextColor(magicColors.text)
        levelReqLabel:SetFont("DermaDefault")
        
        local manaMultLabel = vgui.Create("DLabel", spellInfoPanel)
        manaMultLabel:SetPos(20, 60)
        manaMultLabel:SetSize(300, 20)
        manaMultLabel:SetText("Multiplicateur mana: x" .. circleInfo.mana_multiplier)
        manaMultLabel:SetTextColor(magicColors.mana)
        manaMultLabel:SetFont("DermaDefault")
        
        local powerMultLabel = vgui.Create("DLabel", spellInfoPanel)
        powerMultLabel:SetPos(20, 80)
        powerMultLabel:SetSize(300, 20)
        powerMultLabel:SetText("Multiplicateur puissance: x" .. circleInfo.power_multiplier)
        powerMultLabel:SetTextColor(magicColors.skill)
        powerMultLabel:SetFont("DermaDefault")
    end
    
    -- Informations sur l'élément
    local elementInfo = GetElementInfo(currentElement)
    if elementInfo then
        local elementLabel = vgui.Create("DLabel", spellInfoPanel)
        elementLabel:SetPos(20, 110)
        elementLabel:SetSize(300, 20)
        elementLabel:SetText("Élément: " .. elementInfo.name)
        elementLabel:SetTextColor(elementInfo.color)
        elementLabel:SetFont("DermaDefault")
        
        local descLabel = vgui.Create("DLabel", spellInfoPanel)
        descLabel:SetPos(20, 130)
        descLabel:SetSize(300, 40)
        descLabel:SetText(elementInfo.description)
        descLabel:SetTextColor(magicColors.light)
        descLabel:SetFont("DermaDefault")
        descLabel:SetWrap(true)
    end
    
    -- Instructions
    local helpLabel = vgui.Create("DLabel", spellInfoPanel)
    helpLabel:SetPos(20, 180)
    helpLabel:SetSize(300, 80)
    helpLabel:SetText("💡 Utilisez les points de compétence pour apprendre de nouveaux sorts. Chaque sort a un coût en mana et des effets uniques.")
    helpLabel:SetTextColor(magicColors.light)
    helpLabel:SetFont("DermaDefault")
    helpLabel:SetWrap(true)
end

-- Fonction pour mettre à jour les données magiques
function UpdateMagicData()
    if not IsValid(LocalPlayer()) then return end
    
    -- Demander les données au serveur
    net.Start("Magic_RequestData")
    net.SendToServer()
end

-- Fonction pour ouvrir/fermer le menu
local function ToggleMagicMenu()
    if magicMenuOpen then
        if magicFrame then
            magicFrame:Close()
        end
        magicMenuOpen = false
    else
        UpdateMagicData()
        CreateMagicMenu()
        magicMenuOpen = true
    end
end

-- Hook pour la touche M
hook.Add("PlayerButtonDown", "Magic_MenuKey", function(ply, button)
    if ply == LocalPlayer() and button == KEY_M then
        ToggleMagicMenu()
    end
end)

-- Réseau pour recevoir les données du serveur
net.Receive("Magic_SendData", function()
    playerMagicData = net.ReadTable()
    
    if magicMenuOpen and magicFrame then
        -- Recréer le menu avec les nouvelles données
        CreateMagicMenu()
    end
end)

-- Hook pour fermer le menu quand le joueur meurt
hook.Add("OnEntityCreated", "Magic_CloseMenuOnDeath", function(ent)
    if ent == LocalPlayer() and magicMenuOpen then
        if magicFrame then
            magicFrame:Close()
        end
        magicMenuOpen = false
    end
end)

print("[Magic System] Interface utilisateur initialisée !")
