-- Magic System - Gestion des Joueurs
-- Système de gestion des données magiques des joueurs

-- Variables globales
MAGIC_PLAYERS = {}

-- Fonction pour initialiser un joueur magique
function InitializeMagicPlayer(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    
    MAGIC_PLAYERS[steamid] = {
        mana = MAGIC_CONFIG.BASE_MANA,
        maxMana = MAGIC_CONFIG.BASE_MANA,
        skillPoints = 0,
        spells = {
            FIRE = {},
            WATER = {},
            EARTH = {},
            AIR = {},
            ICE = {},
            LIGHTNING = {}
        },
        lastManaRegen = CurTime(),
        manaRegenDelay = 0,
        activeEffects = {},
        spellCooldowns = {}
    }
    
    -- Charger les données sauvegardées
    LoadMagicPlayerData(ply)
    
    -- Appliquer les bonus d'intelligence
    ApplyIntelligenceBonus(ply)
end

-- Fonction pour appliquer les bonus d'intelligence
function ApplyIntelligenceBonus(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] or not MAGIC_PLAYERS[steamid] then return end
    
    local intelligence = RPG_PLAYERS[steamid].stats.intelligence
    local bonusMana = intelligence * 10
    local bonusRegen = intelligence * 0.5
    
    MAGIC_PLAYERS[steamid].maxMana = MAGIC_CONFIG.BASE_MANA + bonusMana
    MAGIC_PLAYERS[steamid].manaRegenRate = MAGIC_CONFIG.MANA_REGEN_RATE + bonusRegen
    
    -- S'assurer que le mana actuel ne dépasse pas le maximum
    if MAGIC_PLAYERS[steamid].mana > MAGIC_PLAYERS[steamid].maxMana then
        MAGIC_PLAYERS[steamid].mana = MAGIC_PLAYERS[steamid].maxMana
    end
end

-- Fonction pour ajouter des points de compétence
function AddSkillPoints(ply, amount)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then
        InitializeMagicPlayer(ply)
    end
    
    MAGIC_PLAYERS[steamid].skillPoints = MAGIC_PLAYERS[steamid].skillPoints + amount
    
    -- Notification
    ply:ChatPrint("🎓 +" .. amount .. " points de compétence magique !")
    
    -- Sauvegarder
    SaveMagicPlayerData(ply)
end

-- Fonction pour apprendre un sort
function LearnSpell(ply, element, circle, spellIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then
        InitializeMagicPlayer(ply)
    end
    
    -- Vérifier les prérequis
    if not CanLearnSpell(ply, element, circle, spellIndex) then
        return false
    end
    
    -- Vérifier les points de compétence
    if MAGIC_PLAYERS[steamid].skillPoints < 1 then
        ply:ChatPrint("❌ Points de compétence insuffisants !")
        return false
    end
    
    -- Initialiser les structures si nécessaire
    if not MAGIC_PLAYERS[steamid].spells[element] then
        MAGIC_PLAYERS[steamid].spells[element] = {}
    end
    if not MAGIC_PLAYERS[steamid].spells[element][circle] then
        MAGIC_PLAYERS[steamid].spells[element][circle] = {}
    end
    
    -- Apprendre le sort
    MAGIC_PLAYERS[steamid].spells[element][circle][spellIndex] = true
    MAGIC_PLAYERS[steamid].skillPoints = MAGIC_PLAYERS[steamid].skillPoints - 1
    
    -- Obtenir les informations du sort
    local spellInfo = GetSpellInfo(element, circle, spellIndex)
    local elementInfo = GetElementInfo(element)
    
    -- Notification
    ply:ChatPrint("✨ Sort appris : " .. spellInfo.name .. " (" .. elementInfo.name .. ")")
    
    -- Sauvegarder
    SaveMagicPlayerData(ply)
    
    return true
end

-- Fonction pour vérifier si un joueur connaît un sort
function KnowsSpell(ply, element, circle, spellIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return false end
    
    return MAGIC_PLAYERS[steamid].spells[element] and 
           MAGIC_PLAYERS[steamid].spells[element][circle] and 
           MAGIC_PLAYERS[steamid].spells[element][circle][spellIndex]
end

-- Fonction pour lancer un sort
function CastSpell(ply, element, circle, spellIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return false end
    
    -- Vérifier si le joueur connaît le sort
    if not KnowsSpell(ply, element, circle, spellIndex) then
        ply:ChatPrint("❌ Vous ne connaissez pas ce sort !")
        return false
    end
    
    -- Obtenir les informations du sort
    local spellInfo = GetSpellInfo(element, circle, spellIndex)
    if not spellInfo then return false end
    
    -- Calculer le coût en mana
    local circleInfo = GetCircleInfo(circle)
    local manaCost = math.floor(spellInfo.mana_cost * circleInfo.mana_multiplier)
    
    -- Vérifier le mana
    if MAGIC_PLAYERS[steamid].mana < manaCost then
        ply:ChatPrint("❌ Mana insuffisant ! (" .. MAGIC_PLAYERS[steamid].mana .. "/" .. manaCost .. ")")
        return false
    end
    
    -- Vérifier le cooldown
    local cooldownKey = element .. "_" .. circle .. "_" .. spellIndex
    if MAGIC_PLAYERS[steamid].spellCooldowns[cooldownKey] and 
       CurTime() < MAGIC_PLAYERS[steamid].spellCooldowns[cooldownKey] then
        local remaining = MAGIC_PLAYERS[steamid].spellCooldowns[cooldownKey] - CurTime()
        ply:ChatPrint("❌ Sort en cooldown ! (" .. math.ceil(remaining) .. "s)")
        return false
    end
    
    -- Consommer le mana
    MAGIC_PLAYERS[steamid].mana = MAGIC_PLAYERS[steamid].mana - manaCost
    
    -- Définir le cooldown
    MAGIC_PLAYERS[steamid].spellCooldowns[cooldownKey] = CurTime() + 2.0
    
    -- Démarrer la régénération de mana
    MAGIC_PLAYERS[steamid].lastManaRegen = CurTime()
    MAGIC_PLAYERS[steamid].manaRegenDelay = MAGIC_CONFIG.MANA_REGEN_DELAY
    
    -- Lancer l'effet du sort
    ExecuteSpellEffect(ply, element, circle, spellIndex, spellInfo)
    
    -- Notification
    ply:ChatPrint("🔮 " .. spellInfo.name .. " lancé ! (-" .. manaCost .. " mana)")
    
    return true
end

-- Fonction pour exécuter l'effet d'un sort
function ExecuteSpellEffect(ply, element, circle, spellIndex, spellInfo)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local circleInfo = GetCircleInfo(circle)
    local power = math.floor(spellInfo.power * circleInfo.power_multiplier)
    
    -- Appliquer les bonus d'intelligence
    local steamid = ply:SteamID()
    if RPG_PLAYERS[steamid] then
        local intelligence = RPG_PLAYERS[steamid].stats.intelligence
        power = power + (intelligence * 2)
    end
    
    -- Exécuter l'effet selon le type
    if spellInfo.effect == "damage" then
        -- Dégâts directs
        local tr = ply:GetEyeTrace()
        if IsValid(tr.Entity) and tr.Entity:IsPlayer() then
            local dmg = DamageInfo()
            dmg:SetDamage(power)
            dmg:SetAttacker(ply)
            dmg:SetDamageType(DMG_BURN)
            tr.Entity:TakeDamageInfo(dmg)
        end
    elseif spellInfo.effect == "heal" then
        -- Guérison
        ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + power))
    elseif spellInfo.effect == "projectile" then
        -- Projectile
        CreateMagicProjectile(ply, element, power)
    elseif spellInfo.effect == "buff" then
        -- Buff temporaire
        ApplyMagicBuff(ply, element, power, 30)
    elseif spellInfo.effect == "armor" then
        -- Armure temporaire
        ApplyMagicArmor(ply, element, power, 60)
    elseif spellInfo.effect == "explosion" then
        -- Explosion
        CreateMagicExplosion(ply:GetPos(), element, power)
    elseif spellInfo.effect == "wall" then
        -- Mur
        CreateMagicWall(ply, element, power)
    elseif spellInfo.effect == "summon" then
        -- Invocation
        CreateMagicSummon(ply, element, power)
    elseif spellInfo.effect == "aoe" then
        -- Zone d'effet
        CreateMagicAOE(ply, element, power)
    end
    
    -- Effets visuels et sonores
    CreateSpellEffects(ply, element, spellInfo)
end

-- Fonction pour sauvegarder les données magiques
function SaveMagicPlayerData(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return end
    
    local data = {
        mana = MAGIC_PLAYERS[steamid].mana,
        maxMana = MAGIC_PLAYERS[steamid].maxMana,
        skillPoints = MAGIC_PLAYERS[steamid].skillPoints,
        spells = MAGIC_PLAYERS[steamid].spells
    }
    
    file.Write("magic_system/" .. steamid .. ".txt", util.TableToJSON(data))
end

-- Fonction pour charger les données magiques
function LoadMagicPlayerData(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    local filePath = "magic_system/" .. steamid .. ".txt"
    
    if file.Exists(filePath, "DATA") then
        local jsonData = file.Read(filePath, "DATA")
        local data = util.JSONToTable(jsonData)
        
        if data then
            MAGIC_PLAYERS[steamid].mana = data.mana or MAGIC_CONFIG.BASE_MANA
            MAGIC_PLAYERS[steamid].maxMana = data.maxMana or MAGIC_CONFIG.BASE_MANA
            MAGIC_PLAYERS[steamid].skillPoints = data.skillPoints or 0
            MAGIC_PLAYERS[steamid].spells = data.spells or {
                FIRE = {}, WATER = {}, EARTH = {}, AIR = {}, ICE = {}, LIGHTNING = {}
            }
        end
    end
end

-- Événements
hook.Add("PlayerInitialSpawn", "Magic_PlayerSpawn", function(ply)
    InitializeMagicPlayer(ply)
end)

hook.Add("PlayerDisconnected", "Magic_PlayerDisconnect", function(ply)
    if IsValid(ply) then
        SaveMagicPlayerData(ply)
    end
end)

-- Timer pour la régénération de mana
timer.Create("Magic_ManaRegen", 1, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if not IsValid(ply) or not ply:IsPlayer() then continue end
        
        local steamid = ply:SteamID()
        if not MAGIC_PLAYERS[steamid] then continue end
        
        local data = MAGIC_PLAYERS[steamid]
        
        -- Vérifier le délai de régénération
        if data.manaRegenDelay > 0 then
            data.manaRegenDelay = data.manaRegenDelay - 1
            continue
        end
        
        -- Régénérer le mana
        if data.mana < data.maxMana then
            data.mana = math.min(data.maxMana, data.mana + data.manaRegenRate)
        end
    end
end)

-- Hook pour donner des points de compétence lors des montées de niveau
hook.Add("RPG_LevelUp", "Magic_LevelUp", function(ply, newLevel)
    if IsValid(ply) then
        AddSkillPoints(ply, MAGIC_CONFIG.SKILL_POINTS_PER_LEVEL)
    end
end)

print("[Magic System] Système de gestion des joueurs initialisé !")
