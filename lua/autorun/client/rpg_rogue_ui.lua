-- Interface d'Arbre de Compétences de Voleur
-- Menu pour gérer les techniques de voleur et Flux d'Ombre

local ROGUE_MENU = nil

-- Fonction pour ouvrir le menu de voleur
function OpenRogueMenu()
    if not IsValid(LocalPlayer()) then return end
    
    -- Vérifier que c'est un voleur
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        LocalPlayer():ChatPrint("❌ Seuls les voleurs peuvent accéder au menu de Flux d'Ombre !")
        return
    end
    
    if IsValid(ROGUE_MENU) then
        ROGUE_MENU:Close()
    end
    
    ROGUE_MENU = vgui.Create("DFrame")
    ROGUE_MENU:SetSize(1200, 800)
    ROGUE_MENU:Center()
    ROGUE_MENU:SetTitle("Arbre de Compétences - Flux d'Ombre")
    ROGUE_MENU:SetDraggable(true)
    ROGUE_MENU:ShowCloseButton(true)
    ROGUE_MENU:MakePopup()
    
    ROGUE_MENU.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 250))
        draw.RoundedBox(8, 2, 2, w-4, 30, Color(100, 50, 150))
        draw.SimpleText("ARBRE DE COMPÉTENCES - FLUX D'OMBRE", "DermaLarge", w/2, 15, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    CreateRogueSkillTree()
end

-- Fonction pour créer l'arbre de compétences
function CreateRogueSkillTree()
    if not IsValid(ROGUE_MENU) then return end
    
    -- Panel principal avec onglets
    local mainPanel = vgui.Create("DPanel", ROGUE_MENU)
    mainPanel:Dock(FILL)
    mainPanel:DockMargin(10, 40, 10, 10)
    mainPanel.Paint = function() end
    
    -- Onglets pour les courants
    local tabPanel = vgui.Create("DPropertySheet", mainPanel)
    tabPanel:Dock(FILL)
    
    -- Onglet Courant de l'Ombre
    local ombrePanel = vgui.Create("DPanel")
    ombrePanel.Paint = function() end
    tabPanel:AddSheet("🌌 Ombre", ombrePanel, "icon16/eye.png")
    CreateCurrentTechniquesPanel(ombrePanel, "ombre")
    
    -- Onglet Courant du Faucon
    local fauconPanel = vgui.Create("DPanel")
    fauconPanel.Paint = function() end
    tabPanel:AddSheet("🦅 Faucon", fauconPanel, "icon16/eye.png")
    CreateCurrentTechniquesPanel(fauconPanel, "faucon")
    
    -- Onglet Courant de l'Éclair
    local eclairPanel = vgui.Create("DPanel")
    eclairPanel.Paint = function() end
    tabPanel:AddSheet("⚡ Éclair", eclairPanel, "icon16/lightning.png")
    CreateCurrentTechniquesPanel(eclairPanel, "eclair")
    
    -- Panel d'informations
    local infoPanel = vgui.Create("DPanel", ROGUE_MENU)
    infoPanel:SetPos(10, ROGUE_MENU:GetTall() - 100)
    infoPanel:SetSize(300, 90)
    infoPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(0, 0, 0, 150))
        draw.SimpleText("Flux d'Ombre: " .. (LocalPlayer().ShadowFlux or 0), "DermaDefault", 10, 10, Color(255, 255, 255))
        draw.SimpleText("Étape Actuelle: " .. (LocalPlayer().CurrentStep or 1), "DermaDefault", 10, 30, Color(255, 255, 255))
        draw.SimpleText("Courant: " .. (LocalPlayer().SelectedCurrent or "Aucun"), "DermaDefault", 10, 50, Color(255, 255, 255))
        draw.SimpleText("Flux: " .. (LocalPlayer().ActiveFlux and "Activé" or "Désactivé"), "DermaDefault", 10, 70, Color(255, 255, 255))
    end
    
    -- Bouton activer/désactiver Flux d'Ombre
    local fluxToggleBtn = vgui.Create("DButton", ROGUE_MENU)
    fluxToggleBtn:SetText("Activer Flux")
    fluxToggleBtn:SetPos(ROGUE_MENU:GetWide() - 120, ROGUE_MENU:GetTall() - 40)
    fluxToggleBtn:SetSize(110, 30)
    fluxToggleBtn.DoClick = function()
        net.Start("RPG_ToggleShadowFlux")
        net.SendToServer()
    end
end

-- Fonction pour créer le panel des techniques d'un courant
function CreateCurrentTechniquesPanel(parent, currentName)
    local scrollPanel = vgui.Create("DScrollPanel", parent)
    scrollPanel:Dock(FILL)
    
    local currentInfo = GetRogueCurrentInfo(currentName)
    if not currentInfo then return end
    
    -- En-tête du courant
    local headerPanel = vgui.Create("DPanel", scrollPanel)
    headerPanel:SetPos(10, 10)
    headerPanel:SetSize(1150, 40)
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(currentInfo.color.r, currentInfo.color.g, currentInfo.color.b, 100))
        draw.SimpleText(currentInfo.icon .. " " .. currentInfo.name, "DermaLarge", w/2, 10, currentInfo.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(currentInfo.description, "DermaDefault", w/2, 25, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local y = 60
    
    -- Techniques par étape
    for step = 1, 7 do
        local stepInfo = GetRogueShadowStepInfo(step)
        if stepInfo then
            -- En-tête de l'étape
            local stepHeader = vgui.Create("DPanel", scrollPanel)
            stepHeader:SetPos(10, y)
            stepHeader:SetSize(1150, 30)
            stepHeader.Paint = function(self, w, h)
                local canAccess = LocalPlayer().CurrentStep >= step
                local bgColor = canAccess and Color(150, 150, 150, 150) or Color(100, 100, 100, 150)
                draw.RoundedBox(4, 0, 0, w, h, bgColor)
                
                local textColor = canAccess and Color(255, 255, 255) or Color(150, 150, 150)
                draw.SimpleText("Étape " .. step .. " - " .. stepInfo.name .. " (Niveau " .. stepInfo.level .. ")", "DermaDefault", 10, 8, textColor)
                
                if not canAccess then
                    draw.SimpleText("🔒 VERROUILLÉ", "DermaDefault", w - 100, 8, Color(255, 100, 100))
                end
            end
            
            y = y + 40
            
            -- Techniques de l'étape
            local techniques = GetCurrentTechniques(currentName, step)
            if techniques then
                for techniqueName, technique in pairs(techniques) do
                    local techniquePanel = vgui.Create("DPanel", scrollPanel)
                    techniquePanel:SetPos(30, y)
                    techniquePanel:SetSize(1130, 60)
                    techniquePanel.Paint = function(self, w, h)
                        local isLearned = IsTechniqueLearned(currentName, techniqueName)
                        local canLearn = LocalPlayer().CurrentStep >= step and LocalPlayer().ShadowFlux > 0
                        local bgColor = isLearned and Color(100, 200, 100, 150) or (canLearn and Color(100, 100, 100, 150) or Color(80, 80, 80, 150))
                        draw.RoundedBox(4, 0, 0, w, h, bgColor)
                        
                        local textColor = canLearn and Color(255, 255, 255) or Color(150, 150, 150)
                        draw.SimpleText(technique.icon .. " " .. technique.name, "DermaDefault", 10, 10, textColor)
                        draw.SimpleText("Éther: " .. technique.ether_cost .. " | CD: " .. technique.cooldown .. "s", "DermaDefault", 10, 30, textColor)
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
                    learnBtn:SetEnabled(canLearn and not IsTechniqueLearned(currentName, techniqueName))
                    learnBtn.DoClick = function()
                        net.Start("RPG_LearnRogueTechnique")
                        net.WriteString(currentName)
                        net.WriteString(techniqueName)
                        net.WriteInt(step, 8)
                        net.SendToServer()
                    end
                    
                    y = y + 70
                end
            end
        end
    end
end

-- Fonctions utilitaires (simulées côté client)
function GetRogueCurrentInfo(currentName)
    local currents = {
        ["ombre"] = { name = "Courant de l'Ombre", icon = "🌌", color = Color(100, 50, 150), description = "Furtivité maximale, invisibilité longue durée, illusions pour tromper l'ennemi" },
        ["faucon"] = { name = "Courant du Faucon", icon = "🦅", color = Color(150, 100, 50), description = "Perception et détection des ennemis à distance, voir à travers obstacles fins" },
        ["eclair"] = { name = "Courant de l'Éclair", icon = "⚡", color = Color(255, 200, 100), description = "Vitesse et mobilité, dash, attaques rapides et déplacements surprenants" }
    }
    return currents[currentName]
end

function GetRogueShadowStepInfo(step)
    local steps = {
        [1] = { level = 1, name = "L'Ombre naissante" },
        [2] = { level = 20, name = "L'Ombre fugace" },
        [3] = { level = 40, name = "L'Ombre fluide" },
        [4] = { level = 60, name = "L'Ombre spectrale" },
        [5] = { level = 80, name = "L'Ombre astrale" },
        [6] = { level = 100, name = "L'Ombre insaisissable" },
        [7] = { level = 120, name = "L'Ombre absolue" }
    }
    return steps[step]
end

function GetCurrentTechniques(currentName, step)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return {}
end

function IsTechniqueLearned(currentName, techniqueName)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return false
end

-- Networking
net.Receive("RPG_RogueData", function()
    local rogueData = net.ReadTable()
    
    -- Mettre à jour les données locales
    LocalPlayer().ShadowFlux = rogueData.shadow_flux
    LocalPlayer().CurrentStep = rogueData.current_step
    LocalPlayer().SelectedCurrent = rogueData.selected_current
    LocalPlayer().ActiveFlux = rogueData.active_shadow_flux
    LocalPlayer().LearnedTechniques = rogueData.learned_techniques
    
    -- Rafraîchir le menu si ouvert
    if IsValid(ROGUE_MENU) then
        ROGUE_MENU:Close()
        timer.Simple(0.1, function()
            OpenRogueMenu()
        end)
    end
end)

net.Receive("RPG_RogueLearned", function()
    local success = net.ReadBool()
    local techniqueName = net.ReadString()
    
    if success then
        LocalPlayer():ChatPrint("✅ Technique '" .. techniqueName .. "' apprise !")
    else
        LocalPlayer():ChatPrint("❌ Impossible d'apprendre cette technique !")
    end
end)

-- Commande pour ouvrir le menu
concommand.Add("rogue_menu", function()
    OpenRogueMenu()
end)

-- Hook pour la touche (par exemple F3)
hook.Add("PlayerBindPress", "Rogue_OpenMenu", function(ply, bind, pressed)
    if not pressed then return end
    
    if bind == "+reload" then -- F3 par défaut
        if ply == LocalPlayer() then
            OpenRogueMenu()
            return true
        end
    end
end)

print("[RPG Rogue UI] Interface d'arbre de compétences de voleur chargée !")
