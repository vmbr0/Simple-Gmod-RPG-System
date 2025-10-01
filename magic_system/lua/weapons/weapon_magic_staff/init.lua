-- Magic Staff SWEP - Serveur
-- Fonctionnalités serveur du bâton magique

-- Fonction pour lancer le sort actuel
function SWEP:CastCurrentSpell()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    local spell = self:GetCurrentSpell()
    if not spell then
        self.Owner:ChatPrint("❌ Aucun sort sélectionné !")
        return
    end
    
    -- Vérifier le mana
    local steamid = self.Owner:SteamID()
    if not MAGIC_PLAYERS or not MAGIC_PLAYERS[steamid] then
        self.Owner:ChatPrint("❌ Données magiques non trouvées !")
        return
    end
    
    local data = MAGIC_PLAYERS[steamid]
    local circleInfo = GetCircleInfo(spell.circle)
    local manaCost = math.floor(spell.mana_cost * circleInfo.mana_multiplier)
    
    if data.mana < manaCost then
        self.Owner:ChatPrint("❌ Mana insuffisant ! (" .. data.mana .. "/" .. manaCost .. ")")
        return
    end
    
    -- Lancer le sort
    local success = CastSpell(self.Owner, spell.element, spell.circle, spell.spellIndex)
    if success then
        -- Effet visuel du bâton
        self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        self.Owner:SetAnimation(PLAYER_ATTACK1)
        
        -- Son
        self:EmitSound("ambient/energy/spark" .. math.random(1, 6) .. ".wav")
        
        -- Effet de particules
        local effectdata = EffectData()
        effectdata:SetOrigin(self.Owner:GetPos() + self.Owner:GetForward() * 50)
        effectdata:SetMagnitude(1)
        effectdata:SetScale(1)
        util.Effect("MuzzleFlash", effectdata)
        
        -- Notification
        self.Owner:ChatPrint("🔮 " .. spell.name .. " lancé !")
    end
end

-- Fonction pour obtenir le sort actuel
function SWEP:GetCurrentSpell()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return nil end
    
    local steamid = self.Owner:SteamID()
    if not MAGIC_PLAYERS or not MAGIC_PLAYERS[steamid] then return nil end
    
    local learnedSpells = MAGIC_PLAYERS[steamid].spells
    if not learnedSpells or 
       not learnedSpells[self.CurrentElement] or 
       not learnedSpells[self.CurrentElement][self.CurrentCircle] or 
       not learnedSpells[self.CurrentElement][self.CurrentCircle][self.CurrentSpell] then
        return nil
    end
    
    return GetSpellInfo(self.CurrentElement, self.CurrentCircle, self.CurrentSpell)
end

-- Fonction pour changer de sort
function SWEP:NextSpell()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    local steamid = self.Owner:SteamID()
    if not MAGIC_PLAYERS or not MAGIC_PLAYERS[steamid] then return end
    
    local learnedSpells = MAGIC_PLAYERS[steamid].spells
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    
    -- Trouver le prochain sort appris
    local found = false
    local attempts = 0
    
    while not found and attempts < 100 do
        attempts = attempts + 1
        
        self.CurrentSpell = self.CurrentSpell + 1
        if self.CurrentSpell > 2 then
            self.CurrentSpell = 1
            self.CurrentCircle = self.CurrentCircle + 1
            if self.CurrentCircle > 7 then
                self.CurrentCircle = 1
                local currentIndex = 1
                for i, element in ipairs(elements) do
                    if element == self.CurrentElement then
                        currentIndex = i
                        break
                    end
                end
                currentIndex = currentIndex + 1
                if currentIndex > #elements then
                    currentIndex = 1
                end
                self.CurrentElement = elements[currentIndex]
            end
        end
        
        if learnedSpells and 
           learnedSpells[self.CurrentElement] and 
           learnedSpells[self.CurrentElement][self.CurrentCircle] and 
           learnedSpells[self.CurrentElement][self.CurrentCircle][self.CurrentSpell] then
            found = true
        end
    end
    
    self.LastSpellChange = CurTime()
    
    if found then
        local spell = self:GetCurrentSpell()
        if spell then
            self.Owner:ChatPrint("🔮 Sort sélectionné: " .. spell.name)
        end
    else
        self.Owner:ChatPrint("❌ Aucun sort appris !")
    end
end

-- Fonction pour donner le bâton magique
function GiveMagicStaff(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    ply:Give("weapon_magic_staff")
    ply:SelectWeapon("weapon_magic_staff")
    ply:ChatPrint("🔮 Bâton magique reçu !")
end

-- Commande pour donner le bâton
concommand.Add("give_magic_staff", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if IsValid(ply) then
        GiveMagicStaff(ply)
    else
        for _, p in pairs(player.GetAll()) do
            GiveMagicStaff(p)
        end
    end
end)

-- Hook pour donner automatiquement le bâton
hook.Add("PlayerLoadout", "Magic_GiveStaff", function(ply)
    if IsValid(ply) and ply:IsPlayer() then
        timer.Simple(1, function()
            if IsValid(ply) then
                GiveMagicStaff(ply)
            end
        end)
    end
end)

-- Hook pour initialiser le SWEP
hook.Add("Initialize", "Magic_Staff_Init", function()
    print("[Magic System] Bâton magique initialisé !")
end)
