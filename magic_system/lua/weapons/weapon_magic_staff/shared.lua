-- Magic Staff SWEP - Configuration Partagée
-- Configuration partagée entre client et serveur

-- Modèles du bâton magique
MAGIC_STAFF_MODELS = {
    viewmodel = "models/weapons/c_staff.mdl",
    worldmodel = "models/weapons/w_staff.mdl"
}

-- Sons du bâton magique
MAGIC_STAFF_SOUNDS = {
    cast = "ambient/energy/spark",
    select = "buttons/button15.wav",
    error = "buttons/button10.wav"
}

-- Effets visuels du bâton
MAGIC_STAFF_EFFECTS = {
    cast = "MuzzleFlash",
    select = "ThumperDust"
}

-- Configuration de l'interface
MAGIC_STAFF_UI = {
    width = 600,
    height = 400,
    title = "Sélection de Sort"
}

-- Fonction pour obtenir les modèles
function GetMagicStaffModels()
    return MAGIC_STAFF_MODELS
end

-- Fonction pour obtenir les sons
function GetMagicStaffSounds()
    return MAGIC_STAFF_SOUNDS
end

-- Fonction pour obtenir les effets
function GetMagicStaffEffects()
    return MAGIC_STAFF_EFFECTS
end

-- Fonction pour obtenir la configuration UI
function GetMagicStaffUIConfig()
    return MAGIC_STAFF_UI
end
