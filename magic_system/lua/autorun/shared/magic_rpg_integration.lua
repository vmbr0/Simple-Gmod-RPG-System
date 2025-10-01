-- Intégration Magic/RPG - Système de Classes
-- Intégration entre le système magique et le système de classes RPG

-- Vérification de l'accès à la magie selon la classe
local function CheckMagicAccess(ply)
    if not IsValid(ply) then return false end
    
    -- Vérifier si le joueur a un personnage chargé
    if not ply.RPG_CurrentCharacterSlot then
        return false
    end
    
    -- Obtenir la classe du personnage
    local class = RPG_GetPlayerClass and RPG_GetPlayerClass(ply)
    if not class then return false end
    
    -- Vérifier si la classe peut utiliser la magie
    local classInfo = GetClassInfo and GetClassInfo(class)
    if not classInfo then return false end
    
    return classInfo.can_use_magic
end

-- Hook pour vérifier l'accès au menu de magie
if CLIENT then
    local originalOpenMagicMenu = OpenMagicMenu
    function OpenMagicMenu()
        if not CheckMagicAccess(LocalPlayer()) then
            LocalPlayer():ChatPrint("❌ Seuls les mages peuvent accéder au menu de magie !")
            return
        end
        originalOpenMagicMenu()
    end
    
    -- Hook pour la touche M
    hook.Add("PlayerBindPress", "Magic_CheckClassAccess", function(ply, bind, pressed)
        if not pressed then return end
        
        -- Vérifier si c'est la touche pour ouvrir le menu de magie
        if bind == "+menu_context" or bind == "gm_showhelp" then
            if not CheckMagicAccess(ply) then
                timer.Simple(0.1, function()
                    ply:ChatPrint("❌ Seuls les mages peuvent accéder au menu de magie !")
                end)
                return true -- Empêcher l'ouverture
            end
        end
    end)
end

-- Hook pour donner le bâton magique uniquement aux mages
if SERVER then
    hook.Add("PlayerLoadout", "Magic_ClassLoadout", function(ply)
        if not IsValid(ply) then return end
        
        timer.Simple(2, function()
            if not IsValid(ply) then return end
            
            if CheckMagicAccess(ply) then
                -- Donner le bâton magique aux mages
                ply:Give("weapon_magic_staff")
                ply:ChatPrint("🔮 Bâton magique reçu ! (Classe Mage)")
            else
                -- Retirer le bâton magique des non-mages
                if ply:HasWeapon("weapon_magic_staff") then
                    ply:StripWeapon("weapon_magic_staff")
                end
            end
        end)
    end)
    
    -- Hook pour empêcher le pickup du bâton magique
    hook.Add("PlayerCanPickupWeapon", "Magic_ClassPickup", function(ply, weapon)
        if not IsValid(ply) or not IsValid(weapon) then return end
        
        if weapon:GetClass() == "weapon_magic_staff" then
            if not CheckMagicAccess(ply) then
                ply:ChatPrint("❌ Seuls les mages peuvent utiliser le bâton magique !")
                return false
            end
        end
    end)
    
    -- Hook pour vérifier l'accès aux sorts
    local originalCastSpell = CastSpell
    if originalCastSpell then
        function CastSpell(ply, element, circle, spellIndex)
            if not CheckMagicAccess(ply) then
                ply:ChatPrint("❌ Seuls les mages peuvent lancer des sorts !")
                return false
            end
            return originalCastSpell(ply, element, circle, spellIndex)
        end
    end
    
    -- Hook pour vérifier l'apprentissage de sorts
    local originalLearnSpell = LearnSpell
    if originalLearnSpell then
        function LearnSpell(ply, element, circle, spellIndex)
            if not CheckMagicAccess(ply) then
                ply:ChatPrint("❌ Seuls les mages peuvent apprendre des sorts !")
                return false
            end
            return originalLearnSpell(ply, element, circle, spellIndex)
        end
    end
end

-- Hook pour synchroniser les données magiques avec les personnages
if SERVER then
    hook.Add("RPG_CharacterLoaded", "Magic_SyncCharacterData", function(ply, character, slot)
        if not IsValid(ply) or not character then return end
        
        -- Vérifier si c'est un mage
        local classInfo = GetClassInfo(character.class)
        if not classInfo or not classInfo.can_use_magic then
            -- Nettoyer les données magiques pour les non-mages
            local steamid = ply:SteamID()
            if MAGIC_PLAYERS and MAGIC_PLAYERS[steamid] then
                MAGIC_PLAYERS[steamid] = nil
            end
            return
        end
        
        -- Charger les données magiques pour les mages
        local steamid = ply:SteamID()
        if not MAGIC_PLAYERS then MAGIC_PLAYERS = {} end
        
        MAGIC_PLAYERS[steamid] = {
            mana = character.mana or 100,
            maxMana = character.max_mana or 100,
            skillPoints = character.skill_points or 0,
            spells = character.spells or {},
            manaRegen = 1,
            lastManaUpdate = CurTime()
        }
        
        -- Calculer le mana max basé sur l'intelligence
        local intelligence = character.stats.intelligence or 0
        local bonusMana = intelligence * 10
        MAGIC_PLAYERS[steamid].maxMana = math.max(100 + bonusMana, 100)
        
        ply:ChatPrint("🔮 Données magiques chargées ! Mana: " .. MAGIC_PLAYERS[steamid].mana .. "/" .. MAGIC_PLAYERS[steamid].maxMana)
    end)
    
    -- Hook pour sauvegarder les données magiques dans le personnage
    local originalSaveCurrentCharacter = SaveCurrentCharacter
    if originalSaveCurrentCharacter then
        function SaveCurrentCharacter(ply)
            if not IsValid(ply) or not ply.RPG_CurrentCharacterSlot then return end
            
            -- Sauvegarder d'abord les données RPG normales
            originalSaveCurrentCharacter(ply)
            
            -- Puis sauvegarder les données magiques
            local steamid = ply:SteamID()
            if MAGIC_PLAYERS and MAGIC_PLAYERS[steamid] then
                local characters = GetPlayerCharacters(ply)
                local slot = ply.RPG_CurrentCharacterSlot
                local character = characters[slot]
                
                if character and character.name ~= "" then
                    character.mana = MAGIC_PLAYERS[steamid].mana
                    character.max_mana = MAGIC_PLAYERS[steamid].maxMana
                    character.skill_points = MAGIC_PLAYERS[steamid].skillPoints
                    character.spells = MAGIC_PLAYERS[steamid].spells
                    
                    SavePlayerCharacters(ply, characters)
                end
            end
        end
    end
end

-- Commande pour vérifier l'accès à la magie
concommand.Add("magic_check_access", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    if CheckMagicAccess(ply) then
        ply:ChatPrint("✅ Vous avez accès à la magie !")
        
        local class = RPG_GetPlayerClass and RPG_GetPlayerClass(ply)
        if class then
            local classInfo = GetClassInfo(class)
            ply:ChatPrint("🎭 Classe: " .. (classInfo and classInfo.name or class))
        end
    else
        ply:ChatPrint("❌ Vous n'avez pas accès à la magie !")
        ply:ChatPrint("💡 Seuls les mages peuvent utiliser la magie.")
    end
end)

print("[Magic RPG Integration] Intégration Magic/RPG chargée !")
