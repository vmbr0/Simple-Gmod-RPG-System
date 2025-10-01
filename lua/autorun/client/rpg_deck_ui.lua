-- Interface de Personnalisation des Decks
-- Menu pour gérer les decks et assigner les techniques

local DECK_MENU = nil

-- Fonction pour ouvrir le menu de deck
function OpenDeckMenu()
    if not IsValid(LocalPlayer()) then return end
    
    -- Vérifier que c'est un chevalier ou un mage
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character or (character.class ~= "chevalier" and character.class ~= "mage") then
        LocalPlayer():ChatPrint("❌ Seuls les chevaliers et mages peuvent accéder au menu de deck !")
        return
    end
    
    if IsValid(DECK_MENU) then
        DECK_MENU:Close()
    end
    
    DECK_MENU = vgui.Create("DFrame")
    DECK_MENU:SetSize(1200, 800)
    DECK_MENU:Center()
    DECK_MENU:SetTitle("Gestion des Decks")
    DECK_MENU:SetDraggable(true)
    DECK_MENU:ShowCloseButton(true)
    DECK_MENU:MakePopup()
    
    DECK_MENU.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 250))
        draw.RoundedBox(8, 2, 2, w-4, 30, Color(100, 50, 200))
        draw.SimpleText("GESTION DES DECKS", "DermaLarge", w/2, 15, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    CreateDeckInterface()
end

-- Fonction pour créer l'interface de deck
function CreateDeckInterface()
    if not IsValid(DECK_MENU) then return end
    
    local mainPanel = vgui.Create("DPanel", DECK_MENU)
    mainPanel:Dock(FILL)
    mainPanel:DockMargin(10, 40, 10, 10)
    mainPanel.Paint = function() end
    
    -- Panel gauche : Liste des techniques disponibles
    local leftPanel = vgui.Create("DPanel", mainPanel)
    leftPanel:SetWide(400)
    leftPanel:Dock(LEFT)
    leftPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(60, 60, 60, 150))
    end
    
    local leftLabel = vgui.Create("DLabel", leftPanel)
    leftLabel:SetText("Techniques Disponibles")
    leftLabel:SetFont("DermaLarge")
    leftLabel:SetTextColor(Color(255, 255, 255))
    leftLabel:Dock(TOP)
    leftLabel:DockMargin(10, 10, 10, 10)
    leftLabel:SetContentAlignment(5)
    
    local techniquesScroll = vgui.Create("DScrollPanel", leftPanel)
    techniquesScroll:Dock(FILL)
    techniquesScroll:DockMargin(10, 0, 10, 10)
    
    -- Charger les techniques disponibles
    LoadAvailableTechniques(techniquesScroll)
    
    -- Panel droit : Gestion des decks
    local rightPanel = vgui.Create("DPanel", mainPanel)
    rightPanel:Dock(FILL)
    rightPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(60, 60, 60, 150))
    end
    
    local rightLabel = vgui.Create("DLabel", rightPanel)
    rightLabel:SetText("Mes Decks")
    rightLabel:SetFont("DermaLarge")
    rightLabel:SetTextColor(Color(255, 255, 255))
    rightLabel:Dock(TOP)
    rightLabel:DockMargin(10, 10, 10, 10)
    rightLabel:SetContentAlignment(5)
    
    -- Onglets pour les 3 decks
    local deckTabs = vgui.Create("DPropertySheet", rightPanel)
    deckTabs:Dock(FILL)
    deckTabs:DockMargin(10, 0, 10, 10)
    
    for deckIndex = 1, 3 do
        local deckPanel = vgui.Create("DPanel")
        deckPanel.Paint = function() end
        
        deckTabs:AddSheet("Deck " .. deckIndex, deckPanel, "icon16/application_view_tile.png")
        
        CreateDeckPanel(deckPanel, deckIndex)
    end
end

-- Fonction pour charger les techniques disponibles
function LoadAvailableTechniques(parent)
    if not IsValid(parent) then return end
    
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character then return end
    
    local techniques = {}
    
    if character.class == "chevalier" then
        techniques = GetAllAuraTechniques()
    elseif character.class == "mage" then
        techniques = GetAllMagicTechniques()
    end
    
    for name, technique in pairs(techniques) do
        local techniquePanel = vgui.Create("DPanel", parent)
        techniquePanel:Dock(TOP)
        techniquePanel:DockMargin(5, 5, 5, 5)
        techniquePanel:SetHeight(80)
        
        techniquePanel.Paint = function(self, w, h)
            local bgColor = Color(80, 80, 80, 150)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
            
            draw.SimpleText(technique.icon .. " " .. technique.name, "DermaDefault", 10, 10, Color(255, 255, 255))
            draw.SimpleText("Mana: " .. technique.mana_cost, "DermaDefault", 10, 30, Color(200, 200, 200))
            draw.SimpleText("Cooldown: " .. technique.cooldown .. "s", "DermaDefault", 10, 45, Color(200, 200, 200))
            draw.SimpleText(technique.description, "DermaDefault", 10, 60, Color(150, 150, 150))
        end
        
        -- Bouton pour assigner
        local assignBtn = vgui.Create("DButton", techniquePanel)
        assignBtn:SetText("Assigner")
        assignBtn:SetPos(techniquePanel:GetWide() - 80, 25)
        assignBtn:SetSize(70, 30)
        assignBtn.DoClick = function()
            OpenTechniqueAssignment(name, technique)
        end
    end
end

-- Fonction pour créer un panel de deck
function CreateDeckPanel(parent, deckIndex)
    if not IsValid(parent) then return end
    
    -- Nom du deck
    local nameEntry = vgui.Create("DTextEntry", parent)
    nameEntry:SetPos(10, 10)
    nameEntry:SetSize(200, 25)
    nameEntry:SetText("Deck " .. deckIndex)
    nameEntry.OnEnter = function(self)
        -- Renommer le deck
        net.Start("RPG_RenameDeck")
        net.WriteInt(deckIndex, 8)
        net.WriteString(self:GetValue())
        net.SendToServer()
    end
    
    -- Binds A/R/T/V/E
    local bindPanels = {}
    for bindIndex = 1, 5 do
        local bindPanel = vgui.Create("DPanel", parent)
        bindPanel:SetPos(10, 50 + (bindIndex - 1) * 60)
        bindPanel:SetSize(parent:GetWide() - 20, 55)
        
        local bindName = GetDeckBindName(bindIndex)
        
        bindPanel.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(100, 100, 100, 150))
            
            draw.SimpleText("Bind " .. bindName, "DermaDefault", 10, 5, Color(255, 255, 255))
            
            -- Technique assignée
            local technique = GetAssignedTechnique(deckIndex, bindIndex)
            if technique then
                draw.SimpleText(technique.icon .. " " .. technique.name, "DermaDefault", 10, 25, Color(200, 255, 200))
                draw.SimpleText("Mana: " .. technique.mana_cost .. " | CD: " .. technique.cooldown .. "s", "DermaDefault", 10, 40, Color(150, 150, 150))
            else
                draw.SimpleText("Aucune technique", "DermaDefault", 10, 25, Color(150, 150, 150))
            end
        end
        
        -- Bouton pour assigner/retirer
        local actionBtn = vgui.Create("DButton", bindPanel)
        actionBtn:SetPos(bindPanel:GetWide() - 80, 15)
        actionBtn:SetSize(70, 25)
        
        local technique = GetAssignedTechnique(deckIndex, bindIndex)
        if technique then
            actionBtn:SetText("Retirer")
            actionBtn.DoClick = function()
                net.Start("RPG_RemoveTechniqueFromBind")
                net.WriteInt(deckIndex, 8)
                net.WriteInt(bindIndex, 8)
                net.SendToServer()
            end
        else
            actionBtn:SetText("Assigner")
            actionBtn.DoClick = function()
                OpenTechniqueAssignmentForBind(deckIndex, bindIndex)
            end
        end
        
        bindPanels[bindIndex] = bindPanel
    end
    
    -- Bouton pour sélectionner ce deck
    local selectBtn = vgui.Create("DButton", parent)
    selectBtn:SetText("Sélectionner ce Deck")
    selectBtn:SetPos(10, 350)
    selectBtn:SetSize(150, 30)
    selectBtn.DoClick = function()
        net.Start("RPG_SwitchDeck")
        net.WriteInt(deckIndex, 8)
        net.SendToServer()
    end
end

-- Fonction pour ouvrir l'assignation de technique
function OpenTechniqueAssignment(techniqueName, technique)
    if not IsValid(DECK_MENU) then return end
    
    local assignmentFrame = vgui.Create("DFrame")
    assignmentFrame:SetSize(400, 300)
    assignmentFrame:Center()
    assignmentFrame:SetTitle("Assigner " .. technique.name)
    assignmentFrame:SetDraggable(true)
    assignmentFrame:ShowCloseButton(true)
    assignmentFrame:MakePopup()
    
    assignmentFrame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 250))
    end
    
    local infoLabel = vgui.Create("DLabel", assignmentFrame)
    infoLabel:SetText("Choisissez le deck et le bind pour assigner cette technique :")
    infoLabel:SetPos(20, 40)
    infoLabel:SetSize(360, 20)
    infoLabel:SetTextColor(Color(255, 255, 255))
    
    local y = 70
    for deckIndex = 1, 3 do
        local deckLabel = vgui.Create("DLabel", assignmentFrame)
        deckLabel:SetText("Deck " .. deckIndex .. ":")
        deckLabel:SetPos(20, y)
        deckLabel:SetSize(100, 20)
        deckLabel:SetTextColor(Color(255, 255, 255))
        
        for bindIndex = 1, 5 do
            local bindName = GetDeckBindName(bindIndex)
            local bindBtn = vgui.Create("DButton", assignmentFrame)
            bindBtn:SetText(bindName)
            bindBtn:SetPos(120 + (bindIndex - 1) * 50, y)
            bindBtn:SetSize(40, 25)
            bindBtn.DoClick = function()
                net.Start("RPG_AssignTechniqueToBind")
                net.WriteInt(deckIndex, 8)
                net.WriteInt(bindIndex, 8)
                net.WriteString(techniqueName)
                net.WriteString(character.class == "chevalier" and "aura" or "magic")
                net.SendToServer()
                assignmentFrame:Close()
            end
        end
        
        y = y + 35
    end
end

-- Fonction pour ouvrir l'assignation pour un bind spécifique
function OpenTechniqueAssignmentForBind(deckIndex, bindIndex)
    if not IsValid(DECK_MENU) then return end
    
    local assignmentFrame = vgui.Create("DFrame")
    assignmentFrame:SetSize(500, 400)
    assignmentFrame:Center()
    assignmentFrame:SetTitle("Assigner une technique au bind " .. GetDeckBindName(bindIndex))
    assignmentFrame:SetDraggable(true)
    assignmentFrame:ShowCloseButton(true)
    assignmentFrame:MakePopup()
    
    assignmentFrame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 250))
    end
    
    local scrollPanel = vgui.Create("DScrollPanel", assignmentFrame)
    scrollPanel:SetPos(10, 40)
    scrollPanel:SetSize(480, 350)
    
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character then return end
    
    local techniques = {}
    if character.class == "chevalier" then
        techniques = GetAllAuraTechniques()
    elseif character.class == "mage" then
        techniques = GetAllMagicTechniques()
    end
    
    local y = 10
    for name, technique in pairs(techniques) do
        local techniquePanel = vgui.Create("DPanel", scrollPanel)
        techniquePanel:SetPos(10, y)
        techniquePanel:SetSize(460, 60)
        
        techniquePanel.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(80, 80, 80, 150))
            
            draw.SimpleText(technique.icon .. " " .. technique.name, "DermaDefault", 10, 10, Color(255, 255, 255))
            draw.SimpleText("Mana: " .. technique.mana_cost .. " | CD: " .. technique.cooldown .. "s", "DermaDefault", 10, 30, Color(200, 200, 200))
            draw.SimpleText(technique.description, "DermaDefault", 10, 45, Color(150, 150, 150))
        end
        
        local assignBtn = vgui.Create("DButton", techniquePanel)
        assignBtn:SetText("Assigner")
        assignBtn:SetPos(techniquePanel:GetWide() - 80, 15)
        assignBtn:SetSize(70, 30)
        assignBtn.DoClick = function()
            net.Start("RPG_AssignTechniqueToBind")
            net.WriteInt(deckIndex, 8)
            net.WriteInt(bindIndex, 8)
            net.WriteString(name)
            net.WriteString(character.class == "chevalier" and "aura" or "magic")
            net.SendToServer()
            assignmentFrame:Close()
        end
        
        y = y + 70
    end
end

-- Fonctions utilitaires (simulées côté client)
function GetAssignedTechnique(deckIndex, bindIndex)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return nil
end

-- Networking
net.Receive("RPG_DeckData", function()
    local deckData = net.ReadTable()
    
    -- Mettre à jour les données locales
    LocalPlayer().DeckData = deckData
    
    -- Rafraîchir le menu si ouvert
    if IsValid(DECK_MENU) then
        DECK_MENU:Close()
        timer.Simple(0.1, function()
            OpenDeckMenu()
        end)
    end
end)

net.Receive("RPG_TechniqueAssigned", function()
    local success = net.ReadBool()
    local techniqueName = net.ReadString()
    
    if success then
        LocalPlayer():ChatPrint("✅ Technique '" .. techniqueName .. "' assignée !")
    else
        LocalPlayer():ChatPrint("❌ Impossible d'assigner cette technique !")
    end
end)

-- Commande pour ouvrir le menu
concommand.Add("deck_menu", function()
    OpenDeckMenu()
end)

-- Hook pour la touche (par exemple F2)
hook.Add("PlayerBindPress", "Deck_OpenMenu", function(ply, bind, pressed)
    if not pressed then return end
    
    if bind == "+use" then -- F2 par défaut
        if ply == LocalPlayer() then
            OpenDeckMenu()
            return true
        end
    end
end)

print("[RPG Deck UI] Interface de personnalisation des decks chargée !")
