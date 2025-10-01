-- Magic Staff SWEP - Client
-- Fonctionnalités client du bâton magique

-- Fonction pour dessiner l'HUD du bâton
function SWEP:DrawHUD()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    local spell = self:GetCurrentSpell()
    if not spell then
        -- Aucun sort appris
        draw.SimpleText("Aucun sort appris", "DermaLarge", ScrW() / 2, ScrH() - 100, Color(255, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Apprenez des sorts dans l'arbre de compétences (M)", "DermaDefault", ScrW() / 2, ScrH() - 80, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    
    local elementInfo = GetElementInfo(spell.element)
    local circleInfo = GetCircleInfo(spell.circle)
    local manaCost = math.floor(spell.manaCost * circleInfo.mana_multiplier)
    
    -- Fond de l'interface
    draw.RoundedBox(8, ScrW() / 2 - 250, ScrH() - 140, 500, 120, Color(0, 0, 0, 180))
    
    -- Bordure colorée selon l'élément
    draw.RoundedBox(8, ScrW() / 2 - 250, ScrH() - 140, 500, 120, Color(elementInfo.color.r, elementInfo.color.g, elementInfo.color.b, 50))
    
    -- Nom du sort
    draw.SimpleText(spell.name, "DermaLarge", ScrW() / 2, ScrH() - 130, elementInfo.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Élément et cercle
    draw.SimpleText(elementInfo.icon .. " " .. elementInfo.name .. " - Cercle " .. spell.circle, "DermaDefault", ScrW() / 2, ScrH() - 110, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Coût en mana
    local steamid = self.Owner:SteamID()
    local currentMana = 0
    local maxMana = 100
    
    if MAGIC_PLAYER_DATA then
        currentMana = MAGIC_PLAYER_DATA.mana or 0
        maxMana = MAGIC_PLAYER_DATA.maxMana or 100
    end
    
    local manaColor = Color(100, 150, 255)
    if currentMana < manaCost then
        manaColor = Color(255, 100, 100)
    end
    
    draw.SimpleText("Mana: " .. manaCost .. " (Vous: " .. math.floor(currentMana) .. "/" .. maxMana .. ")", "DermaDefault", ScrW() / 2, ScrH() - 90, manaColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Description du sort
    draw.SimpleText(spell.description, "DermaDefault", ScrW() / 2, ScrH() - 70, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Instructions
    draw.SimpleText("Clic gauche: Lancer | Clic droit: Changer | R: Sélectionner", "DermaDefault", ScrW() / 2, ScrH() - 50, Color(150, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Barre de progression du sort
    local progress = (CurTime() - self.LastSpellChange) / 0.5
    if progress < 1 then
        draw.RoundedBox(2, ScrW() / 2 - 200, ScrH() - 30, 400 * progress, 4, Color(255, 255, 255, 100))
    end
end

-- Fonction pour dessiner le modèle du bâton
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
    
    -- Effet de brillance selon l'élément
    local spell = self:GetCurrentSpell()
    if spell then
        local elementInfo = GetElementInfo(spell.element)
        local effectdata = EffectData()
        effectdata:SetOrigin(pos)
        effectdata:SetMagnitude(0.5)
        effectdata:SetScale(0.5)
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
    frame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0, 0, 0, 200))
        draw.RoundedBox(8, 2, 2, w-4, 30, Color(100, 50, 200))
        draw.SimpleText("SÉLECTION DE SORT", "DermaLarge", w/2, 15, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local scrollPanel = vgui.Create("DScrollPanel", frame)
    scrollPanel:Dock(FILL)
    scrollPanel:DockMargin(10, 40, 10, 10)
    
    local learnedSpells = self:GetLearnedSpells()
    local hasSpells = false
    
    for element, circles in pairs(learnedSpells) do
        local elementInfo = GetElementInfo(element)
        if elementInfo then
            local elementPanel = vgui.Create("DCollapse", scrollPanel)
            elementPanel:SetLabel(elementInfo.icon .. " " .. elementInfo.name)
            elementPanel:Dock(TOP)
            elementPanel:DockMargin(5, 5, 5, 5)
            elementPanel.Paint = function(self, w, h)
                draw.RoundedBox(4, 0, 0, w, h, Color(50, 50, 100, 150))
            end
            
            for circle, spells in pairs(circles) do
                for spellIndex, learned in pairs(spells) do
                    if learned then
                        hasSpells = true
                        local spellInfo = GetSpellInfo(element, circle, spellIndex)
                        if spellInfo then
                            local spellButton = vgui.Create("DButton", elementPanel)
                            spellButton:SetText(spellInfo.name .. " (Cercle " .. circle .. ") - " .. spellInfo.mana_cost .. " mana")
                            spellButton:Dock(TOP)
                            spellButton:DockMargin(5, 2, 5, 2)
                            spellButton.Paint = function(self, w, h)
                                local isSelected = self.CurrentElement == element and self.CurrentCircle == circle and self.CurrentSpell == spellIndex
                                local bgColor = isSelected and Color(100, 200, 100, 150) or Color(100, 100, 100, 100)
                                draw.RoundedBox(4, 0, 0, w, h, bgColor)
                            end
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
    
    if not hasSpells then
        local noSpellsLabel = vgui.Create("DLabel", scrollPanel)
        noSpellsLabel:SetText("Aucun sort appris !\nApprenez des sorts dans l'arbre de compétences (M)")
        noSpellsLabel:SetTextColor(Color(255, 100, 100))
        noSpellsLabel:SetFont("DermaLarge")
        noSpellsLabel:SetContentAlignment(5)
        noSpellsLabel:Dock(FILL)
    end
end

-- Fonction pour obtenir les sorts appris
function SWEP:GetLearnedSpells()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return {} end
    
    return MAGIC_PLAYER_DATA and MAGIC_PLAYER_DATA.spells or {}
end

-- Fonction pour obtenir le sort actuel
function SWEP:GetCurrentSpell()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return nil end
    
    local learnedSpells = self:GetLearnedSpells()
    if not learnedSpells[self.CurrentElement] or 
       not learnedSpells[self.CurrentElement][self.CurrentCircle] or 
       not learnedSpells[self.CurrentElement][self.CurrentCircle][self.CurrentSpell] then
        return nil
    end
    
    return GetSpellInfo(self.CurrentElement, self.CurrentCircle, self.CurrentSpell)
end

-- Fonction pour changer de sort
function SWEP:NextSpell()
    if not IsValid(self.Owner) or not self.Owner:IsPlayer() then return end
    
    local learnedSpells = self:GetLearnedSpells()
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
        
        if learnedSpells[self.CurrentElement] and 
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
    end
end

-- Hook pour mettre à jour les données
hook.Add("HUDPaint", "Magic_Staff_HUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or weapon:GetClass() ~= "weapon_magic_staff" then return end
    
    weapon:DrawHUD()
end)
