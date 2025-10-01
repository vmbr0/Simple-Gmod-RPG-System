-- Système de Restrictions de Classe
-- Gestion des accès selon la classe du personnage

RPG_CLASS_RESTRICTIONS = {}

-- Fonction pour obtenir la classe du personnage actuel
function GetPlayerCharacterClass(ply)
    if not IsValid(ply) or not ply.RPG_CurrentCharacterSlot then return nil end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.name == "" then return nil end
    
    return character.class
end

-- Fonction pour vérifier si un joueur peut utiliser la magie
function CanPlayerUseMagic(ply)
    local class = GetPlayerCharacterClass(ply)
    if not class then return false end
    
    local classInfo = GetClassInfo(class)
    if not classInfo then return false end
    
    return classInfo.can_use_magic
end

-- Fonction pour vérifier les restrictions d'accès
function CheckClassRestriction(ply, restriction)
    local class = GetPlayerCharacterClass(ply)
    if not class then return false end
    
    local restrictions = {
        ["magic_menu"] = function(playerClass)
            local classInfo = GetClassInfo(playerClass)
            return classInfo and classInfo.can_use_magic
        end,
        ["magic_staff"] = function(playerClass)
            local classInfo = GetClassInfo(playerClass)
            return classInfo and classInfo.can_use_magic
        end,
        ["warrior_abilities"] = function(playerClass)
            return playerClass == "chevalier"
        end,
        ["thief_abilities"] = function(playerClass)
            return playerClass == "voleur"
        end,
        ["admin_commands"] = function(playerClass)
            return true -- Toutes les classes peuvent utiliser les commandes admin si elles ont les permissions
        end
    }
    
    local restrictionFunc = restrictions[restriction]
    if not restrictionFunc then return true end
    
    return restrictionFunc(class)
end

-- Fonction pour obtenir le message d'erreur de restriction
function GetRestrictionMessage(restriction)
    local messages = {
        ["magic_menu"] = "❌ Seuls les mages peuvent accéder au menu de magie !",
        ["magic_staff"] = "❌ Seuls les mages peuvent utiliser le bâton magique !",
        ["warrior_abilities"] = "❌ Seuls les chevaliers peuvent utiliser cette capacité !",
        ["thief_abilities"] = "❌ Seuls les voleurs peuvent utiliser cette capacité !"
    }
    
    return messages[restriction] or "❌ Vous n'avez pas accès à cette fonctionnalité !"
end

-- Hook pour vérifier l'accès au menu de magie
hook.Add("PlayerBindPress", "RPG_CheckMagicMenuAccess", function(ply, bind, pressed)
    if not pressed or bind ~= "+menu_context" then return end -- Touche M par défaut
    
    -- Vérifier si le joueur essaie d'ouvrir le menu de magie
    if CLIENT then
        if not CanPlayerUseMagic(LocalPlayer()) then
            timer.Simple(0.1, function()
                LocalPlayer():ChatPrint(GetRestrictionMessage("magic_menu"))
            end)
            return true -- Empêcher l'ouverture
        end
    end
end)

-- Hook pour vérifier l'accès au bâton magique
hook.Add("PlayerLoadout", "RPG_ClassLoadout", function(ply)
    if not IsValid(ply) then return end
    
    timer.Simple(1, function()
        if not IsValid(ply) then return end
        
        local class = GetPlayerCharacterClass(ply)
        if not class then return end
        
        local classInfo = GetClassInfo(class)
        if not classInfo then return end
        
        -- Retirer tous les objets non autorisés
        ply:StripWeapons()
        
        -- Donner les objets de classe
        if classInfo.starting_items then
            for _, item in pairs(classInfo.starting_items) do
                if item == "weapon_magic_staff" and not classInfo.can_use_magic then
                    -- Ne pas donner le bâton magique aux non-mages
                    continue
                end
                ply:Give(item)
            end
        end
        
        -- Donner les armes de base
        ply:Give("weapon_fists")
        ply:Give("weapon_physgun")
        ply:Give("weapon_physcannon")
        
        ply:SelectWeapon("weapon_fists")
    end)
end)

-- Commande pour vérifier la classe
concommand.Add("rpg_check_class", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    local class = GetPlayerCharacterClass(ply)
    if not class then
        ply:ChatPrint("❌ Aucun personnage chargé !")
        return
    end
    
    local classInfo = GetClassInfo(class)
    if not classInfo then
        ply:ChatPrint("❌ Classe invalide !")
        return
    end
    
    ply:ChatPrint("🎭 Votre classe: " .. classInfo.icon .. " " .. classInfo.name)
    ply:ChatPrint("📝 Description: " .. classInfo.description)
    ply:ChatPrint("🔮 Accès à la magie: " .. (classInfo.can_use_magic and "Oui" or "Non"))
end)

-- Fonction pour les autres addons pour vérifier les restrictions
function RPG_CheckAccess(ply, restriction)
    return CheckClassRestriction(ply, restriction)
end

-- Fonction pour obtenir les informations de classe d'un joueur
function RPG_GetPlayerClass(ply)
    return GetPlayerCharacterClass(ply)
end

print("[RPG Class Restrictions] Système de restrictions de classe chargé !")
