-- Interface de Création de Personnage
-- Menu pour créer et gérer les personnages

local CHARACTER_MENU = nil

-- Modèles disponibles
local PLAYER_MODELS = {
    ["Homme"] = {
        "models/player/group01/male_01.mdl",
        "models/player/group01/male_02.mdl",
        "models/player/group01/male_03.mdl",
        "models/player/group01/male_04.mdl",
        "models/player/group01/male_05.mdl",
        "models/player/group01/male_06.mdl",
        "models/player/group01/male_07.mdl",
        "models/player/group01/male_08.mdl",
        "models/player/group01/male_09.mdl"
    },
    ["Femme"] = {
        "models/player/group01/female_01.mdl",
        "models/player/group01/female_02.mdl",
        "models/player/group01/female_03.mdl",
        "models/player/group01/female_04.mdl",
        "models/player/group01/female_05.mdl",
        "models/player/group01/female_06.mdl"
    }
}

-- Fonction pour ouvrir le menu de sélection de personnage
function OpenCharacterSelectionMenu()
    if IsValid(CHARACTER_MENU) then
        CHARACTER_MENU:Close()
    end
    
    CHARACTER_MENU = vgui.Create("DFrame")
    CHARACTER_MENU:SetSize(800, 600)
    CHARACTER_MENU:Center()
    CHARACTER_MENU:SetTitle("Sélection de Personnage")
    CHARACTER_MENU:SetDraggable(true)
    CHARACTER_MENU:ShowCloseButton(false)
    CHARACTER_MENU:MakePopup()
    
    CHARACTER_MENU.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 250))
        draw.RoundedBox(8, 2, 2, w-4, 30, Color(100, 50, 200))
        draw.SimpleText("SÉLECTION DE PERSONNAGE", "DermaLarge", w/2, 15, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Demander les données des personnages
    net.Start("RPG_RequestCharacterData")
    net.SendToServer()
end

-- Fonction pour créer l'interface de sélection de slot
function CreateCharacterSlotInterface(characters)
    if not IsValid(CHARACTER_MENU) then return end
    
    local scrollPanel = vgui.Create("DScrollPanel", CHARACTER_MENU)
    scrollPanel:Dock(FILL)
    scrollPanel:DockMargin(10, 40, 10, 10)
    
    for slot = 1, 3 do
        local character = characters[slot]
        local slotPanel = vgui.Create("DPanel", scrollPanel)
        slotPanel:Dock(TOP)
        slotPanel:DockMargin(5, 5, 5, 5)
        slotPanel:SetHeight(120)
        
        slotPanel.Paint = function(self, w, h)
            local isEmpty = not character or character.name == ""
            local bgColor = isEmpty and Color(60, 60, 60, 150) or Color(80, 120, 80, 150)
            draw.RoundedBox(8, 0, 0, w, h, bgColor)
            
            if isEmpty then
                draw.SimpleText("SLOT " .. slot .. " - VIDE", "DermaLarge", w/2, h/2, Color(150, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("SLOT " .. slot, "DermaDefault", 10, 10, Color(255, 255, 255))
                draw.SimpleText(character.name, "DermaLarge", 10, 30, Color(255, 255, 255))
                
                local classInfo = GetClassInfo(character.class)
                if classInfo then
                    draw.SimpleText(classInfo.icon .. " " .. classInfo.name, "DermaDefault", 10, 55, classInfo.color)
                end
                
                draw.SimpleText("Niveau " .. (character.level or 1), "DermaDefault", 10, 75, Color(200, 200, 200))
                draw.SimpleText("Dernière connexion: " .. os.date("%d/%m/%Y", character.last_played or os.time()), "DermaDefault", 10, 95, Color(150, 150, 150))
            end
        end
        
        -- Boutons
        if not character or character.name == "" then
            -- Bouton créer
            local createBtn = vgui.Create("DButton", slotPanel)
            createBtn:SetText("Créer Personnage")
            createBtn:SetPos(slotPanel:GetWide() - 150, 20)
            createBtn:SetSize(140, 30)
            createBtn.DoClick = function()
                OpenCharacterCreationMenu(slot)
            end
        else
            -- Bouton jouer
            local playBtn = vgui.Create("DButton", slotPanel)
            playBtn:SetText("Jouer")
            playBtn:SetPos(slotPanel:GetWide() - 150, 20)
            playBtn:SetSize(65, 30)
            playBtn.DoClick = function()
                net.Start("RPG_LoadCharacter")
                net.WriteInt(slot, 8)
                net.SendToServer()
                CHARACTER_MENU:Close()
            end
            
            -- Bouton supprimer
            local deleteBtn = vgui.Create("DButton", slotPanel)
            deleteBtn:SetText("Supprimer")
            deleteBtn:SetPos(slotPanel:GetWide() - 80, 20)
            deleteBtn:SetSize(70, 30)
            deleteBtn.DoClick = function()
                Derma_Query("Êtes-vous sûr de vouloir supprimer ce personnage ?", "Confirmation", "Oui", function()
                    net.Start("RPG_DeleteCharacter")
                    net.WriteInt(slot, 8)
                    net.SendToServer()
                    timer.Simple(0.1, function()
                        OpenCharacterSelectionMenu()
                    end)
                end, "Non")
            end
        end
    end
end

-- Fonction pour ouvrir le menu de création
function OpenCharacterCreationMenu(slot)
    if IsValid(CHARACTER_MENU) then
        CHARACTER_MENU:Close()
    end
    
    CHARACTER_MENU = vgui.Create("DFrame")
    CHARACTER_MENU:SetSize(900, 700)
    CHARACTER_MENU:Center()
    CHARACTER_MENU:SetTitle("Création de Personnage - Slot " .. slot)
    CHARACTER_MENU:SetDraggable(true)
    CHARACTER_MENU:ShowCloseButton(true)
    CHARACTER_MENU:MakePopup()
    
    CHARACTER_MENU.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 250))
        draw.RoundedBox(8, 2, 2, w-4, 30, Color(100, 50, 200))
        draw.SimpleText("CRÉATION DE PERSONNAGE", "DermaLarge", w/2, 15, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    CreateCharacterCreationInterface(slot)
end

-- Fonction pour créer l'interface de création
function CreateCharacterCreationInterface(slot)
    if not IsValid(CHARACTER_MENU) then return end
    
    local characterData = {
        name = "",
        class = "chevalier",
        race = "humain",
        appearance = {
            model = PLAYER_MODELS["Homme"][1],
            skin = 0,
            scale = 1.0
        }
    }
    
    local mainPanel = vgui.Create("DPanel", CHARACTER_MENU)
    mainPanel:Dock(FILL)
    mainPanel:DockMargin(10, 40, 10, 50)
    mainPanel.Paint = function() end
    
    -- Nom du personnage
    local nameLabel = vgui.Create("DLabel", mainPanel)
    nameLabel:SetText("Nom du personnage:")
    nameLabel:SetPos(20, 20)
    nameLabel:SizeToContents()
    
    local nameEntry = vgui.Create("DTextEntry", mainPanel)
    nameEntry:SetPos(20, 45)
    nameEntry:SetSize(200, 25)
    nameEntry.OnEnter = function(self)
        characterData.name = self:GetValue()
    end
    
    -- Classe
    local classLabel = vgui.Create("DLabel", mainPanel)
    classLabel:SetText("Classe:")
    classLabel:SetPos(20, 85)
    classLabel:SizeToContents()
    
    local classCombo = vgui.Create("DComboBox", mainPanel)
    classCombo:SetPos(20, 110)
    classCombo:SetSize(200, 25)
    
    for className, classInfo in pairs(GetAllClasses()) do
        classCombo:AddChoice(classInfo.icon .. " " .. classInfo.name, className)
    end
    classCombo:ChooseOptionID(1)
    
    classCombo.OnSelect = function(self, index, value, data)
        characterData.class = data
        UpdateClassDescription(data)
    end
    
    -- Description de la classe
    local classDesc = vgui.Create("DLabel", mainPanel)
    classDesc:SetPos(20, 145)
    classDesc:SetSize(400, 60)
    classDesc:SetWrap(true)
    
    function UpdateClassDescription(className)
        local classInfo = GetClassInfo(className)
        if classInfo then
            classDesc:SetText(classInfo.description)
            classDesc:SetTextColor(classInfo.color)
        end
    end
    UpdateClassDescription("chevalier")
    
    -- Race
    local raceLabel = vgui.Create("DLabel", mainPanel)
    raceLabel:SetText("Race:")
    raceLabel:SetPos(20, 220)
    raceLabel:SizeToContents()
    
    local raceCombo = vgui.Create("DComboBox", mainPanel)
    raceCombo:SetPos(20, 245)
    raceCombo:SetSize(200, 25)
    
    for raceName, raceInfo in pairs(GetAllRaces()) do
        raceCombo:AddChoice(raceInfo.icon .. " " .. raceInfo.name, raceName)
    end
    raceCombo:ChooseOptionID(1)
    
    raceCombo.OnSelect = function(self, index, value, data)
        characterData.race = data
    end
    
    -- Apparence
    local appearanceLabel = vgui.Create("DLabel", mainPanel)
    appearanceLabel:SetText("Apparence:")
    appearanceLabel:SetPos(450, 20)
    appearanceLabel:SizeToContents()
    
    -- Genre
    local genderCombo = vgui.Create("DComboBox", mainPanel)
    genderCombo:SetPos(450, 45)
    genderCombo:SetSize(150, 25)
    genderCombo:AddChoice("Homme", "Homme")
    genderCombo:AddChoice("Femme", "Femme")
    genderCombo:ChooseOptionID(1)
    
    -- Modèle
    local modelCombo = vgui.Create("DComboBox", mainPanel)
    modelCombo:SetPos(450, 80)
    modelCombo:SetSize(300, 25)
    
    local function UpdateModelList(gender)
        modelCombo:Clear()
        if PLAYER_MODELS[gender] then
            for i, model in ipairs(PLAYER_MODELS[gender]) do
                local modelName = "Modèle " .. i
                modelCombo:AddChoice(modelName, model)
            end
            modelCombo:ChooseOptionID(1)
            characterData.appearance.model = PLAYER_MODELS[gender][1]
        end
    end
    
    genderCombo.OnSelect = function(self, index, value, data)
        UpdateModelList(data)
    end
    UpdateModelList("Homme")
    
    modelCombo.OnSelect = function(self, index, value, data)
        characterData.appearance.model = data
    end
    
    -- Taille
    local scaleLabel = vgui.Create("DLabel", mainPanel)
    scaleLabel:SetText("Taille:")
    scaleLabel:SetPos(450, 120)
    scaleLabel:SizeToContents()
    
    local scaleSlider = vgui.Create("DNumSlider", mainPanel)
    scaleSlider:SetPos(450, 140)
    scaleSlider:SetSize(200, 25)
    scaleSlider:SetMin(0.7)
    scaleSlider:SetMax(1.3)
    scaleSlider:SetDecimals(1)
    scaleSlider:SetValue(1.0)
    scaleSlider.OnValueChanged = function(self, value)
        characterData.appearance.scale = value
    end
    
    -- Boutons
    local createBtn = vgui.Create("DButton", CHARACTER_MENU)
    createBtn:SetText("Créer Personnage")
    createBtn:SetPos(CHARACTER_MENU:GetWide() - 200, CHARACTER_MENU:GetTall() - 40)
    createBtn:SetSize(90, 30)
    createBtn.DoClick = function()
        if characterData.name == "" then
            Derma_Message("Veuillez entrer un nom pour votre personnage !", "Erreur", "OK")
            return
        end
        
        characterData.name = nameEntry:GetValue()
        
        net.Start("RPG_CreateCharacter")
        net.WriteInt(slot, 8)
        net.WriteTable(characterData)
        net.SendToServer()
        
        CHARACTER_MENU:Close()
    end
    
    local cancelBtn = vgui.Create("DButton", CHARACTER_MENU)
    cancelBtn:SetText("Annuler")
    cancelBtn:SetPos(CHARACTER_MENU:GetWide() - 100, CHARACTER_MENU:GetTall() - 40)
    cancelBtn:SetSize(90, 30)
    cancelBtn.DoClick = function()
        OpenCharacterSelectionMenu()
    end
end

-- Networking
net.Receive("RPG_CharacterData", function()
    local characters = net.ReadTable()
    CreateCharacterSlotInterface(characters)
end)

net.Receive("RPG_CharacterCreated", function()
    local success = net.ReadBool()
    if success then
        Derma_Message("Personnage créé avec succès !", "Succès", "OK")
        timer.Simple(0.5, function()
            OpenCharacterSelectionMenu()
        end)
    else
        Derma_Message("Erreur lors de la création du personnage !", "Erreur", "OK")
    end
end)

-- Ouverture du menu sur ordre du serveur
net.Receive("RPG_OpenCharacterMenu", function()
    OpenCharacterSelectionMenu()
end)
