-- Système de Personnages RPG
-- Gestion des personnages et slots

RPG_CHARACTERS = {}

-- Structure des données de personnage
local function CreateEmptyCharacter()
    return {
        name = "",
        class = "",
        race = "",
        level = 1,
        xp = 0,
        stats = {
            speed = 0,
            force = 0,
            agility = 0,
            vitality = 0,
            intelligence = 0
        },
        stat_points = 5,
        health = 200,
        max_health = 200,
        mana = 100,
        max_mana = 100,
        skill_points = 0,
        spells = {},
        inventory = {},
        appearance = {
            model = "models/player/group01/male_01.mdl",
            skin = 0,
            bodygroups = {},
            scale = 1.0
        },
        created_at = os.time(),
        last_played = os.time()
    }
end

-- Initialisation du système
function InitCharacterSystem()
    if not file.Exists("rpg_characters", "DATA") then
        file.CreateDir("rpg_characters")
    end
    print("[RPG Characters] Système de personnages initialisé")
end

-- Obtenir les personnages d'un joueur
function GetPlayerCharacters(ply)
    if not IsValid(ply) then return {} end
    
    local steamid = ply:SteamID()
    local path = "rpg_characters/" .. steamid .. ".json"
    
    if not file.Exists(path, "DATA") then
        -- Créer 3 slots vides
        local characters = {}
        for i = 1, 3 do
            characters[i] = CreateEmptyCharacter()
        end
        SavePlayerCharacters(ply, characters)
        return characters
    end
    
    local data = file.Read(path, "DATA")
    if not data then return {} end
    
    local characters = util.JSONToTable(data)
    if not characters then return {} end
    
    return characters
end

-- Sauvegarder les personnages d'un joueur
function SavePlayerCharacters(ply, characters)
    if not IsValid(ply) or not characters then return false end
    
    local steamid = ply:SteamID()
    local path = "rpg_characters/" .. steamid .. ".json"
    local data = util.TableToJSON(characters)
    
    if not data then return false end
    
    file.Write(path, data)
    return true
end

-- Obtenir un personnage spécifique
function GetPlayerCharacter(ply, slot)
    local characters = GetPlayerCharacters(ply)
    if slot < 1 or slot > 3 then return nil end
    return characters[slot]
end

-- Créer un nouveau personnage
function CreatePlayerCharacter(ply, slot, characterData)
    if not IsValid(ply) or slot < 1 or slot > 3 then return false end
    
    local characters = GetPlayerCharacters(ply)
    local character = CreateEmptyCharacter()
    
    -- Appliquer les données fournies
    character.name = characterData.name or ""
    character.class = characterData.class or "chevalier"
    character.race = characterData.race or "humain"
    character.appearance = characterData.appearance or character.appearance
    
    -- Appliquer les bonus de classe et race
    local classInfo = GetClassInfo(character.class)
    local raceInfo = GetRaceInfo(character.race)
    
    if classInfo then
        character.health = classInfo.starting_health
        character.max_health = classInfo.starting_health
        
        for stat, bonus in pairs(classInfo.stats_bonus) do
            character.stats[stat] = character.stats[stat] + bonus
        end
    end
    
    if raceInfo then
        for stat, bonus in pairs(raceInfo.stats_bonus) do
            character.stats[stat] = character.stats[stat] + bonus
        end
    end
    
    characters[slot] = character
    SavePlayerCharacters(ply, characters)
    
    return true
end

-- Supprimer un personnage
function DeletePlayerCharacter(ply, slot)
    if not IsValid(ply) or slot < 1 or slot > 3 then return false end
    
    local characters = GetPlayerCharacters(ply)
    characters[slot] = CreateEmptyCharacter()
    SavePlayerCharacters(ply, characters)
    
    return true
end

-- Charger un personnage
function LoadPlayerCharacter(ply, slot)
    if not IsValid(ply) or slot < 1 or slot > 3 then return false end
    
    local character = GetPlayerCharacter(ply, slot)
    if not character or character.name == "" then return false end
    
    -- Sauvegarder le slot actuel
    ply.RPG_CurrentCharacterSlot = slot
    
    -- Appliquer les données du personnage
    ApplyCharacterToPlayer(ply, character)
    
    -- Mettre à jour la dernière connexion
    local characters = GetPlayerCharacters(ply)
    characters[slot].last_played = os.time()
    SavePlayerCharacters(ply, characters)
    
    return true
end

-- Appliquer un personnage à un joueur
function ApplyCharacterToPlayer(ply, character)
    if not IsValid(ply) or not character then return end
    
    -- Appliquer l'apparence
    if character.appearance.model then
        ply:SetModel(character.appearance.model)
    end
    
    if character.appearance.skin then
        ply:SetSkin(character.appearance.skin)
    end
    
    if character.appearance.scale then
        ply:SetModelScale(character.appearance.scale)
    end
    
    -- Appliquer les stats au système RPG principal (alignement avec rpg_init.lua)
    local steamid = ply:SteamID()
    if not RPG_PLAYERS then RPG_PLAYERS = {} end
    if not RPG_PLAYERS[steamid] then
        InitializePlayer(ply)
    end

    -- Convertir level/xp de personnage vers totalXP utilisé par le système principal
    local totalXP = 0
    for i = 1, math.max(1, (character.level or 1) - 1) do
        totalXP = totalXP + CalculateXPForLevel(i)
    end
    totalXP = totalXP + (character.xp or 0)

    RPG_PLAYERS[steamid].totalXP = totalXP
    RPG_PLAYERS[steamid].statPoints = character.stat_points or RPG_PLAYERS[steamid].statPoints or 0
    RPG_PLAYERS[steamid].stats = table.Copy(character.stats or RPG_PLAYERS[steamid].stats or {})

    -- Appliquer et synchroniser les valeurs au joueur
    ApplyPlayerStats(ply)
    
    -- Appliquer les données magiques si c'est un mage
    local classInfo = GetClassInfo(character.class)
    if classInfo and classInfo.can_use_magic then
        if not MAGIC_PLAYERS then MAGIC_PLAYERS = {} end
        if not MAGIC_PLAYERS[steamid] then MAGIC_PLAYERS[steamid] = {} end
        
        MAGIC_PLAYERS[steamid].mana = character.mana
        MAGIC_PLAYERS[steamid].maxMana = character.max_mana
        MAGIC_PLAYERS[steamid].skillPoints = character.skill_points
        MAGIC_PLAYERS[steamid].spells = character.spells or {}
    end
    
    -- Donner les items de classe
    timer.Simple(1, function()
        if IsValid(ply) and classInfo.starting_items then
            for _, item in pairs(classInfo.starting_items) do
                ply:Give(item)
            end
        end
    end)
    
    ply:ChatPrint("🎭 Personnage " .. (character.name or "") .. " (" .. (character.class or "") .. ") chargé !")
end

-- Sauvegarder le personnage actuel
function SaveCurrentCharacter(ply)
    if not IsValid(ply) or not ply.RPG_CurrentCharacterSlot then return end
    
    local slot = ply.RPG_CurrentCharacterSlot
    local characters = GetPlayerCharacters(ply)
    local character = characters[slot]
    
    if not character or character.name == "" then return end
    
    -- Sauvegarder les données RPG
    local steamid = ply:SteamID()
    if RPG_PLAYERS and RPG_PLAYERS[steamid] then
        character.level = RPG_PLAYERS[steamid].level or 1
        character.xp = RPG_PLAYERS[steamid].xp or 0
        character.stats = RPG_PLAYERS[steamid].stats or {}
        character.stat_points = RPG_PLAYERS[steamid].stat_points or 0
        character.health = RPG_PLAYERS[steamid].health or 200
        character.max_health = RPG_PLAYERS[steamid].max_health or 200
    end
    
    -- Sauvegarder les données magiques
    if MAGIC_PLAYERS and MAGIC_PLAYERS[steamid] then
        character.mana = MAGIC_PLAYERS[steamid].mana or 100
        character.max_mana = MAGIC_PLAYERS[steamid].maxMana or 100
        character.skill_points = MAGIC_PLAYERS[steamid].skillPoints or 0
        character.spells = MAGIC_PLAYERS[steamid].spells or {}
    end
    
    character.last_played = os.time()
    SavePlayerCharacters(ply, characters)
end

-- Hooks
hook.Add("Initialize", "RPG_Characters_Init", function()
    InitCharacterSystem()
end)

hook.Add("PlayerDisconnected", "RPG_Characters_Save", function(ply)
    SaveCurrentCharacter(ply)
end)

hook.Add("ShutDown", "RPG_Characters_SaveAll", function()
    for _, ply in pairs(player.GetAll()) do
        SaveCurrentCharacter(ply)
    end
end)
