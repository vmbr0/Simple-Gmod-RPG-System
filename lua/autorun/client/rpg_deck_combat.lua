-- Système de Combat avec Decks
-- Gestion des binds A/R/T/V/E et changement de deck (F)

local COMBAT_HUD = nil

-- Fonction pour créer le HUD de combat
function CreateCombatHUD()
    if not IsValid(LocalPlayer()) then return end
    
    -- Vérifier que c'est un chevalier ou un mage
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character or (character.class ~= "chevalier" and character.class ~= "mage") then
        return
    end
    
    -- Créer le HUD
    COMBAT_HUD = vgui.Create("DPanel")
    COMBAT_HUD:SetSize(400, 120)
    COMBAT_HUD:SetPos(ScrW() - 420, ScrH() - 140)
    COMBAT_HUD.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0, 0, 0, 180))
        draw.RoundedBox(8, 2, 2, w-4, 30, Color(100, 50, 200))
        draw.SimpleText("DECK DE COMBAT", "DermaDefault", w/2, 15, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Créer les binds
    CreateCombatBinds()
    
    -- Créer l'indicateur de deck
    CreateDeckIndicator()
    
    -- Créer l'indicateur de mana
    CreateManaIndicator()
end

-- Fonction pour créer les binds de combat
function CreateCombatBinds()
    if not IsValid(COMBAT_HUD) then return end
    
    local bindPanels = {}
    
    for bindIndex = 1, 5 do
        local bindPanel = vgui.Create("DPanel", COMBAT_HUD)
        bindPanel:SetPos(10 + (bindIndex - 1) * 75, 40)
        bindPanel:SetSize(70, 70)
        
        local bindName = GetDeckBindName(bindIndex)
        
        bindPanel.Paint = function(self, w, h)
            local technique = GetCurrentTechnique(bindIndex)
            local bgColor = technique and Color(100, 150, 100, 150) or Color(100, 100, 100, 150)
            draw.RoundedBox(4, 0, 0, w, h, bgColor)
            
            -- Nom du bind
            draw.SimpleText(bindName, "DermaDefault", w/2, 5, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            if technique then
                -- Icône de la technique
                draw.SimpleText(technique.icon, "DermaLarge", w/2, 20, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                
                -- Cooldown
                local cooldown = GetTechniqueCooldown(bindIndex)
                if cooldown > 0 then
                    draw.SimpleText(math.ceil(cooldown), "DermaDefault", w/2, 50, Color(255, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                
                -- Mana requis
                draw.SimpleText(technique.mana_cost, "DermaDefault", w/2, 60, Color(100, 150, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("Vide", "DermaDefault", w/2, 35, Color(150, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        
        bindPanels[bindIndex] = bindPanel
    end
end

-- Fonction pour créer l'indicateur de deck
function CreateDeckIndicator()
    if not IsValid(COMBAT_HUD) then return end
    
    local deckPanel = vgui.Create("DPanel", COMBAT_HUD)
    deckPanel:SetPos(10, 115)
    deckPanel:SetSize(200, 25)
    
    deckPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(50, 50, 50, 150))
        
        local currentDeck = GetCurrentDeck()
        draw.SimpleText("Deck Actuel: " .. currentDeck, "DermaDefault", 10, 5, Color(255, 255, 255))
    end
end

-- Fonction pour créer l'indicateur de mana
function CreateManaIndicator()
    if not IsValid(COMBAT_HUD) then return end
    
    local manaPanel = vgui.Create("DPanel", COMBAT_HUD)
    manaPanel:SetPos(220, 115)
    manaPanel:SetSize(170, 25)
    
    manaPanel.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(50, 50, 50, 150))
        
        local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
        if character then
            local currentMana = character.mana or 100
            local maxMana = character.max_mana or 100
            local manaPercent = currentMana / maxMana
            
            -- Barre de mana
            draw.RoundedBox(2, 5, 5, w-10, h-10, Color(0, 0, 0, 150))
            draw.RoundedBox(2, 5, 5, (w-10) * manaPercent, h-10, Color(100, 150, 255))
            
            -- Texte
            draw.SimpleText("Mana: " .. math.floor(currentMana) .. "/" .. maxMana, "DermaDefault", w/2, 5, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- Fonction pour utiliser une technique
function UseTechnique(bindIndex)
    if not IsValid(LocalPlayer()) then return end
    
    if not IsValidBindIndex(bindIndex) then return end
    
    net.Start("RPG_UseTechnique")
    net.WriteInt(bindIndex, 8)
    net.SendToServer()
end

-- Fonction pour changer de deck
function SwitchDeck()
    if not IsValid(LocalPlayer()) then return end
    
    local currentTime = CurTime()
    if LocalPlayer().LastDeckSwitch and currentTime - LocalPlayer().LastDeckSwitch < 1 then
        LocalPlayer():ChatPrint("❌ Changement de deck trop rapide !")
        return
    end
    
    LocalPlayer().LastDeckSwitch = currentTime
    
    net.Start("RPG_SwitchDeck")
    net.WriteInt(0, 8) -- 0 = next deck
    net.SendToServer()
end

-- Fonction pour obtenir la technique actuelle d'un bind
function GetCurrentTechnique(bindIndex)
    if not IsValid(LocalPlayer()) or not LocalPlayer().DeckData then return nil end
    
    local deckData = LocalPlayer().DeckData
    local currentDeck = deckData.decks[deckData.current_deck]
    if not currentDeck then return nil end
    
    local techniqueData = currentDeck.techniques[bindIndex]
    if not techniqueData then return nil end
    
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character then return nil end
    
    local technique = nil
    if techniqueData.type == "aura" then
        technique = GetAuraTechnique(techniqueData.name)
    elseif techniqueData.type == "magic" then
        technique = GetMagicTechnique(techniqueData.name)
    end
    
    return technique
end

-- Fonction pour obtenir le cooldown d'une technique
function GetTechniqueCooldown(bindIndex)
    if not IsValid(LocalPlayer()) or not LocalPlayer().DeckData then return 0 end
    
    local deckData = LocalPlayer().DeckData
    local currentTime = CurTime()
    local cooldownEnd = deckData.cooldowns[bindIndex]
    
    if currentTime < cooldownEnd then
        return cooldownEnd - currentTime
    end
    
    return 0
end

-- Fonction pour obtenir le deck actuel
function GetCurrentDeck()
    if not IsValid(LocalPlayer()) or not LocalPlayer().DeckData then return 1 end
    
    return LocalPlayer().DeckData.current_deck
end

-- Hook pour les binds de clavier
hook.Add("PlayerBindPress", "Deck_CombatBinds", function(ply, bind, pressed)
    if not pressed or ply ~= LocalPlayer() then return end
    
    -- Binds de techniques
    if bind == "+attack" then -- A
        UseTechnique(1)
        return true
    elseif bind == "+reload" then -- R
        UseTechnique(2)
        return true
    elseif bind == "+use" then -- T
        UseTechnique(3)
        return true
    elseif bind == "+walk" then -- V
        UseTechnique(4)
        return true
    elseif bind == "+jump" then -- E
        UseTechnique(5)
        return true
    elseif bind == "+duck" then -- F
        SwitchDeck()
        return true
    end
end)

-- Hook pour dessiner le HUD
hook.Add("HUDPaint", "Deck_CombatHUD", function()
    if not IsValid(LocalPlayer()) then return end
    
    -- Vérifier que c'est un chevalier ou un mage
    local character = GetPlayerCharacter(LocalPlayer(), LocalPlayer().RPG_CurrentCharacterSlot)
    if not character or (character.class ~= "chevalier" and character.class ~= "mage") then
        if IsValid(COMBAT_HUD) then
            COMBAT_HUD:Remove()
            COMBAT_HUD = nil
        end
        return
    end
    
    -- Créer le HUD si nécessaire
    if not IsValid(COMBAT_HUD) then
        CreateCombatHUD()
    end
    
    -- Mettre à jour le HUD
    if IsValid(COMBAT_HUD) then
        COMBAT_HUD:SetPos(ScrW() - 420, ScrH() - 140)
    end
end)

-- Hook pour les notifications
hook.Add("HUDPaint", "Deck_Notifications", function()
    if not IsValid(LocalPlayer()) then return end
    
    local y = 100
    
    -- Notifications de deck
    if LocalPlayer().DeckNotifications then
        for i, notification in ipairs(LocalPlayer().DeckNotifications) do
            if CurTime() - notification.time < 3 then
                local alpha = 255 - ((CurTime() - notification.time) / 3 * 255)
                draw.SimpleText(notification.text, "DermaLarge", ScrW()/2, y, Color(notification.color.r, notification.color.g, notification.color.b, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                y = y + 30
            end
        end
    end
end)

-- Fonction pour ajouter une notification
function AddDeckNotification(text, color)
    if not IsValid(LocalPlayer()) then return end
    
    if not LocalPlayer().DeckNotifications then
        LocalPlayer().DeckNotifications = {}
    end
    
    table.insert(LocalPlayer().DeckNotifications, {
        text = text,
        color = color or Color(255, 255, 255),
        time = CurTime()
    })
    
    -- Limiter à 5 notifications
    if #LocalPlayer().DeckNotifications > 5 then
        table.remove(LocalPlayer().DeckNotifications, 1)
    end
end

-- Networking
net.Receive("RPG_TechniqueUsed", function()
    local success = net.ReadBool()
    local techniqueName = net.ReadString()
    local bindIndex = net.ReadInt(8)
    
    if success then
        AddDeckNotification("✨ " .. techniqueName .. " lancée !", Color(100, 255, 100))
    else
        AddDeckNotification("❌ " .. techniqueName .. " échouée !", Color(255, 100, 100))
    end
end)

net.Receive("RPG_DeckSwitched", function()
    local deckIndex = net.ReadInt(8)
    AddDeckNotification("🎴 Deck " .. deckIndex .. " sélectionné !", Color(255, 255, 100))
end)

net.Receive("RPG_DeckData", function()
    local deckData = net.ReadTable()
    LocalPlayer().DeckData = deckData
end)

-- Fonctions utilitaires (simulées côté client)
function GetPlayerCharacter(ply, slot)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return { class = "chevalier", mana = 100, max_mana = 100 }
end

function GetAuraTechnique(name)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return nil
end

function GetMagicTechnique(name)
    -- Cette fonction sera remplacée par les vraies données du serveur
    return nil
end

print("[RPG Deck Combat] Système de combat avec decks chargé !")
