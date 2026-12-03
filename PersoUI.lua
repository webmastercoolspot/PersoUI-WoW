-- Copyright (c) 2025, Coolspot
-- PersoUI Retail â rÃ©organisÃ© Ã  la sauce PersoUIForever
-- Build : retail-11

local Version = "retail-11"
local ADDON_NAME = "PersoUI"

--==========================================================
-- Configuration (SavedVariables : PersoUIDB)
--==========================================================

local DEFAULTS = {
    -- Barres d'action
    hideActionBar       = true,   -- masque les MainActionBarButtonContainer
    -- Zone ability / bouton extra
    hideZoneAbilityStyle = true, -- cache le style ZoneAbilityFrame et ExtraActionButton1
    -- Focus frame
    hideFocusToT        = true,   -- cache la target-of-target du focus
    -- Barres de statut (XP / prestige PVP / rÃ©putation)
    hideStatusTextures  = true,   -- cache les textures BarFrameTexture
    hideStatusInPvP     = true,   -- cache les barres en arÃ¨ne / BG
    damageMeterWidth    = 235,     -- largeur du DamageMeter
    -- VÃ©hicules
    hideCooldownsInVehicle = true, -- masque les cooldown viewers en vÃ©hicule
    -- Compteur FPS du jeu, sous la minimap
    fpsEnabled   = true,
    fpsOffsetX   = 0,      -- dÃ©calage horizontal / minimap
    fpsOffsetY   = -10,     -- dÃ©calage vertical sous la minimap
    fpsFontSize  = 14,
    -- Bouton social (QuickJoinToastButton) dÃ©plaÃ§able
    socialMovable = false, -- activer le dÃ©placement Ã  la souris
    socialX       = nil,    -- position BOTTOMLEFT / UIParent (capturÃ©e Ã  la 1re session)
    socialY       = nil,
}

local DB -- rempli Ã  ADDON_LOADED, mergÃ© sur les defaults

--==========================================================
-- Barres d'action principales
--==========================================================

local BAR_CONTAINERS = {
    "MainActionBarButtonContainer1",  "MainActionBarButtonContainer2",
    "MainActionBarButtonContainer3",  "MainActionBarButtonContainer4",
    "MainActionBarButtonContainer5",  "MainActionBarButtonContainer6",
    "MainActionBarButtonContainer7",  "MainActionBarButtonContainer8",
    "MainActionBarButtonContainer9",  "MainActionBarButtonContainer10",
    "MainActionBarButtonContainer11", "MainActionBarButtonContainer12",
}

-- Active/dÃ©sactive l'interaction souris (tooltips compris) sur les boutons
-- des barres, pour ne pas avoir de tooltip sur des barres invisibles.
local function SetBarsMouseEnabled(enabled)
    for _, name in ipairs(BAR_CONTAINERS) do
        local f = _G[name]
        if f then
            f:EnableMouse(enabled)
            pcall(function()
                local children = {}
                f:GetChildList(children)
                for _, child in ipairs(children) do
                    if child:IsObjectType("CheckButton")
                       and child.SetMouseMotionEnabled then
                        child:SetMouseMotionEnabled(enabled)
                        child:SetMouseClickEnabled(enabled)
                    end
                end
            end)
        end
    end
end

local function ShowMainMenuBar()
    SetBarsMouseEnabled(true)
    for _, name in ipairs(BAR_CONTAINERS) do
        local f = _G[name]
        if f then f:SetAlpha(1) end
    end
end

local function HideMainMenuBar()
    for _, name in ipairs(BAR_CONTAINERS) do
        local f = _G[name]
        if f then f:SetAlpha(0) end
    end
    SetBarsMouseEnabled(false)
end

local function UpdateMainMenuBar()
    if not DB then return end
    if DB.hideActionBar then
        HideMainMenuBar()
    else
        ShowMainMenuBar()
    end
end

-- Filet de sÃ©curitÃ© : si un tooltip s'ouvre sur un bouton appartenant Ã  un
-- container masquÃ©, on le referme immÃ©diatement.
local tooltipHooked = false
local function HookGameTooltipForHiddenBars()
    if tooltipHooked then return end
    tooltipHooked = true
    hooksecurefunc(GameTooltip, "SetOwner", function(tt, owner)
        if not (DB and DB.hideActionBar and owner and owner.GetParent) then return end
        local p = owner
        for _ = 1, 6 do
            p = p:GetParent()
            if not p then return end
            for _, name in ipairs(BAR_CONTAINERS) do
                if p == _G[name] and p:GetAlpha() < 0.05 then
                    tt:Hide()
                    return
                end
            end
        end
    end)
end

--==========================================================
-- FonctionnalitÃ©s (appliquÃ©es / retirÃ©es selon les options)
--==========================================================

local function ApplyZoneAbilityStyle()
    if not DB then return end
    local alpha = DB.hideZoneAbilityStyle and 0 or 1
    if ZoneAbilityFrame and ZoneAbilityFrame.Style then
        if DB.hideZoneAbilityStyle then
            ZoneAbilityFrame.Style:Hide()
        else
            ZoneAbilityFrame.Style:Show()
        end
    end
    if ExtraActionButton1 and ExtraActionButton1.style then
        if DB.hideZoneAbilityStyle then
            ExtraActionButton1.style:Hide()
        else
            ExtraActionButton1.style:Show()
        end
    end
end

local function ApplyFocusToT()
    if not (DB and FocusFrameToT) then return end
    if DB.hideFocusToT then
        FocusFrameToT:ClearAllPoints()
        FocusFrameToT:Hide()
    else
        FocusFrameToT:Show()
    end
end

local function ApplyStatusBars()
    if not DB then return end
    local texAlpha = DB.hideStatusTextures and 0 or 1
    if MainStatusTrackingBarContainer and MainStatusTrackingBarContainer.BarFrameTexture then
        if DB.hideStatusTextures then
            MainStatusTrackingBarContainer.BarFrameTexture:Hide()
        else
            MainStatusTrackingBarContainer.BarFrameTexture:Show()
        end
        MainStatusTrackingBarContainer.BarFrameTexture:SetAlpha(texAlpha)
    end
    if SecondaryStatusTrackingBarContainer and SecondaryStatusTrackingBarContainer.BarFrameTexture then
        if DB.hideStatusTextures then
            SecondaryStatusTrackingBarContainer.BarFrameTexture:Hide()
        else
            SecondaryStatusTrackingBarContainer.BarFrameTexture:Show()
        end
        SecondaryStatusTrackingBarContainer.BarFrameTexture:SetAlpha(texAlpha)
    end

    -- Barres complÃ¨tes masquÃ©es en arÃ¨ne / BG
    local _, instanceType = IsInInstance()
    local inPvP = (instanceType == "pvp") or (instanceType == "arena")
    if StatusTrackingBarManager then
        if DB.hideStatusInPvP and inPvP then
            StatusTrackingBarManager:Hide()
            StatusTrackingBarManager:SetAlpha(0)
        else
            StatusTrackingBarManager:Show()
            StatusTrackingBarManager:SetAlpha(1)
        end
    end
end

local function ApplyDamageMeter()
    if not (DB and DamageMeter) then return end
    pcall(function() DamageMeter:SetWidth(DB.damageMeterWidth) end)
end

local COOLDOWN_VIEWERS = {
    "UtilityCooldownViewer",
    "BuffIconCooldownViewer",
    "EssentialCooldownViewer",
}

local function ApplyCooldownViewers(inVehicle)
    if not DB then return end
    if not DB.hideCooldownsInVehicle then
        inVehicle = false
    end
    for _, name in ipairs(COOLDOWN_VIEWERS) do
        local f = _G[name]
        if f then f:SetAlpha(inVehicle and 0 or 1) end
    end
end

--==========================================================
-- Compteur FPS du jeu (FramerateFrame) sous la minimap
--==========================================================

local fpsHooked = false
local fpsApplying = false

local function ApplyFPS()
    if not (DB and FramerateFrame) then return end

    if not DB.fpsEnabled then
        -- rend le compteur Ã  son emplacement/Ã©tat par dÃ©faut
        FramerateFrame:SetAlpha(1)
        FramerateFrame:Hide()
        return
    end

    -- Anti-rÃ©cursion : le client peut repositionner la frame
    fpsApplying = true
    FramerateFrame:ClearAllPoints()
    FramerateFrame:SetPoint("TOPRIGHT", Minimap, "BOTTOMRIGHT", DB.fpsOffsetX, DB.fpsOffsetY)
    if FramerateFrame.FramerateText then
        local f = FramerateFrame.FramerateText
        local font = f:GetFont()
        if font then f:SetFont(font, DB.fpsFontSize) end
    end
    FramerateFrame:SetAlpha(1)
    FramerateFrame:Show()
    fpsApplying = false

    if not fpsHooked then
        fpsHooked = true
        hooksecurefunc(FramerateFrame, "SetPoint", function(_, anchorPoint)
            if fpsApplying then return end
            -- si le client repose le compteur ailleurs, on le remet sous la minimap
            if anchorPoint ~= "TOPRIGHT" then
                ApplyFPS()
            end
        end)
    end
end

--==========================================================
-- Bouton social (QuickJoinToastButton) dÃ©plaÃ§able, Ã  la Forever
--==========================================================

local socialHooked = false
local socialApplying = false
local socialDefaultX, socialDefaultY -- position d'origine du client

local function ApplySocialButton()
    if not (DB and QuickJoinToastButton) then return end
    local btn = QuickJoinToastButton

    -- capture la position d'origine (une seule fois, pour le reset)
    if not socialDefaultX then
        socialDefaultX = btn:GetLeft() or 0
        socialDefaultY = btn:GetBottom() or 0
    end
    -- initialise les coordonnÃ©es sauvegardÃ©es Ã  la position d'origine
    if DB.socialX == nil or DB.socialY == nil then
        DB.socialX, DB.socialY = socialDefaultX, socialDefaultY
    end

    if not DB.socialMovable then
        -- drag dÃ©sactivÃ© : on repose le bouton Ã  sa position d'origine
        socialApplying = true
        btn:SetMovable(false)
        btn:RegisterForDrag()
        btn:SetScript("OnDragStart", nil)
        btn:SetScript("OnDragStop", nil)
        if DB.socialX then
            btn:ClearAllPoints()
            btn:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT",
                socialDefaultX, socialDefaultY)
        end
        socialApplying = false
        return
    end

    -- mode dÃ©plaÃ§able : drag & drop Ã  la souris
    btn:SetMovable(true)
    btn:EnableMouse(true)
    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", function(self) self:StartMoving() end)
    btn:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        DB.socialX = self:GetLeft() or socialDefaultX
        DB.socialY = self:GetBottom() or socialDefaultY
    end)

    -- applique la position sauvegardÃ©e
    socialApplying = true
    if DB.socialX and DB.socialY then
        btn:ClearAllPoints()
        btn:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", DB.socialX, DB.socialY)
    end
    socialApplying = false

    -- hook anti-repositionnement (le client replace le bouton)
    if not socialHooked then
        socialHooked = true
        hooksecurefunc(btn, "SetPoint", function(_, point)
            if socialApplying or not DB.socialMovable then return end
            if point ~= "BOTTOMLEFT" and DB.socialX then
                ApplySocialButton()
            end
        end)
    end
end

local function ResetSocialButton()
    if not DB then return end
    DB.socialX = socialDefaultX
    DB.socialY = socialDefaultY
    ApplySocialButton()
end

--==========================================================
-- Hooks grimoire / talents / spÃ©cialisation / mÃ©tiers
--==========================================================

local function HookFrame(f, onShow, onHide)
    if not f then return end
    f:HookScript("OnShow", onShow)
    f:HookScript("OnHide", onHide)
end

local function HookPlayerSpells()
    if not PlayerSpellsFrame then return end
    HookFrame(PlayerSpellsFrame.SpellBookFrame, ShowMainMenuBar, HideMainMenuBar)
    HookFrame(PlayerSpellsFrame.TalentsFrame,   ShowMainMenuBar, HideMainMenuBar)
    HookFrame(PlayerSpellsFrame.SpecFrame,      ShowMainMenuBar, HideMainMenuBar)
end

local function HookProfessions()
    HookFrame(ProfessionsBookFrame, ShowMainMenuBar, HideMainMenuBar)
end

--==========================================================
-- Gestionnaire d'Ã©vÃ©nements
--==========================================================

local frame = CreateFrame("FRAME", "PersoUIFrame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("ACTIONBAR_SHOWGRID")
frame:RegisterEvent("ACTIONBAR_HIDEGRID")
frame:RegisterEvent("UNIT_ENTERED_VEHICLE")
frame:RegisterEvent("UNIT_EXITED_VEHICLE")
frame:RegisterEvent("PLAYER_CAN_GLIDE_CHANGED")

local function eventHandler(self, event, ...)
    local arg1 = ...

    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        -- Merge des SavedVariables sur les defaults (recette Forever)
        if type(PersoUIDB) ~= "table" then PersoUIDB = {} end
        for k, v in pairs(DEFAULTS) do
            if PersoUIDB[k] == nil then PersoUIDB[k] = v end
        end
        DB = PersoUIDB
        return
    end

    if event == "ADDON_LOADED" and arg1 == "Blizzard_PlayerSpells" then
        HookPlayerSpells()
        return
    end

    if event == "ADDON_LOADED" and arg1 == "Blizzard_Professions" then
        HookProfessions()
        return
    end

    if event == "PLAYER_ENTERING_WORLD" then
        DEFAULT_CHAT_FRAME:AddMessage("PersoUI " .. Version .. " loaded.")

        UpdateMainMenuBar()
        ApplyZoneAbilityStyle()
        ApplyFocusToT()
        ApplyStatusBars()
        ApplyDamageMeter()
        ApplyCooldownViewers(UnitInVehicle("player"))
        ApplyFPS()
        ApplySocialButton()

        HookFrame(QuickKeybindFrame,     ShowMainMenuBar, HideMainMenuBar)
        HookFrame(EditModeManagerFrame,  ShowMainMenuBar, HideMainMenuBar)
        HookProfessions()
        return
    end

    if event == "PLAYER_CAN_GLIDE_CHANGED" then
        local _, canGlide = C_PlayerInfo.GetGlidingInfo()
        if canGlide then
            ShowMainMenuBar()
        else
            UpdateMainMenuBar()
        end
        return
    end

    if event == "ACTIONBAR_SHOWGRID" then
        ShowMainMenuBar()
        return
    end

    if event == "ACTIONBAR_HIDEGRID" then
        -- on ne recache que si aucune frame utile n'est ouverte
        local keepShown = false
        if PlayerSpellsFrame and PlayerSpellsFrame:IsShown() then keepShown = true end
        if ProfessionsBookFrame and ProfessionsBookFrame:IsShown() then keepShown = true end
        if QuickKeybindFrame and QuickKeybindFrame:IsShown() then keepShown = true end
        if EditModeManagerFrame and EditModeManagerFrame:IsShown() then keepShown = true end
        if keepShown then ShowMainMenuBar() else UpdateMainMenuBar() end
        return
    end

    if event == "UNIT_ENTERED_VEHICLE" then
        if UnitInVehicle("player") then
            ApplyCooldownViewers(true)
        end
        return
    end

    if event == "UNIT_EXITED_VEHICLE" then
        ApplyCooldownViewers(false)
        return
    end

    if event == "PLAYER_REGEN_ENABLED" then
        -- resync des barres de statut (type d'instance potentiellement changÃ©)
        ApplyStatusBars()
        return
    end
end

frame:HookScript("OnEvent", eventHandler)

--==========================================================
-- Panneau d'options (Ã  la sauce Forever)
--==========================================================

local function MakeCheckbox(parent, label, tooltip, key, onToggle)
    -- Template checkbox retail (BasicCheckBoxTemplate n'existe pas sur retail)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    if cb.Text then
        cb.Text:SetFontObject("GameFontNormal")
        cb.Text:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        cb.Text:SetText(label)
    end
    cb.tooltipText = tooltip
    if DB then cb:SetChecked(DB[key]) end
    cb:SetScript("OnShow", function(self) self:SetChecked(DB[key]) end)
    cb:SetScript("OnClick", function(self)
        DB[key] = self:GetChecked()
        if onToggle then onToggle(DB[key]) end
    end)
    return cb
end

local function MakeSlider(parent, label, key, minV, maxV, step, onChange, formatFunc)
    local s = CreateFrame("Slider", nil, parent, "OptionsSliderTemplate")
    s:SetOrientation("HORIZONTAL")
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(step)
    s:SetObeyStepOnDrag(true)
    if DB then s:SetValue(DB[key] or 0) end
    s:SetScript("OnShow", function(self) self:SetValue(DB[key] or 0) end)
    if s.Text then s.Text:SetText(label) end
    -- masque les libellÃ©s "Faible/ÃlevÃ©e" du template pour Ã©viter le fouillis
    if s.Low then s.Low:Hide() end
    if s.High then s.High:Hide() end
    -- valeur courante, Ã  droite du slider (aucun chevauchement vertical)
    s.Value = s:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    s.Value:SetPoint("LEFT", s, "RIGHT", 12, 0)
    s.Value:SetText(formatFunc and formatFunc(DB and DB[key] or minV) or "")
    s:SetScript("OnValueChanged", function(self, value)
        local v = math.floor(value / step + 0.5) * step
        DB[key] = v
        if formatFunc then self.Value:SetText(formatFunc(v)) end
        if onChange then onChange(v) end
    end)
    s:SetWidth(220)
    return s
end

local function MakeSectionTitle(parent, text)
    local t = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t:SetText(text)
    t:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, -8)
    return t
end

local function BuildOptionsPanel()
    local panel = CreateFrame("Frame", "PersoUIOptionsPanel", UIParent)
    panel.name = ADDON_NAME
    panel:Hide() -- masquÃ© hors des options, sinon il apparaÃ®t par-dessus l'UI au chargement
    -- Ne PAS faire panel:SetAllPoints() ici : le panneau est reparentÃ© et
    -- dimensionnÃ© par le canvas des options retail aprÃ¨s enregistrement.

    -- Conteneur dÃ©filant pour que les options ne dÃ©bordent jamais du cadre
    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -6)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -24, 6)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(600)
    content:SetHeight(10)
    scroll:SetScrollChild(content)
    -- Ã©coute le redimensionnement du panneau par le canvas pour recaler la largeur
    hooksecurefunc(panel, "SetSize", function(self, w)
        if w and w > 24 then
            content:SetWidth(w - 24)
        end
    end)
    -- recalage Ã  l'affichage (le canvas dimensionne parfois via SetAllPoints)
    scroll:SetScript("OnShow", function(self)
        local w = panel:GetWidth()
        if w and w > 24 then content:SetWidth(w - 24) end
        self:SetVerticalScroll(0)
    end)

    local y = -4
    local function nextRow(widget, dy)
        widget:SetPoint("TOPLEFT", content, "TOPLEFT", 10, y)
        y = y - (dy or 34)
    end

    -- Section : Barres d'action
    local t1 = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t1:SetText("Barres d'action")
    nextRow(t1, 28)

    nextRow(MakeCheckbox(content, "Masquer les barres d'action principales",
        "Cache les barres, sauf grimoire, talents, mÃ©tiers, edit mode, keybinds et vol de monture.",
        "hideActionBar", UpdateMainMenuBar), 56)

    -- Section : Interface
    local t2 = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t2:SetText("Interface")
    nextRow(t2, 28)

    nextRow(MakeCheckbox(content, "Masquer le style de la capacitÃ© de zone",
        "Cache l'encadrÃ© de ZoneAbilityFrame et ExtraActionButton1.",
        "hideZoneAbilityStyle", ApplyZoneAbilityStyle), 42)

    nextRow(MakeCheckbox(content, "Masquer la cible de la cible du focus",
        "Cache FocusFrameToT.",
        "hideFocusToT", ApplyFocusToT), 42)

    nextRow(MakeCheckbox(content, "Masquer les textures des barres de statut",
        "Cache les textures d'XP, prestige PVP et rÃ©putation.",
        "hideStatusTextures", ApplyStatusBars), 42)

    nextRow(MakeCheckbox(content, "Masquer les barres de statut en arÃ¨ne / BG",
        "Cache complÃ¨tement les barres de statut en instance PVP.",
        "hideStatusInPvP", ApplyStatusBars), 42)

    nextRow(MakeCheckbox(content, "Masquer les cooldown viewers en vÃ©hicule",
        "Cache Utility/BuffIcon/EssentialCooldownViewer en vÃ©hicule.",
        "hideCooldownsInVehicle"), 42)

    local dmSlider = MakeSlider(content, "Largeur du DamageMeter", "damageMeterWidth",
        100, 500, 5, ApplyDamageMeter, function(v) return tostring(v) end)
    nextRow(dmSlider, 58)

    -- Section : FPS
    local t3 = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t3:SetText("Compteur FPS (du jeu, sous la minimap)")
    nextRow(t3, 28)

    nextRow(MakeCheckbox(content, "Afficher le compteur FPS sous la minimap",
        "Utilise le compteur FPS du jeu (FramerateFrame), repositionnÃ© sous la minimap. Affiche-le aussi avec Ctrl+R.",
        "fpsEnabled", ApplyFPS), 56)

    nextRow(MakeSlider(content, "Position horizontale", "fpsOffsetX",
        -200, 200, 1, ApplyFPS, function(v) return tostring(v) end), 58)

    nextRow(MakeSlider(content, "Position verticale", "fpsOffsetY",
        -200, 50, 1, ApplyFPS, function(v) return tostring(v) end), 58)

    nextRow(MakeSlider(content, "Taille de police", "fpsFontSize",
        8, 24, 1, ApplyFPS, function(v) return tostring(v) end), 58)

    -- Section : Bouton social
    local t4 = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t4:SetText("Bouton social (amis / groupes)")
    nextRow(t4, 28)

    nextRow(MakeCheckbox(content, "Bouton social dÃ©plaÃ§able",
        "Autorise le dÃ©placement du bouton social (QuickJoinToastButton) Ã  la souris : coche, puis fais-le glisser.",
        "socialMovable", ApplySocialButton), 56)

    nextRow(MakeSlider(content, "Position horizontale", "socialX",
        -800, 800, 1, ApplySocialButton, function(v) return tostring(v) end), 58)

    nextRow(MakeSlider(content, "Position verticale", "socialY",
        0, 600, 1, ApplySocialButton, function(v) return tostring(v) end), 58)

    local resetBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    resetBtn:SetSize(200, 22)
    resetBtn:SetText("RÃ©initialiser la position")
    resetBtn:SetScript("OnClick", function()
        ResetSocialButton()
        DEFAULT_CHAT_FRAME:AddMessage("PersoUI : bouton social rÃ©initialisÃ©.")
    end)
    nextRow(resetBtn, 40)

    -- Hauteur totale du contenu pour la ScrollFrame
    content:SetHeight(-y + 10)

    -- Enregistrement dans les options (retail)
    local category = Settings.RegisterCanvasLayoutCategory(panel, "PersoUI", "PersoUI")
    Settings.RegisterAddOnCategory(category)
end

--==========================================================
-- Slash command
--==========================================================

SLASH_PERSOUI1 = "/persoui"
SLASH_PERSOUI2 = "/pui"
SlashCmdList["PERSOUI"] = function(msg)
    msg = (msg or ""):lower():gsub("%s+", "")
    if msg == "options" or msg == "" then
        -- ouvre le panneau d'options PersoUI
        if not Settings.OpenToCategory("PersoUI") then
            InterfaceOptionsFrame_OpenToCategory("PersoUI")
        end
    elseif msg == "fps" then
        if DB then DB.fpsEnabled = not DB.fpsEnabled end
        ApplyFPS()
        DEFAULT_CHAT_FRAME:AddMessage("PersoUI : compteur FPS " ..
            (DB and DB.fpsEnabled and "activÃ©." or "dÃ©sactivÃ©."))
    elseif msg == "bars" then
        if DB then DB.hideActionBar = not DB.hideActionBar end
        UpdateMainMenuBar()
    else
        DEFAULT_CHAT_FRAME:AddMessage("PersoUI : /pui (options), /pui fps, /pui bars")
    end
end

-- CrÃ©ation du panneau dÃ¨s le chargement de l'addon (Settings dispo Ã  ce stade)
local bootFrame = CreateFrame("FRAME")
bootFrame:RegisterEvent("ADDON_LOADED")
bootFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        if type(PersoUIDB) ~= "table" then PersoUIDB = {} end
        for k, v in pairs(DEFAULTS) do
            if PersoUIDB[k] == nil then PersoUIDB[k] = v end
        end
        DB = PersoUIDB
        BuildOptionsPanel()
        HookGameTooltipForHiddenBars()
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
