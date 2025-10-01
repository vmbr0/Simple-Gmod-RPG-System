-- RPG System - Compatibilité
-- Assurer la compatibilité avec différents serveurs et addons

-- Vérifier la version de Garry's Mod
local gmodVersion = VERSION
if not gmodVersion or gmodVersion < "13" then
    print("[RPG System] ATTENTION: Version de Garry's Mod non supportée !")
end

-- Fonction pour vérifier si un addon est présent
function IsAddonPresent(addonName)
    local addons = engine.GetAddons()
    for _, addon in ipairs(addons) do
        if addon.title == addonName or addon.wsid == addonName then
            return true
        end
    end
    return false
end

-- Vérifier les addons de base
local baseAddons = {
    "ULib",
    "UAdmin",
    "DarkRP",
    "Sandbox"
}

for _, addon in ipairs(baseAddons) do
    if IsAddonPresent(addon) then
        print("[RPG System] Addon détecté: " .. addon)
    end
end

-- Compatibilité avec DarkRP
if IsAddonPresent("DarkRP") then
    print("[RPG System] Mode DarkRP détecté - Adaptation des whitelists")
    
    -- Adapter les whitelists pour DarkRP
    RPG_CONFIG.WHITELIST_BASE = {
        "user",
        "vip",
        "premium",
        "donator",
        "citizen"
    }
    
    RPG_CONFIG.WHITELIST_HIGH = {
        "admin",
        "superadmin",
        "owner",
        "moderator",
        "helper",
        "mayor",
        "chief"
    }
end

-- Compatibilité avec ULib
if IsAddonPresent("ULib") then
    print("[RPG System] ULib détecté - Utilisation des permissions ULib")
    
    -- Fonction pour vérifier les permissions ULib
    function HasULibPermission(ply, permission)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        return ULib.ucl.query(ply, permission)
    end
    
    -- Adapter les vérifications d'admin
    function IsPlayerAdmin(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        return ULib.ucl.query(ply, "ulib")
    end
    
    function IsPlayerSuperAdmin(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        return ULib.ucl.query(ply, "ulib_superadmin")
    end
else
    -- Fonctions de fallback pour les serveurs sans ULib
    function HasULibPermission(ply, permission)
        return false
    end
    
    function IsPlayerAdmin(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        return ply:IsAdmin()
    end
    
    function IsPlayerSuperAdmin(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        return ply:IsSuperAdmin()
    end
end

-- Compatibilité avec les systèmes de whitelist personnalisés
local function CheckCustomWhitelist(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    -- Vérifier les hooks personnalisés
    local customWhitelist = hook.Call("RPG_CheckWhitelist", nil, ply)
    if customWhitelist ~= nil then
        return customWhitelist
    end
    
    return false
end

-- Fonction pour obtenir le groupe d'un joueur (compatible avec différents systèmes)
function GetPlayerGroup(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return "user" end
    
    -- Essayer différentes méthodes
    if ply.GetUserGroup then
        return ply:GetUserGroup()
    elseif ply.GetRank then
        return ply:GetRank()
    elseif ply.GetRole then
        return ply:GetRole()
    end
    
    return "user"
end

-- Compatibilité avec les systèmes de sauvegarde
local function GetCompatibleSavePath(steamid)
    -- Essayer différents formats de sauvegarde
    local paths = {
        "rpg_system/" .. steamid .. ".txt",
        "rpg_system/" .. string.Replace(steamid, ":", "_") .. ".txt",
        "rpg_system/" .. string.Replace(steamid, ":", "") .. ".txt"
    }
    
    for _, path in ipairs(paths) do
        if file.Exists(path, "DATA") then
            return path
        end
    end
    
    return paths[1] -- Retourner le chemin par défaut
end

-- Compatibilité avec les systèmes de chat
local function SendCompatibleMessage(ply, message)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    -- Essayer différentes méthodes d'envoi de message
    if ply.ChatPrint then
        ply:ChatPrint(message)
    elseif ply.PrintMessage then
        ply:PrintMessage(HUD_PRINTCONSOLE, message)
    elseif ply.SendLua then
        ply:SendLua("chat.AddText(Color(255,255,255), \"" .. message .. "\")")
    end
end

-- Compatibilité avec les systèmes de santé
local function SetCompatibleHealth(ply, health)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    -- Essayer différentes méthodes
    if ply.SetHealth then
        ply:SetHealth(health)
    elseif ply.SetHP then
        ply:SetHP(health)
    end
end

local function GetCompatibleHealth(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return 100 end
    
    -- Essayer différentes méthodes
    if ply.Health then
        return ply:Health()
    elseif ply.GetHP then
        return ply:GetHP()
    end
    
    return 100
end

-- Compatibilité avec les systèmes de vitesse
local function SetCompatibleSpeed(ply, walkSpeed, runSpeed)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    -- Essayer différentes méthodes
    if ply.SetWalkSpeed and ply.SetRunSpeed then
        ply:SetWalkSpeed(walkSpeed)
        ply:SetRunSpeed(runSpeed)
    elseif ply.SetSpeed then
        ply:SetSpeed(runSpeed)
    end
end

-- Compatibilité avec les systèmes de saut
local function SetCompatibleJump(ply, jumpPower)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    -- Essayer différentes méthodes
    if ply.SetJumpPower then
        ply:SetJumpPower(jumpPower)
    elseif ply.SetJumpHeight then
        ply:SetJumpHeight(jumpPower)
    end
end

-- Hook pour la compatibilité avec d'autres addons
hook.Add("Initialize", "RPG_Compatibility", function()
    print("[RPG System] Vérification de la compatibilité...")
    
    -- Vérifier les conflits potentiels
    local conflictingAddons = {
        "Level System",
        "XP System",
        "RPG Mod"
    }
    
    for _, addon in ipairs(conflictingAddons) do
        if IsAddonPresent(addon) then
            print("[RPG System] ATTENTION: Conflit potentiel avec " .. addon)
        end
    end
    
    -- Vérifier les hooks disponibles
    local requiredHooks = {
        "PlayerInitialSpawn",
        "PlayerDisconnected",
        "PlayerDeath",
        "EntityTakeDamage"
    }
    
    for _, hookName in ipairs(requiredHooks) do
        if not hook.GetTable()[hookName] then
            print("[RPG System] ATTENTION: Hook " .. hookName .. " non disponible")
        end
    end
    
    print("[RPG System] Vérification de compatibilité terminée")
end)

-- Fonction pour détecter les erreurs de compatibilité
local function CheckCompatibilityErrors()
    local errors = {}
    
    -- Vérifier les fonctions critiques
    if not CalculateXPForLevel then
        table.insert(errors, "CalculateXPForLevel non définie")
    end
    
    if not GetLevelFromXP then
        table.insert(errors, "GetLevelFromXP non définie")
    end
    
    if not RPG_CONFIG then
        table.insert(errors, "RPG_CONFIG non défini")
    end
    
    if #errors > 0 then
        print("[RPG System] ERREURS DE COMPATIBILITÉ DÉTECTÉES:")
        for _, error in ipairs(errors) do
            print("  - " .. error)
        end
        return false
    end
    
    return true
end

-- Exécuter la vérification après un délai
timer.Simple(5, function()
    if not CheckCompatibilityErrors() then
        print("[RPG System] Le système RPG pourrait ne pas fonctionner correctement !")
    else
        print("[RPG System] Compatibilité vérifiée avec succès !")
    end
end)

-- Export des fonctions de compatibilité
_G.RPG_GetPlayerGroup = GetPlayerGroup
_G.RPG_GetCompatibleSavePath = GetCompatibleSavePath
_G.RPG_SendCompatibleMessage = SendCompatibleMessage
_G.RPG_SetCompatibleHealth = SetCompatibleHealth
_G.RPG_GetCompatibleHealth = GetCompatibleHealth
_G.RPG_SetCompatibleSpeed = SetCompatibleSpeed
_G.RPG_SetCompatibleJump = SetCompatibleJump
_G.RPG_CheckCustomWhitelist = CheckCustomWhitelist

print("[RPG System] Système de compatibilité initialisé !")
