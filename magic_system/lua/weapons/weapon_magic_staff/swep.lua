-- Magic Staff SWEP
-- SWEP unique pour sélectionner et lancer les sorts

SWEP.PrintName = "Bâton Magique"
SWEP.Author = "Magic System"
SWEP.Instructions = "Clic gauche: Lancer le sort sélectionné\nClic droit: Changer de sort\nR: Ouvrir l'arbre de compétences"
SWEP.Category = "Magie"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Slot = 0
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_staff.mdl"
SWEP.WorldModel = "models/weapons/w_staff.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = true

-- Variables du SWEP
SWEP.CurrentElement = "FIRE"
SWEP.CurrentCircle = 1
SWEP.CurrentSpell = 1
SWEP.SpellList = {}
SWEP.LastSpellChange = 0

-- Fonction pour obtenir les sorts appris du joueur
function SWEP:GetLearnedSpells()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return {} end
    
    local steamid = self.Owner:SteamID()
    if not MAGIC_PLAYERS or not MAGIC_PLAYERS[steamid] then return {} end
    
    return MAGIC_PLAYERS[steamid].spells or {}
end

-- Fonction pour mettre à jour la liste des sorts
function SWEP:UpdateSpellList()
    local learnedSpells = self:GetLearnedSpells()
    self.SpellList = {}
    
    for element, circles in pairs(learnedSpells) do
        for circle, spells in pairs(circles) do
            for spellIndex, learned in pairs(spells) do
                if learned then
                    local spellInfo = GetSpellInfo(element, circle, spellIndex)
                    if spellInfo then
                        table.insert(self.SpellList, {
                            element = element,
                            circle = circle,
                            spellIndex = spellIndex,
                            name = spellInfo.name,
                            manaCost = spellInfo.mana_cost,
                            description = spellInfo.description
                        })
                    end
                end
            end
        end
    end
    
    -- Trier par élément et cercle
    table.sort(self.SpellList, function(a, b)
        if a.element ~= b.element then
            return a.element < b.element
        end
        if a.circle ~= b.circle then
            return a.circle < b.circle
        end
        return a.spellIndex < b.spellIndex
    end)
end

-- Fonction pour obtenir le sort actuel
function SWEP:GetCurrentSpell()
    if #self.SpellList == 0 then return nil end
    
    local currentIndex = ((self.CurrentElement - 1) * 14) + ((self.CurrentCircle - 1) * 2) + self.CurrentSpell
    if currentIndex > #self.SpellList then
        currentIndex = 1
    end
    
    return self.SpellList[currentIndex]
end

-- Fonction pour changer de sort
function SWEP:NextSpell()
    if #self.SpellList == 0 then return end
    
    self.CurrentSpell = self.CurrentSpell + 1
    if self.CurrentSpell > 2 then
        self.CurrentSpell = 1
        self.CurrentCircle = self.CurrentCircle + 1
        if self.CurrentCircle > 7 then
            self.CurrentCircle = 1
            local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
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
    
    self.LastSpellChange = CurTime()
    self:UpdateSpellList()
end

-- Fonction pour lancer le sort actuel
function SWEP:CastCurrentSpell()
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
    local manaCost = math.floor(spell.manaCost * circleInfo.mana_multiplier)
    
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
    end
end

-- Fonction pour afficher l'interface de sélection
function SWEP:ShowSpellSelection()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    -- Créer l'interface de sélection
    local frame = vgui.Create("DFrame")
    frame:SetSize(600, 400)
    frame:Center()
    frame:SetTitle("Sélection de Sort")
    frame:SetDraggable(true)
    frame:ShowCloseButton(true)
    frame:MakePopup()
    
    local scrollPanel = vgui.Create("DScrollPanel", frame)
    scrollPanel:Dock(FILL)
    
    local learnedSpells = self:GetLearnedSpells()
    
    for element, circles in pairs(learnedSpells) do
        local elementInfo = GetElementInfo(element)
        if elementInfo then
            local elementPanel = vgui.Create("DCollapse", scrollPanel)
            elementPanel:SetLabel(elementInfo.icon .. " " .. elementInfo.name)
            elementPanel:Dock(TOP)
            elementPanel:DockMargin(5, 5, 5, 5)
            
            for circle, spells in pairs(circles) do
                for spellIndex, learned in pairs(spells) do
                    if learned then
                        local spellInfo = GetSpellInfo(element, circle, spellIndex)
                        if spellInfo then
                            local spellButton = vgui.Create("DButton", elementPanel)
                            spellButton:SetText(spellInfo.name .. " (Cercle " .. circle .. ") - " .. spellInfo.mana_cost .. " mana")
                            spellButton:Dock(TOP)
                            spellButton:DockMargin(5, 2, 5, 2)
                            spellButton.DoClick = function()
                                self.CurrentElement = element
                                self.CurrentCircle = circle
                                self.CurrentSpell = spellIndex
                                frame:Close()
                                self.Owner:ChatPrint("✅ Sort sélectionné: " .. spellInfo.name)
                            end
                        end
                    end
                end
            end
        end
    end
end

-- Fonction pour afficher les informations du sort
function SWEP:DrawHUD()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    local spell = self:GetCurrentSpell()
    if not spell then
        draw.SimpleText("Aucun sort appris", "DermaLarge", ScrW() / 2, ScrH() - 100, Color(255, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    
    local elementInfo = GetElementInfo(spell.element)
    local circleInfo = GetCircleInfo(spell.circle)
    local manaCost = math.floor(spell.manaCost * circleInfo.mana_multiplier)
    
    -- Fond
    draw.RoundedBox(8, ScrW() / 2 - 200, ScrH() - 120, 400, 100, Color(0, 0, 0, 150))
    
    -- Nom du sort
    draw.SimpleText(spell.name, "DermaLarge", ScrW() / 2, ScrH() - 110, elementInfo.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Élément et cercle
    draw.SimpleText(elementInfo.name .. " - Cercle " .. spell.circle, "DermaDefault", ScrW() / 2, ScrH() - 90, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Coût en mana
    draw.SimpleText("Mana: " .. manaCost, "DermaDefault", ScrW() / 2, ScrH() - 70, Color(100, 150, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Instructions
    draw.SimpleText("Clic gauche: Lancer | Clic droit: Changer | R: Sélectionner", "DermaDefault", ScrW() / 2, ScrH() - 50, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Fonction pour dessiner le modèle
function SWEP:DrawWorldModel()
    if not IsValid(self.Owner) then
        self:DrawModel()
        return
    end
    
    local bone = self.Owner:LookupBone("ValveBiped.Bip01_R_Hand")
    if not bone then
        self:DrawModel()
        return
    end
    
    local matrix = self.Owner:GetBoneMatrix(bone)
    if not matrix then
        self:DrawModel()
        return
    end
    
    local pos = matrix:GetTranslation()
    local ang = matrix:GetAngles()
    
    pos = pos + ang:Forward() * 10 + ang:Right() * 5 + ang:Up() * -5
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 0)
    ang:RotateAroundAxis(ang:Right(), 0)
    
    self:SetModelScale(1.2)
    self:SetPos(pos)
    self:SetAngles(ang)
    self:DrawModel()
end

-- Hooks
function SWEP:Initialize()
    self:SetHoldType("melee")
    self:UpdateSpellList()
end

function SWEP:Deploy()
    self:UpdateSpellList()
    return true
end

function SWEP:PrimaryAttack()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    self:CastCurrentSpell()
    self:SetNextPrimaryFire(CurTime() + 1.0)
end

function SWEP:SecondaryAttack()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    self:NextSpell()
    self:SetNextSecondaryFire(CurTime() + 0.5)
end

function SWEP:Reload()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    self:ShowSpellSelection()
end

function SWEP:Think()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    -- Mettre à jour la liste des sorts si nécessaire
    if CurTime() - self.LastSpellChange > 1 then
        self:UpdateSpellList()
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
