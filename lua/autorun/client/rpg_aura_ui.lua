-- Interface d'Arbre de Compétences d'Aura
-- Menu pour gérer les techniques d'Aura des chevaliers

local AURA_MENU = nil

-- Fonction pour ouvrir le menu d'Aura
function OpenAuraMenu()
    if not IsValid(LocalPlayer()) then return end
    
    -- Vérifier que c'est un chevalier
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        LocalPlayer():ChatPrint("❌ Seuls les chevaliers peuvent accéder au menu d'Aura !")
        return
    end
    
    if IsValid(AURA_MENU) then
        AURA_MENU:Close()
    end
    
    AURA_MENU = vgui.Create("DFrame")
    AURA_MENU:SetSize(1000, 700)
    AURA_MENU:Center()
    AURA_MENU:SetTitle("Arbre de Compétences d'Aura")
    AURA_MENU:SetDraggable(true)
    AURA_MENU:ShowCloseButton(true)
    AURA_MENU:MakePopup()
    
    AURA_MENU.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 250))
        draw.RoundedBox(8, 2, 2, w-4, 30, Color(100, 50, 200))
        draw.SimpleText("ARBRE DE COMPÉTENCES D'AURA", "DermaLarge", w/2, 15, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    CreateAuraSkillTree()
end

-- Fonction pour créer l'arbre de compétences
function CreateAuraSkillTree()
    if not IsValid(AURA_MENU) then return end
    
    -- Panel principal avec onglets
    local mainPanel = vgui.Create("DPanel", AURA_MENU)
    mainPanel:Dock(FILL)
    mainPanel:DockMargin(10, 40, 10, 10)
    mainPanel.Paint = function() end
    
    -- Onglets pour les voies
    local tabPanel = vgui.Create("DPropertySheet", mainPanel)
    tabPanel:Dock(FILL)
    
    -- Onglet Techniques Communes
    local commonPanel = vgui.Create("DPanel")
    commonPanel.Paint = function() end
    tabPanel:AddSheet("🌐 Communes", commonPanel, "icon16/world.png")
    CreateCommonTechniquesPanel(commonPanel)
    
    -- Onglet Bastion
    local bastionPanel = vgui.Create("DPanel")
    bastionPanel.Paint = function() end
    tabPanel:AddSheet("🛡️ Bastion", bastionPanel, "icon16/shield.png")
    CreatePathTechniquesPanel(bastionPanel, "bastion")
    
    -- Onglet Destructeur
    local destructeurPanel = vgui.Create("DPanel")
    destructeurPanel.Paint = function() end
    tabPanel:AddSheet("⚔️ Destructeur", destructeurPanel, "icon16/sword.png")
    CreatePathTechniquesPanel(destructeurPanel, "destructeur")
    
    -- Onglet Célère
    local celerePanel = vgui.Create("DPanel")
    celerePanel.Paint = function() end
    tabPanel:AddSheet("⚡ Célère", celerePanel, "icon16/lightning.png")
    CreatePathTechniquesPanel(celerePanel, "celere")
    
    -- Panel d'informations
    local infoPanel = vgui.Create("DPanel", AURA_MENU)
    infoPanel:SetPos(10, AURA_MENU:GetTall() - 100)
    infoPanel:SetSize(300, 90)
    infoPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(0, 0, 0, 150))
        draw.SimpleText("Points d'Aura: " .. (LocalPlayer().AuraPoints or 0), "DermaDefault", 10, 10, Color(255, 255, 255))
        draw.SimpleText("Sceau Actuel: " .. (LocalPlayer().CurrentSeal or 1), "DermaDefault", 10, 30, Color(255, 255, 255))
        draw.SimpleText("Voie: " .. (LocalPlayer().SelectedPath or "Aucune"), "DermaDefault", 10, 50, Color(255, 255, 255))
        draw.SimpleText("Aura: " .. (LocalPlayer().ActiveAura and "Activée" or "Désactivée"), "DermaDefault", 10, 70, Color(255, 255, 255))
    end
    
    -- Bouton activer/désactiver Aura
    local auraToggleBtn = vgui.Create("DButton", AURA_MENU)
    auraToggleBtn:SetText("Activer Aura")
    auraToggleBtn:SetPos(AURA_MENU:GetWide() - 120, AURA_MENU:GetTall() - 40)
    auraToggleBtn:SetSize(110, 30)
    auraToggleBtn.DoClick = function()
        net.Start("RPG_ToggleAura")
        net.SendToServer()
    end
end

-- Fonction pour créer le panel des techniques communes
function CreateCommonTechniquesPanel(parent)
    local scrollPanel = vgui.Create("DScrollPanel", parent)
    scrollPanel:Dock(FILL)
    
    local y = 10
    for techniqueName, technique in pairs(GetAllCommonTechniques()) do
        local techniquePanel = vgui.Create("DPanel", scrollPanel)
        techniquePanel:SetPos(10, y)
        techniquePanel:SetSize(950, 60)
        techniquePanel.Paint = function(self, w, h)
            local isLearned = IsTechniqueLearned("common", techniqueName)
            local bgColor = isLearned and Color(100, 200, 100, 150) or Color(100, 100, 100, 150)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
            
            draw.SimpleText(technique.icon .. " " .. technique.name, "DermaDefault", 10, 10, Color(255, 255, 255))
            draw.SimpleText("Mana: " .. technique.mana_cost, "DermaDefault", 10, 30, Color(200, 200, 200))
            draw.SimpleText(technique.description, "DermaDefault", 10, 45, Color(150, 150, 150))
            
            if isLearned then
                draw.SimpleText("✅ APPRIS", "DermaDefault", w - 100, 20, Color(100, 255, 100))
            end
        end
        
        local learnBtn = vgui.Create("DButton", techniquePanel)
        learnBtn:SetText("Apprendre")
        learnBtn:SetPos(techniquePanel:GetWide() - 100, 15)
        learnBtn:SetSize(90, 30)
        learnBtn:SetEnabled(not IsTechniqueLearned("common", techniqueName))
        learnBtn.DoClick = function()
            net.Start("RPG_LearnAuraTechnique")
            net.WriteString("common")
            net.WriteString(techniqueName)
            net.WriteInt(1, 8)
            net.SendToServer()
        end
        
        y = y + 70
    end
end

-- Fonction pour créer le panel des techniques de voie
function CreatePathTechniquesPanel(parent, pathName)
    local scrollPanel = vgui.Create("DScrollPanel", parent)
    scrollPanel:Dock(FILL)
    
    local pathInfo = GetAuraPathInfo(pathName)
    if not pathInfo then return end
    
    -- En-tête de la voie
    local headerPanel = vgui.Create("DPanel", scrollPanel)
    headerPanel:SetPos(10, 10)
    headerPanel:SetSize(950, 40)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(pathInfo.color.r, pathInfo.color.g, pathInfo.color.b, 100))
        draw.SimpleText(pathInfo.icon .. " " .. pathInfo.name, "DermaLarge", w/2, 10, pathInfo.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(pathInfo.description, "DermaDefault", w/2, 25, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local y = 60
    
    -- Techniques par sceau
    for seal = 1, 7 do
        local sealInfo = GetAuraSealInfo(seal)
        if sealInfo then
            -- En-tête du sceau
            local sealHeader = vgui.Create("DPanel", scrollPanel)
            sealHeader:SetPos(10, y)
            sealHeader:SetSize(950, 30)
            sealHeader.Paint = function(self, w, h)
                local canAccess = LocalPlayer().CurrentSeal >= seal
                local bgColor = canAccess and Color(150, 150, 150, 150) or Color(100, 100, 100, 150)
                draw.RoundedBox(4, 0, 0, w, h, bgColor)
                
                local textColor = canAccess and Color(255, 255, 255) or Color(150, 150, 150)
                draw.SimpleText("Sceau " .. seal .. " - " .. sealInfo.name .. " (Niveau " .. sealInfo.level .. ")", "DermaDefault", 10, 8, textColor)
                
                if not canAccess then
                    draw.SimpleText("🔒 VERROUILLÉ", "DermaDefault", w - 100, 8, Color(255, 100, 100))
                end
            end
            
            y = y + 40
            
            -- Techniques du sceau
            local techniques = GetPathTechniques(pathName, seal)
            if techniques then
                for techniqueName, technique in pairs(techniques) do
                    local techniquePanel = vgui.Create("DPanel", scrollPanel)
                    techniquePanel:SetPos(30, y)
                    techniquePanel:SetSize(930, 60)
                    techniquePanel.Paint = function(self, w, h)
                        local isLearned = IsTechniqueLearned(pathName, techniqueName)
                        local canLearn = LocalPlayer().CurrentSeal >= seal and LocalPlayer().AuraPoints > 0
                        local bgColor = isLearned and Color(100, 200, 100, 150) or (canLearn and Color(100, 100, 100, 150) or Color(80, 80, 80, 150))
                        draw.RoundedBox(4, 0, 0, w, h, bgColor)
                        
                        local textColor = canLearn and Color(255, 255, 255) or Color(150, 150, 150)
                        draw.SimpleText(technique.icon .. " " .. technique.name, "DermaDefault", 10, 10, textColor)
                        draw.SimpleText("Mana: " .. technique.mana_cost, "DermaDefault", 10, 30, textColor)
                        draw.SimpleText(technique.description, "DermaDefault", 10, 45, textColor)
                        
                        if isLearned then
                            draw.SimpleText("✅ APPRIS", "DermaDefault", w - 100, 20, Color(100, 255, 100))
                        elseif not canLearn then
                            draw.SimpleText("🔒 VERROUILLÉ", "DermaDefault", w - 100, 20, Color(255, 100, 100))
                        end
                    end
                    
                    local learnBtn = vgui.Create("DButton", techniquePanel)
                    learnBtn:SetText("Apprendre")
                    learnBtn:SetPos(techniquePanel:GetWide() - 100, 15)
                    learnBtn:SetSize(90, 30)
                    learnBtn:SetEnabled(canLearn and not IsTechniqueLearned(pathName, techniqueName))
                    learnBtn.DoClick = function()
                        net.Start("RPG_LearnAuraTechnique")
                        net.WriteString(pathName)
                        net.WriteString(techniqueName)
                        net.WriteInt(seal, 8)
                        net.SendToServer()
                    end
                    
                    y = y + 70
                end
            end
        end
    end
end

-- Fonctions utilitaires (simulées côté client)
function GetAllCommonTechniques()
    return {
        ["peau_mana"] = { name = "Peau de Mana", icon = "🛡️", mana_cost = 10, description = "Réduit les dégâts subis" },
        ["lame_vibrante"] = { name = "Lame Vibrante", icon = "⚔️", mana_cost = 15, description = "Augmente dégâts de mêlée" },
        ["elan_mana"] = { name = "Élan de Mana", icon = "💨", mana_cost = 8, description = "+Vitesse déplacement" },
        ["onde_pression"] = { name = "Onde de Pression", icon = "💥", mana_cost = 12, description = "Repousse ennemis proches" },
        ["coup_aura"] = { name = "Coup d'Aura", icon = "⚡", mana_cost = 20, description = "Slash d'énergie à distance" }
    }
end

function GetPathTechniques(pathName, seal)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return {}
end

function IsTechniqueLearned(pathName, techniqueName)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return false
end

-- Networking
net.Receive("RPG_AuraData", function()
    local auraData = net.ReadTable()
    
    -- Mettre à jour les données locales
    LocalPlayer().AuraPoints = auraData.aura_points
    LocalPlayer().CurrentSeal = auraData.current_seal
    LocalPlayer().SelectedPath = auraData.selected_path
    LocalPlayer().ActiveAura = auraData.active_aura
    LocalPlayer().LearnedTechniques = auraData.learned_techniques
    
    -- Rafraîchir le menu si ouvert
    if IsValid(AURA_MENU) then
        AURA_MENU:Close()
        timer.Simple(0.1, function()
            OpenAuraMenu()
        end)
    end
end)

net.Receive("RPG_AuraLearned", function()
    local success = net.ReadBool()
    local techniqueName = net.ReadString()
    
    if success then
        LocalPlayer():ChatPrint("✅ Technique '" .. techniqueName .. "' apprise !")
    else
        LocalPlayer():ChatPrint("❌ Impossible d'apprendre cette technique !")
    end
end)

-- Commande pour ouvrir le menu
concommand.Add("aura_menu", function()
    OpenAuraMenu()
end)

-- Hook pour la touche (par exemple F1)
hook.Add("PlayerBindPress", "Aura_OpenMenu", function(ply, bind, pressed)
    if not pressed then return end
    
    if bind == "+showscores" then -- F1 par défaut
        if ply == LocalPlayer() then
            OpenAuraMenu()
            return true
        end
    end
end)

print("[RPG Aura UI] Interface d'arbre de compétences d'Aura chargée !")
