-- Nicoala Fitness Tracker - V10 (Dropdown Sort, History Window)
-- Author: WeBruxo | For NicoalaTV Hardcore Warrior

-- Removed SHOUT_IDS, we now match by name for future-proofing ranks

-- ── Exercise definitions (key, display, unit, per-event increment, secs-display) ──
local EXERCISES = {
    { key="punches",  abbr="SWING", name="Punches",       unit="",  mult=1,   secsEach=0,  cat="drill"    },
    { key="pushups",  abbr="RS",    name="Push-Ups",      unit="",  mult=1,   secsEach=0,  cat="exercise" },
    { key="hooks",    abbr="HS",    name="Hooks",          unit="",  mult=1,   secsEach=0,  cat="drill"    },
    { key="elbow",    abbr="EXEC",  name="Lead Elbow",     unit="",  mult=1,   secsEach=0,  cat="drill"    },
    { key="crunch",   abbr="DEF",   name="Elevated Plank",        unit="s", mult=1,   secsEach=5,  cat="time"     },
    { key="squats",   abbr="TC",    name="Squats",         unit="",  mult=0.5, secsEach=0,  cat="exercise" },
    { key="lowkick",  abbr="SA",    name="Low Kicks",      unit="",  mult=1,   secsEach=0,  cat="drill"    },
    { key="elbowst",  abbr="REND",  name="Elbow Strikes",  unit="",  mult=1,   secsEach=0,  cat="drill"    },
    { key="sprawls",  abbr="CHG",   name="Forward March Burst",   unit="",  mult=10,  secsEach=0,  cat="exercise" },
    { key="pullups",  abbr="BOW",   name="Pull-Ups",       unit="",  mult=1,   secsEach=0,  cat="exercise" },
    { key="wallsit",  abbr="SHT",   name="Towel Pull-Apart Hold",  unit="s", mult=1,   secsEach=3,  cat="time"     },
    { key="meditate", abbr="RAGE",  name="Meditate",       unit="s", mult=1,   secsEach=20, cat="time"     },
    { key="dist",     abbr="RUN",   name="Run",            unit="m", mult=1,   secsEach=0,  cat="cardio"   },
}

local CLASS_EXERCISE_LABELS = {
    HUNTER = {
        punches = { abbr="SWING", name="Punches" },
        pushups = { abbr="RS", name="Push-Ups" },
        hooks = { abbr="AS", name="Hooks" },
        elbow = { abbr="MB", name="Lead Elbow" },
        crunch = { abbr="CONC", name="Elevated Plank" },
        squats = { abbr="MULTI", name="Squats" },
        lowkick = { abbr="WING", name="Low Kicks" },
        elbowst = { abbr="STING", name="Elbow Strikes" },
        sprawls = { abbr="DIS", name="Forward March Burst" },
        pullups = { abbr="BOW", name="Pull-Ups" },
        wallsit = { abbr="MARK", name="Wall Sit" },
        meditate = { abbr="AOTH", name="Meditate" },
        dist = { abbr="RUN", name="Run" },
    },
}

local function GetClassFileName()
    local _, classFileName = UnitClass("player")
    return classFileName or "WARRIOR"
end

local function GetExerciseLabel(ex)
    local classLabels = CLASS_EXERCISE_LABELS[GetClassFileName()]
    local label = classLabels and classLabels[ex.key]
    return (label and label.abbr) or ex.abbr, (label and label.name) or ex.name
end

local function GetExerciseByKey(key)
    for _, ex in ipairs(EXERCISES) do
        if ex.key == key then return ex end
    end
    return nil
end

-- ── Sort / Filter modes ──────────────────────────────────────
local SORT_MODES = { "bounty", "lowest", "alpha", "drills", "exercise", "time" }
local SORT_LABELS = {
    bounty   = "|cFFFFD700Biggest Bounty|r",
    lowest   = "|cFF88FF88Lowest Bounty|r",
    alpha    = "|cFF55AAFFAlphabetical|r",
    drills   = "|cFFFF8855Drills Only|r",
    exercise = "|cFFAA55FFExercises Only|r",
    time     = "|cFF55FFAATime-Based Only|r",
}
local currentSortIdx = 1

local function GetSortMode()
    return SORT_MODES[currentSortIdx] or "bounty"
end

-- ── Localization (i18n) ──────────────────────────────────────
local LOCALE_ORDER = { "en", "ptBR", "fr", "de", "es" }
local LOCALE_NAMES = {
    en = "English", ptBR = "Portugues (BR)", fr = "Francais", de = "Deutsch", es = "Espanol",
}
local L = {
    en = {
        tip_pay="Pay / Adjust bounties", tip_settings="Settings: spell mappings & quests",
        tip_history="Workout history", tip_sort="Sort / Filter", tip_min="Minimize IRL Bounties",
        tip_options="Options",
        board_suffix="Bounty Board",
        sort_bounty="Biggest Bounty", sort_lowest="Lowest Bounty", sort_alpha="Alphabetical",
        sort_drills="Drills Only", sort_exercise="Exercises Only", sort_time="Time-Based Only",
        no_ex="No exercises in this filter.",
        q_quests="Quests:", q_pending="pending", q_active="active", q_done="done",
        opt_title="IRL Bounties Options", tab_general="General", tab_rates="Rates",
        opt_language="Language", opt_rate="Action -> Bounty rate",
        opt_rate_desc="Multiplier applied to every bounty earned from in-game actions.",
        opt_close="Close", opt_reset="Reset",
    },
    ptBR = {
        tip_pay="Pagar / Ajustar bounties", tip_settings="Configuracoes: magias & quests",
        tip_history="Historico de treinos", tip_sort="Ordenar / Filtrar", tip_min="Minimizar IRL Bounties",
        tip_options="Opcoes",
        board_suffix="Painel de Bounties",
        sort_bounty="Maior Bounty", sort_lowest="Menor Bounty", sort_alpha="Alfabetica",
        sort_drills="So Drills", sort_exercise="So Exercicios", sort_time="So por Tempo",
        no_ex="Nenhum exercicio neste filtro.",
        q_quests="Quests:", q_pending="pendente", q_active="ativa", q_done="feita",
        opt_title="Opcoes do IRL Bounties", tab_general="Geral", tab_rates="Taxas",
        opt_language="Idioma", opt_rate="Taxa acao -> Bounty",
        opt_rate_desc="Multiplicador aplicado a cada bounty ganho por acoes no jogo.",
        opt_close="Fechar", opt_reset="Resetar",
    },
    fr = {
        tip_pay="Payer / Ajuster les primes", tip_settings="Reglages: sorts & quetes",
        tip_history="Historique d'entrainement", tip_sort="Trier / Filtrer", tip_min="Reduire IRL Bounties",
        tip_options="Options",
        board_suffix="Tableau des primes",
        sort_bounty="Plus grande prime", sort_lowest="Plus petite prime", sort_alpha="Alphabetique",
        sort_drills="Drills seulement", sort_exercise="Exercices seulement", sort_time="Base sur le temps",
        no_ex="Aucun exercice dans ce filtre.",
        q_quests="Quetes:", q_pending="en attente", q_active="active", q_done="terminee",
        opt_title="Options IRL Bounties", tab_general="General", tab_rates="Taux",
        opt_language="Langue", opt_rate="Taux action -> prime",
        opt_rate_desc="Multiplicateur applique a chaque prime gagnee en jeu.",
        opt_close="Fermer", opt_reset="Reinitialiser",
    },
    de = {
        tip_pay="Kopfgelder zahlen / anpassen", tip_settings="Einstellungen: Zauber & Quests",
        tip_history="Trainingsverlauf", tip_sort="Sortieren / Filtern", tip_min="IRL Bounties minimieren",
        tip_options="Optionen",
        board_suffix="Kopfgeld-Tafel",
        sort_bounty="Hoechstes Kopfgeld", sort_lowest="Niedrigstes Kopfgeld", sort_alpha="Alphabetisch",
        sort_drills="Nur Drills", sort_exercise="Nur Uebungen", sort_time="Nur zeitbasiert",
        no_ex="Keine Uebungen in diesem Filter.",
        q_quests="Quests:", q_pending="offen", q_active="aktiv", q_done="erledigt",
        opt_title="IRL Bounties Optionen", tab_general="Allgemein", tab_rates="Raten",
        opt_language="Sprache", opt_rate="Aktion -> Kopfgeld-Rate",
        opt_rate_desc="Multiplikator fuer jedes im Spiel verdiente Kopfgeld.",
        opt_close="Schliessen", opt_reset="Zuruecksetzen",
    },
    es = {
        tip_pay="Pagar / Ajustar recompensas", tip_settings="Ajustes: hechizos & misiones",
        tip_history="Historial de entrenamiento", tip_sort="Ordenar / Filtrar", tip_min="Minimizar IRL Bounties",
        tip_options="Opciones",
        board_suffix="Tablero de recompensas",
        sort_bounty="Mayor recompensa", sort_lowest="Menor recompensa", sort_alpha="Alfabetico",
        sort_drills="Solo drills", sort_exercise="Solo ejercicios", sort_time="Solo por tiempo",
        no_ex="No hay ejercicios en este filtro.",
        q_quests="Misiones:", q_pending="pendiente", q_active="activa", q_done="hecha",
        opt_title="Opciones de IRL Bounties", tab_general="General", tab_rates="Tasas",
        opt_language="Idioma", opt_rate="Tasa accion -> recompensa",
        opt_rate_desc="Multiplicador aplicado a cada recompensa ganada en el juego.",
        opt_close="Cerrar", opt_reset="Restablecer",
    },
}
local currentLocale = "en"
local function T(key)
    local loc = L[currentLocale] or L.en
    return loc[key] or L.en[key] or key
end
local function GetSortLabel(mode)
    return T("sort_"..mode)
end

local CLASS_DEFAULT_MAPPINGS = {
    WARRIOR = {
        ["Heroic Strike"] = "hooks",
        ["Execute"]       = "elbow",
        ["Shield Block"]  = "crunch",
        ["Thunder Clap"]  = "squats",
        ["Sunder Armor"]  = "lowkick",
        ["Rend"]          = "elbowst",
        ["Charge"]        = "sprawls",
        ["Bloodrage"]     = "meditate",
        ["Battle Shout"]  = "wallsit",
        ["Commanding Shout"] = "wallsit",
        ["Demoralizing Shout"] = "wallsit",
        ["Piercing Howl"] = "wallsit",
    },
    HUNTER = {
        ["Raptor Strike"]    = "pushups",
        ["Arcane Shot"]      = "hooks",
        ["Aimed Shot"]       = "hooks",
        ["Multi-Shot"]       = "squats",
        ["Serpent Sting"]    = "elbowst",
        ["Concussive Shot"]  = "crunch",
        ["Wing Clip"]        = "lowkick",
        ["Mongoose Bite"]    = "elbow",
        ["Disengage"]        = "sprawls",
        ["Hunter's Mark"]    = "wallsit",
        ["Aspect of the Hawk"] = "meditate",
        ["Auto Shot"]        = "pullups",
        ["Shoot"]            = "pullups",
        ["Shoot Bow"]        = "pullups",
        ["Shoot Crossbow"]   = "pullups",
        ["Shoot Gun"]        = "pullups",
    },
}

local function ResetBountyProgress(db)
    db.game = {}
    db.irl = {}
    db.life = {}
    db.history = {}
    db.achievements = {}

    for _, ex in ipairs(EXERCISES) do
        db.game[ex.key] = 0
        db.irl[ex.key] = 0
        db.life[ex.key] = 0
    end

    -- Clear quests (game-quest tracker + legacy IRL quest) so a fresh
    -- character does not inherit pending/active/done quests.
    db.questTracker = { nextId = 1, entries = {} }
    db.irlQuest = { title = "", key = "pushups", amount = 10, active = false }
    db.irlQuestMigrated = nil
end

-- ── Hardcore Death / New-Character Detection ─────────────────
-- WoW saves data per character NAME (SavedVariablesPerCharacter), so a
-- hardcore character recreated with the same name inherits the dead
-- character's data. Every character has a unique GUID even if the name is
-- reused, so we compare the stored GUID with the live one to detect a fresh
-- character, archive the dead run, and reset progress.
local function ArchiveDeadCharacter(db, reason)
    db.graveyard = db.graveyard or {}

    local snapshot = {
        diedAt      = date and date("%Y-%m-%d %H:%M:%S") or time(),
        name        = (db.customName) or UnitName("player") or "Unknown",
        guid        = db.charGUID,
        classFile   = db.classFileName,
        reason      = reason or "new_character",
        game        = {},
        irl         = {},
        life        = {},
    }
    -- Copy lifetime/owed/paid totals so Legacy Achievements survive deaths.
    for _, ex in ipairs(EXERCISES) do
        snapshot.game[ex.key] = (db.game and db.game[ex.key]) or 0
        snapshot.irl[ex.key]  = (db.irl  and db.irl[ex.key])  or 0
        snapshot.life[ex.key] = (db.life and db.life[ex.key]) or 0
    end

    table.insert(db.graveyard, snapshot)
end

-- Returns true if a reset happened (new character detected).
local function CheckCharacterIdentity(db)
    local liveGUID = UnitGUID("player")
    if not liveGUID then return false end  -- not available yet; try again later

    if not db.charGUID then
        -- First time we ever see a GUID for this saved data: just record it.
        db.charGUID = liveGUID
        return false
    end

    if db.charGUID == liveGUID then
        return false  -- same character, nothing to do
    end

    -- Different GUID under the same name => character was recreated (HC death).
    ArchiveDeadCharacter(db, "new_character")
    ResetBountyProgress(db)
    db.charGUID = liveGUID
    print("|cFFFF5555[IRL Bounties]|r New character detected (hardcore death). " ..
          "Bounties reset. Previous life archived to the graveyard.")
    return true
end

local function ApplyDefaultMappings(db)
    db.mappings = db.mappings or {}

    local classFileName = GetClassFileName()
    local defaults = CLASS_DEFAULT_MAPPINGS[classFileName] or CLASS_DEFAULT_MAPPINGS.WARRIOR
    local previousClass = db.classFileName
    local shouldMigrate = db.classFileName ~= classFileName
    local foreignDefaultsFound = false

    if shouldMigrate then
        for otherClass, classDefaults in pairs(CLASS_DEFAULT_MAPPINGS) do
            if otherClass ~= classFileName then
                for spell, exKey in pairs(classDefaults) do
                    if db.mappings[spell] == exKey then
                        foreignDefaultsFound = true
                        db.mappings[spell] = nil
                    end
                end
            end
        end
    end

    for spell, exKey in pairs(defaults) do
        if shouldMigrate or not db.mappings[spell] then
            db.mappings[spell] = exKey
        end
    end

    if (previousClass and previousClass ~= classFileName) or (not previousClass and classFileName ~= "WARRIOR" and foreignDefaultsFound) then
        ResetBountyProgress(db)
        print("|cFF00FFFF[IRL Bounties]|r Class change detected. Old class bounty progress was reset.")
    end

    db.classFileName = classFileName
end

local function IsRangedShot(spellName)
    return spellName == "Auto Shot"
        or spellName == "Shoot"
        or spellName == "Shoot Bow"
        or spellName == "Shoot Crossbow"
        or spellName == "Shoot Gun"
end

-- ── Achievement Definitions ──────────────────────────────────
local MILESTONES = { 1000, 5000, 10000, 25000, 50000, 100000 }
local ACHIEVEMENT_NAMES = {
    owed = {
        [1000]   = "Bounty Hunter's Ambition",
        [5000]   = "Elite Fitness Contract",
        [10000]  = "The Titan's Challenge",
        [25000]  = "A Mountain of Gains",
        [50000]  = "Unstoppable Momentum",
        [100000] = "The Fitness Singularity",
    },
    paid = {
        [1000]   = "IRL Fitness Initiate",
        [5000]   = "Warrior of the Gym",
        [10000]  = "Physical Excellence",
        [25000]  = "The Unstoppable Athlete",
        [50000]  = "God of Gains",
        [100000] = "Living Legend",
    }
}

local function CheckAchievement(key, value, isPaid)
    if not IRLBountiesDB then return end
    IRLBountiesDB.achievements = IRLBountiesDB.achievements or {}
    
    local typeKey = isPaid and "paid" or "owed"
    local ex = GetExerciseByKey(key)
    local exName = key
    if ex then
        local _
        _, exName = GetExerciseLabel(ex)
    end
    
    for _, milestone in ipairs(MILESTONES) do
        if value >= milestone then
            local achKey = typeKey .. "_" .. key .. "_" .. milestone
            if not IRLBountiesDB.achievements[achKey] then
                IRLBountiesDB.achievements[achKey] = true
                
                local achName = ACHIEVEMENT_NAMES[typeKey][milestone] or "Milestone Reached"
                local msg = string.format("[IRL Bounties] %s achieved: %s (%s %s %s)!", 
                    UnitName("player"), achName, value, exName, isPaid and "completed IRL" or "owed as bounty")
                
                print("|cFFFFFF00[Achievement]|r |cFF00FFFF" .. achName .. "|r Reached!")
                
                if IsInGuild() then
                    SendChatMessage(msg, "GUILD")
                end
            end
        end
    end
end

-- ── Sync Engine ──────────────────────────────────────────────
local SYNC_CHANNEL = "IRLSyncLog"
local syncTimer = 0
local lastSyncStr = ""

-- Hide the sync messages from the UI
ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL", function(self, event, msg)
    if msg and string.find(msg, "^%[IRLSync%]") then
        return true -- block message
    end
    return false
end)

-- ── Main frame ───────────────────────────────────────────────
local MAIN_DEFAULT_WIDTH = 270
local MAIN_DEFAULT_HEIGHT = 340
local MINIMIZED_SIZE = 54
local SaveFramePosition
local BringAddonFrameToFront

local f = CreateFrame("Frame", "IRLBountiesFrame", UIParent, "BackdropTemplate")
f:SetSize(MAIN_DEFAULT_WIDTH, MAIN_DEFAULT_HEIGHT)
f:SetPoint("CENTER", UIParent, "CENTER", 0, 100)
f:SetMovable(true)
f:SetResizable(true)
-- Minimum size so the title bar / buttons never collapse onto the bounties.
if f.SetResizeBounds then
    f:SetResizeBounds(210, 120)
elseif f.SetMinResize then
    f:SetMinResize(210, 120)
end
f:EnableMouse(true)
f:SetFrameStrata("MEDIUM")
if f.SetToplevel then f:SetToplevel(true) end
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", function(self)
    BringAddonFrameToFront(self)
    if not (IRLBountiesDB and IRLBountiesDB.locked) then self:StartMoving() end
end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if IRLBountiesDB then
        if IRLBountiesDB.minimized then
            SaveFramePosition(f, "miniPosX", "miniPosY")
        else
            SaveFramePosition(f, "posX", "posY")
        end
    end
end)
f:SetBackdrop({
    bgFile="Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}
})
f:SetBackdropColor(0,0,0,0.5)

function SaveFramePosition(frame, xKey, yKey)
    if IRLBountiesDB then
        IRLBountiesDB[xKey] = frame:GetLeft()
        IRLBountiesDB[yKey] = frame:GetBottom()
    end
end

local topFrameLevel = 20
function BringAddonFrameToFront(frame)
    if not frame then return end
    topFrameLevel = topFrameLevel + 10
    frame:SetFrameLevel(topFrameLevel)
end

local function MakeAddonPanelInteractive(frame)
    if not frame then return end
    frame:SetFrameStrata("DIALOG")
    if frame.SetToplevel then frame:SetToplevel(true) end
    frame:HookScript("OnMouseDown", BringAddonFrameToFront)
end

local function SetIRLDropdownText(dropdown, text)
    if not dropdown or not text then return end
    UIDropDownMenu_SetText(dropdown, text)

    local dropdownName = dropdown:GetName()
    local textRegion = dropdownName and _G[dropdownName.."Text"]
    if textRegion then
        textRegion:SetText(text)
        textRegion:SetTextColor(1.0, 0.82, 0.0)
    end
end

BringAddonFrameToFront(f)

-- Resize grip
local grip = CreateFrame("Button", nil, f)
grip:SetSize(16,16)
grip:SetPoint("BOTTOMRIGHT",-2,2)
grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
grip:SetScript("OnMouseDown", function(_,btn)
    if btn=="LeftButton" then f:StartSizing("BOTTOMRIGHT") end
end)
grip:SetScript("OnMouseUp", function()
    f:StopMovingOrSizing()
    if IRLBountiesDB then
        IRLBountiesDB.width  = f:GetWidth()
        IRLBountiesDB.height = f:GetHeight()
    end
end)

-- Title
local title = f:CreateFontString(nil,"OVERLAY","GameFontNormal")
title:SetPoint("TOPLEFT",12,-12)
local function UpdateTitle()
    local name = (IRLBountiesDB and IRLBountiesDB.customName) or UnitName("player")
    title:SetText("|cFF00FFFF"..(name or "Nicofisto").."|r |cFFFFD700"..T("board_suffix").."|r")
end

local sep = f:CreateTexture(nil,"ARTWORK")
sep:SetColorTexture(0.3,0.5,1.0,0.5)
sep:SetHeight(1)
sep:SetPoint("TOPLEFT",12,-28)
sep:SetPoint("TOPRIGHT",-12,-28)

-- Gear button
-- Helper: give a header button a distinct icon + a tooltip describing its job.
local function StyleHeaderIcon(btn, iconPath, tooltip, trim)
    btn:SetNormalTexture(iconPath)
    if trim then
        local nt = btn:GetNormalTexture()
        if nt then nt:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    end
    btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    local hl = btn:GetHighlightTexture()
    if hl then hl:SetBlendMode("ADD") end
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(T(tooltip), 1, 0.82, 0)  -- tooltip is an i18n key
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- Pay / adjust bounties  →  coins
local gear = CreateFrame("Button",nil,f)
gear:SetSize(18,18)
gear:SetPoint("TOPRIGHT",-10,-10)
StyleHeaderIcon(gear, "Interface\\GossipFrame\\BankerGossipIcon", "tip_pay", false)

-- Settings (spell mappings & IRL quests)  →  engineering gear
local settingsBtn = CreateFrame("Button", nil, f)
settingsBtn:SetSize(16,16)
settingsBtn:SetPoint("RIGHT", gear, "LEFT", -6, 0)
StyleHeaderIcon(settingsBtn, "Interface\\GossipFrame\\GossipGossipIcon", "tip_settings", false)

-- History (workout log)  →  book
local histBtn = CreateFrame("Button", nil, f)
histBtn:SetSize(16,16)
histBtn:SetPoint("RIGHT", settingsBtn, "LEFT", -6, 0)
StyleHeaderIcon(histBtn, "Interface\\GossipFrame\\TrainerGossipIcon", "tip_history", false)

-- Sort / filter  →  dropdown arrow
local sortBtn = CreateFrame("Button",nil,f)
sortBtn:SetSize(16,16)
sortBtn:SetPoint("RIGHT", histBtn, "LEFT", -6, 0)
StyleHeaderIcon(sortBtn, "Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up", "tip_sort", false)

-- Minimize button
local minBtn = CreateFrame("Button", nil, f)
minBtn:SetSize(16,16)
minBtn:SetPoint("RIGHT", sortBtn, "LEFT", -6, 0)
minBtn:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
minBtn:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
minBtn:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
minBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T("tip_min"))
end)
minBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

title:SetPoint("TOPRIGHT", minBtn, "TOPLEFT", -6, -2)
title:SetJustifyH("LEFT")
-- Keep the title on a single line so it never wraps down over the bounties.
title:SetWordWrap(false)
if title.SetMaxLines then title:SetMaxLines(1) end

-- Sort Dropdown Menu
local sortMenu = CreateFrame("Frame", "IRLBountiesSortMenu", f, "UIDropDownMenuTemplate")
sortMenu:Hide()

local function OnSortClick(self)
    currentSortIdx = self.value
    if IRLBountiesDB then IRLBountiesDB.sortMode = currentSortIdx end
end

local function InitSortMenu(self, level)
    local info = UIDropDownMenu_CreateInfo()
    for i, mode in ipairs(SORT_MODES) do
        info.text = GetSortLabel(mode)
        info.value = i
        info.func = OnSortClick
        info.checked = (i == currentSortIdx)
        UIDropDownMenu_AddButton(info, level)
    end
end
UIDropDownMenu_Initialize(sortMenu, InitSortMenu)

sortBtn:SetScript("OnClick", function(self)
    ToggleDropDownMenu(1, nil, sortMenu, self, 0, 0)
end)

-- Display text (now used ONLY for the quest header lines at the top;
-- the exercise bounties are rendered as clickable rows below it).
local display = f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
display:SetPoint("TOPLEFT",12,-36)
display:SetPoint("TOPRIGHT",f,"TOPRIGHT",-14,-36)
display:SetJustifyH("LEFT")
display:SetJustifyV("TOP")
display:SetSpacing(4)

-- Pool of clickable bounty rows (declared early so ApplyMainFrameMode can hide them).
local rowPool = {}
local ROW_HEIGHT = 16
local FocusExercise  -- forward declaration (assigned later)
local GetBountyRow   -- forward declaration (assigned later)
local FormatNum      -- forward declaration (defined later, used by focus window)

local minimizedButton = CreateFrame("Button", nil, f)
minimizedButton:SetAllPoints(f)
minimizedButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
minimizedButton:RegisterForDrag("LeftButton")
minimizedButton:Hide()

local minimizedIconBg = minimizedButton:CreateTexture(nil, "BACKGROUND")
minimizedIconBg:SetPoint("CENTER")
minimizedIconBg:SetSize(MINIMIZED_SIZE - 8, MINIMIZED_SIZE - 8)
minimizedIconBg:SetTexture("Interface\\Buttons\\UI-Quickslot2")

local minimizedIcon = minimizedButton:CreateTexture(nil, "ARTWORK")
minimizedIcon:SetPoint("CENTER")
minimizedIcon:SetSize(MINIMIZED_SIZE - 22, MINIMIZED_SIZE - 22)
minimizedIcon:SetTexture("Interface\\Icons\\Ability_Hunter_AimedShot")
minimizedIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local minimizedBorder = minimizedButton:CreateTexture(nil, "OVERLAY")
minimizedBorder:SetPoint("CENTER")
minimizedBorder:SetSize(MINIMIZED_SIZE + 2, MINIMIZED_SIZE + 2)
minimizedBorder:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
minimizedBorder:SetBlendMode("ADD")
minimizedBorder:SetVertexColor(0.0, 0.9, 1.0, 0.85)

local minimizedGlow = minimizedButton:CreateTexture(nil, "BACKGROUND")
minimizedGlow:SetPoint("CENTER")
minimizedGlow:SetSize(MINIMIZED_SIZE + 8, MINIMIZED_SIZE + 8)
minimizedGlow:SetTexture("Interface\\Cooldown\\star4")
minimizedGlow:SetVertexColor(0.0, 0.9, 1.0, 0.35)
minimizedGlow:SetBlendMode("ADD")

local minimizedLabel = minimizedButton:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
minimizedLabel:SetPoint("BOTTOM", 0, 6)
minimizedLabel:SetText("|cFFFFD700IRL|r")
minimizedButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Restore IRL Bounties")
end)
minimizedButton:SetScript("OnLeave", function() GameTooltip:Hide() end)

local mainFrameRegions = { title, sep, gear, settingsBtn, histBtn, sortBtn, minBtn, display, grip }

local function SetMainFramePosition(x, y)
    local sw, sh = GetScreenWidth(), GetScreenHeight()
    f:ClearAllPoints()
    f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT",
        math.max(0, math.min(x or 0, sw - MINIMIZED_SIZE)),
        math.max(0, math.min(y or 0, sh - MINIMIZED_SIZE)))
end

local function ApplyMainFrameMode()
    local db = IRLBountiesDB
    local minimized = db and db.minimized

    if minimized then
        if db then
            db.width = db.width or MAIN_DEFAULT_WIDTH
            db.height = db.height or MAIN_DEFAULT_HEIGHT
            if f:GetWidth() > MINIMIZED_SIZE + 1 then
                SaveFramePosition(f, "posX", "posY")
            end
        end

        for _, region in ipairs(mainFrameRegions) do region:Hide() end
        for _, r in ipairs(rowPool) do r:Hide() end
        minimizedButton:Show()
        f:SetResizable(false)
        f:SetBackdrop(nil)
        f:SetSize(MINIMIZED_SIZE, MINIMIZED_SIZE)
        if db and db.miniPosX and db.miniPosY then
            SetMainFramePosition(db.miniPosX, db.miniPosY)
        end
    else
        minimizedButton:Hide()
        for _, region in ipairs(mainFrameRegions) do region:Show() end
        f:SetResizable(true)
        f:SetBackdrop({
            bgFile="Interface\\ChatFrame\\ChatFrameBackground",
            edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
            tile=true, tileSize=16, edgeSize=12,
            insets={left=3,right=3,top=3,bottom=3}
        })
        f:SetBackdropColor(0,0,0,0.5)
        if db then
            f:SetSize(db.width or MAIN_DEFAULT_WIDTH, db.height or MAIN_DEFAULT_HEIGHT)
            if db.posX and db.posY then
                SetMainFramePosition(db.posX, db.posY)
            end
        end
    end
end

local function ToggleMainFrameMinimized()
    if not IRLBountiesDB then return end

    if IRLBountiesDB.minimized then
        SaveFramePosition(f, "miniPosX", "miniPosY")
        IRLBountiesDB.minimized = false
    else
        IRLBountiesDB.width = f:GetWidth()
        IRLBountiesDB.height = f:GetHeight()
        SaveFramePosition(f, "posX", "posY")
        IRLBountiesDB.minimized = true
    end

    if CloseDropDownMenus then CloseDropDownMenus() end
    ApplyMainFrameMode()
end

minBtn:SetScript("OnClick", ToggleMainFrameMinimized)
minimizedButton:SetScript("OnClick", ToggleMainFrameMinimized)
minimizedButton:SetScript("OnDragStart", function()
    if not (IRLBountiesDB and IRLBountiesDB.locked) then f:StartMoving() end
end)
minimizedButton:SetScript("OnDragStop", function()
    f:StopMovingOrSizing()
    SaveFramePosition(f, "miniPosX", "miniPosY")
end)

-- ── Focus Window (single exercise spotlight) ─────────────────
-- Right-clicking a bounty row "focuses" that exercise into this little
-- movable / lockable / minimizable window (punch-o-meter style).
local FOCUS_W, FOCUS_H = 150, 46
local FOCUS_MIN_H = 18          -- collapsed (minimized) bar height: title only
local FOCUS_RESIZE_MIN_W = 120  -- manual-resize minimums (full layout, no overlap)
local FOCUS_RESIZE_MIN_H = 44
local focusFrame = CreateFrame("Frame", "IRLBountiesFocusFrame", UIParent, "BackdropTemplate")
focusFrame:SetSize(FOCUS_W, FOCUS_H)
focusFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
focusFrame:SetFrameStrata("MEDIUM")
focusFrame:SetMovable(true)
focusFrame:SetResizable(true)
focusFrame:EnableMouse(true)
focusFrame:RegisterForDrag("LeftButton")
if focusFrame.SetResizeBounds then
    focusFrame:SetResizeBounds(FOCUS_RESIZE_MIN_W, FOCUS_RESIZE_MIN_H, 320, 160)
elseif focusFrame.SetMinResize then
    focusFrame:SetMinResize(FOCUS_RESIZE_MIN_W, FOCUS_RESIZE_MIN_H)
    if focusFrame.SetMaxResize then focusFrame:SetMaxResize(320, 160) end
end
focusFrame:SetBackdrop({
    bgFile="Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=10,
    insets={left=2,right=2,top=2,bottom=2}
})
focusFrame:SetBackdropColor(0,0,0,0.35)
focusFrame:SetBackdropBorderColor(0.0,0.7,1.0,0.5)
focusFrame:Hide()

local function SaveFocusPosition(xKey, yKey)
    if IRLBountiesDB and IRLBountiesDB.focus then
        IRLBountiesDB.focus[xKey] = focusFrame:GetLeft()
        IRLBountiesDB.focus[yKey] = focusFrame:GetBottom()
    end
end

focusFrame:SetScript("OnDragStart", function(self)
    if not (IRLBountiesDB and IRLBountiesDB.focus and IRLBountiesDB.focus.locked) then
        self:StartMoving()
    end
end)
focusFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if IRLBountiesDB and IRLBountiesDB.focus then SaveFocusPosition("posX","posY") end
end)

-- Title: "[ABBR] Name" (top, single line)
local focusTitle = focusFrame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
focusTitle:SetPoint("TOPLEFT", 7, -5)
focusTitle:SetPoint("RIGHT", focusFrame, "RIGHT", -40, 0)
focusTitle:SetJustifyH("LEFT")
focusTitle:SetWordWrap(false)
if focusTitle.SetMaxLines then focusTitle:SetMaxLines(1) end

-- Big owed number (bottom-left)
local focusBounty = focusFrame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
focusBounty:SetPoint("BOTTOMLEFT", 8, 6)
focusBounty:SetTextColor(1.0, 0.84, 0.0)

-- Compact stats: total + paid (bottom-right)
local focusStats = focusFrame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
focusStats:SetPoint("BOTTOMRIGHT", -8, 7)
focusStats:SetJustifyH("RIGHT")

-- Close button (small)
local focusClose = CreateFrame("Button", nil, focusFrame, "UIPanelCloseButton")
focusClose:SetSize(18,18)
focusClose:SetPoint("TOPRIGHT", 1, 1)

-- Minimize button (tiny)
local focusMin = CreateFrame("Button", nil, focusFrame)
focusMin:SetSize(12,12)
focusMin:SetPoint("RIGHT", focusClose, "LEFT", 0, 0)
focusMin:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
focusMin:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")

-- Lock button (tiny)
local focusLock = CreateFrame("Button", nil, focusFrame)
focusLock:SetSize(11,11)
focusLock:SetPoint("RIGHT", focusMin, "LEFT", -1, 0)
focusLock:SetNormalTexture("Interface\\Buttons\\LockButton-Unlocked-Up")
focusLock:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight","ADD")

-- Resize grip (bottom-right corner)
local focusGrip = CreateFrame("Button", nil, focusFrame)
focusGrip:SetSize(13,13)
focusGrip:SetPoint("BOTTOMRIGHT", -1, 1)
focusGrip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
focusGrip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
focusGrip:SetScript("OnMouseDown", function()
    if not (IRLBountiesDB and IRLBountiesDB.focus and IRLBountiesDB.focus.locked) then
        focusFrame:StartSizing("BOTTOMRIGHT")
    end
end)
focusGrip:SetScript("OnMouseUp", function()
    focusFrame:StopMovingOrSizing()
    if IRLBountiesDB and IRLBountiesDB.focus then
        IRLBountiesDB.focus.w = focusFrame:GetWidth()
        IRLBountiesDB.focus.h = focusFrame:GetHeight()
    end
end)

local function ApplyFocusMode()
    local db = IRLBountiesDB
    if not db or not db.focus then return end
    if db.focus.locked then
        focusLock:SetNormalTexture("Interface\\Buttons\\LockButton-Locked-Up")
    else
        focusLock:SetNormalTexture("Interface\\Buttons\\LockButton-Unlocked-Up")
    end
    if db.focus.minimized then
        focusBounty:Hide(); focusStats:Hide(); focusGrip:Hide()
        focusFrame:SetHeight(FOCUS_MIN_H)
    else
        focusBounty:Show(); focusStats:Show()
        if db.focus.locked then focusGrip:Hide() else focusGrip:Show() end
        local w = math.max(db.focus.w or FOCUS_W, FOCUS_RESIZE_MIN_W)
        local h = math.max(db.focus.h or FOCUS_H, FOCUS_RESIZE_MIN_H)
        focusFrame:SetSize(w, h)
    end
    if db.focus.posX and db.focus.posY then
        focusFrame:ClearAllPoints()
        focusFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.focus.posX, db.focus.posY)
    end
end

local function UpdateFocusWindow(db)
    if not db or not db.focus or not db.focus.shown or not db.focus.key then
        focusFrame:Hide(); return
    end
    local ex = GetExerciseByKey(db.focus.key)
    if not ex then focusFrame:Hide(); return end
    local exAbbr, exName = GetExerciseLabel(ex)
    local g = db.game[ex.key] or 0
    local r = db.irl[ex.key] or 0
    local bounty = math.max(0, g - r)
    local bStr, tStr, pStr
    if ex.secsEach > 0 then
        bStr = FormatNum(bounty * ex.secsEach).."s"; tStr = FormatNum(g * ex.secsEach).."s"; pStr = FormatNum(r * ex.secsEach).."s"
    elseif ex.key == "dist" then
        bStr = FormatNum(math.floor(bounty)).."m"; tStr = FormatNum(math.floor(g)).."m"; pStr = FormatNum(math.floor(r)).."m"
    else
        bStr = FormatNum(bounty); tStr = FormatNum(g); pStr = FormatNum(r)
    end
    focusTitle:SetText("|cFF55AAFF["..exAbbr.."]|r |cFFFFFFFF"..exName.."|r")
    focusBounty:SetText(bStr)
    if bounty > 0 then focusBounty:SetTextColor(1.0, 0.84, 0.0) else focusBounty:SetTextColor(0.53, 1.0, 0.53) end
    focusStats:SetText("|cFF888888T|r "..tStr.."  |cFF88FF88P|r "..pStr)
    if not focusFrame:IsShown() then focusFrame:Show() end
end

focusClose:SetScript("OnClick", function()
    if IRLBountiesDB and IRLBountiesDB.focus then IRLBountiesDB.focus.shown = false end
    focusFrame:Hide()
end)
focusMin:SetScript("OnClick", function()
    local db = IRLBountiesDB
    if not db or not db.focus then return end
    db.focus.minimized = not db.focus.minimized
    ApplyFocusMode()
end)
focusLock:SetScript("OnClick", function()
    local db = IRLBountiesDB
    if not db or not db.focus then return end
    db.focus.locked = not db.focus.locked
    ApplyFocusMode()
end)

-- Assign the forward-declared FocusExercise
FocusExercise = function(key)
    local db = IRLBountiesDB
    if not db or not key then return end
    db.focus = db.focus or {}
    db.focus.key = key
    db.focus.shown = true
    db.focus.minimized = false   -- always open the full window when (re)focusing
    -- First time: dock just above the player frame (always on-screen).
    if not (db.focus.posX and db.focus.posY) then
        focusFrame:ClearAllPoints()
        if PlayerFrame then
            focusFrame:SetPoint("BOTTOMLEFT", PlayerFrame, "TOPLEFT", 12, 12)
        else
            focusFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
    end
    ApplyFocusMode()
    UpdateFocusWindow(db)
    focusFrame:Show()
    focusFrame:Raise()
end

-- Assign the forward-declared GetBountyRow (lazy row factory)
GetBountyRow = function(i)
    local row = rowPool[i]
    if row then return row end
    row = CreateFrame("Button", nil, f)
    row:SetHeight(ROW_HEIGHT)
    row:EnableMouse(true)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    -- Forward left-drag to the main frame so the window stays draggable by its body.
    row:RegisterForDrag("LeftButton")
    row:SetScript("OnDragStart", function()
        if not (IRLBountiesDB and IRLBountiesDB.locked) then
            BringAddonFrameToFront(f)
            f:StartMoving()
        end
    end)
    row:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        if IRLBountiesDB then
            if IRLBountiesDB.minimized then SaveFramePosition(f, "miniPosX", "miniPosY")
            else SaveFramePosition(f, "posX", "posY") end
        end
    end)
    row.hl = row:CreateTexture(nil, "BACKGROUND")
    row.hl:SetAllPoints(row)
    row.hl:SetColorTexture(0.2, 0.6, 1.0, 0.18)
    row.hl:Hide()
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.text:SetPoint("LEFT", row, "LEFT", 0, 0)
    row.text:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(false)
    row:SetScript("OnEnter", function(self)
        if not (IRLBountiesDB and IRLBountiesDB.focus and IRLBountiesDB.focus.key == self.exKey and IRLBountiesDB.focus.shown) then
            self.hl:Show()
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Right-click to focus this exercise")
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self)
        if not (IRLBountiesDB and IRLBountiesDB.focus and IRLBountiesDB.focus.key == self.exKey and IRLBountiesDB.focus.shown) then
            self.hl:Hide()
        end
        GameTooltip:Hide()
    end)
    -- OnMouseUp fires for any mouse button on a mouse-enabled frame (unlike
    -- OnClick, which needs RegisterForClicks). Right mouse = focus the exercise.
    row:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then FocusExercise(self.exKey) end
    end)
    row:SetScript("OnClick", function(self, btn)
        if btn == "RightButton" then FocusExercise(self.exKey) end
    end)
    rowPool[i] = row
    return row
end

-- ── Config panel ─────────────────────────────────────────────
local config = CreateFrame("Frame","IRLBountiesConfigFrame",UIParent,"BackdropTemplate")
config:SetSize(270, 390)
config:SetFrameStrata("MEDIUM")
config:SetBackdrop({
    bgFile="Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}
})
config:SetBackdropColor(0,0,0,0.5)
config:SetMovable(true)
config:EnableMouse(true)
config:RegisterForDrag("LeftButton")
config:SetScript("OnDragStart", config.StartMoving)
config:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if IRLBountiesDB then
        IRLBountiesDB.cfgPosX = self:GetLeft()
        IRLBountiesDB.cfgPosY = self:GetBottom()
    end
end)
config:Hide()
MakeAddonPanelInteractive(config)
config:SetBackdropColor(0,0,0,0.9)

gear:SetScript("OnClick", function()
    if config:IsShown() then
        config:Hide()
    else
        config:ClearAllPoints()
        if IRLBountiesDB and IRLBountiesDB.cfgPosX and IRLBountiesDB.cfgPosY then
            local sw,sh = GetScreenWidth(), GetScreenHeight()
            config:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 
                math.max(0,math.min(IRLBountiesDB.cfgPosX,sw-50)), 
                math.max(0,math.min(IRLBountiesDB.cfgPosY,sh-50)))
        else
            if IRLBountiesHistoryFrame and IRLBountiesHistoryFrame:IsShown() and (not IRLBountiesDB.histPosX) then
                config:SetPoint("TOPRIGHT", IRLBountiesHistoryFrame, "TOPLEFT", -4, 0)
            else
                config:SetPoint("TOPRIGHT", f, "TOPLEFT", -4, 0)
            end
        end
        BringAddonFrameToFront(config)
        config:Show()
    end
end)

local cfgTitle = config:CreateFontString(nil,"OVERLAY","GameFontNormal")
cfgTitle:SetPoint("TOPLEFT",12,-10)
cfgTitle:SetText("|cFF00FFFFPay Your IRL Bounty|r")

local cfgCloseBtn = CreateFrame("Button", nil, config, "UIPanelCloseButton")
cfgCloseBtn:SetSize(24, 24)
cfgCloseBtn:SetPoint("TOPRIGHT", -2, -2)
cfgCloseBtn:SetScript("OnClick", function() config:Hide() end)

local cfgSep = config:CreateTexture(nil,"ARTWORK")
cfgSep:SetColorTexture(0.3,0.5,1.0,0.5)
cfgSep:SetHeight(1)
cfgSep:SetPoint("TOPLEFT",12,-26)
cfgSep:SetPoint("TOPRIGHT",-12,-26)

-- EditBox
local editBox = CreateFrame("EditBox",nil,config,"InputBoxTemplate")
editBox:SetSize(70,22)
editBox:SetPoint("TOPLEFT",12,-36)
editBox:SetAutoFocus(false)
editBox:SetText("0")

local editLabel = config:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
editLabel:SetPoint("LEFT",editBox,"RIGHT",6,0)
editLabel:SetText("|cFFAAAAAAreps / secs / meters|r")

local function MakeBtn(label, w, ox, oy, onClick)
    local btn = CreateFrame("Button",nil,config,"GameMenuButtonTemplate")
    btn:SetSize(w,20)
    btn:SetPoint("TOPLEFT",config,"TOPLEFT",ox,oy)
    btn:SetText(label)
    btn:SetScript("OnClick",onClick)
    return btn
end

-- Update function for History Window (defined further down)
local UpdateHistoryText

local RS = -62  -- row start y
local RH = 24   -- row height

for i,ex in ipairs(EXERCISES) do
    local e = ex
    local eAbbr, eName = GetExerciseLabel(e)
    local y = RS - (i-1)*RH

    -- Pay (IRL done)
    MakeBtn("Pay "..eAbbr, 118, 12, y, function()
        local val = tonumber(editBox:GetText()) or 0
        if val <= 0 then return end
        IRLBountiesDB.irl[e.key]  = (IRLBountiesDB.irl[e.key]  or 0) + val
        IRLBountiesDB.life[e.key] = (IRLBountiesDB.life[e.key] or 0) + val
        
        CheckAchievement(e.key, IRLBountiesDB.irl[e.key], true)
        
        -- Add History
        IRLBountiesDB.history = IRLBountiesDB.history or {}
        local display_val = e.secsEach > 0 and (val * e.secsEach).."s" or (val .. e.unit)
        table.insert(IRLBountiesDB.history, 1, {
            date = date("%b %d, %H:%M"),
            ex = eName,
            amount = display_val
        })
        if #IRLBountiesDB.history > 100 then table.remove(IRLBountiesDB.history) end
        
        if UpdateHistoryText then UpdateHistoryText() end
        
        print("|cFF00FF00[Fitness]|r Paid "..display_val.." → "..e.name)
        editBox:SetText("0")
    end)

    -- +Game (retroactive)
    MakeBtn("+Game "..eAbbr, 110, 140, y, function()
        local val = tonumber(editBox:GetText()) or 0
        if val <= 0 then return end
        IRLBountiesDB.game[e.key] = (IRLBountiesDB.game[e.key] or 0) + val
        IRLBountiesDB.life[e.key] = (IRLBountiesDB.life[e.key] or 0) + val
        print("|cFFFFD100[Fitness]|r Added "..val.." → "..e.name)
        editBox:SetText("0")
    end)
end

local cfgHint = config:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
cfgHint:SetPoint("BOTTOMLEFT",12,10)
cfgHint:SetText("|cFFAAAAAA/fitreset  /fitmin  /fitlock  /fitscale [0.5-2]  /fitname|r")

-- ── History Window ───────────────────────────────────────────
local histFrame = CreateFrame("Frame", "IRLBountiesHistoryFrame", UIParent, "BackdropTemplate")
histFrame:SetSize(220, 310)
histFrame:SetFrameStrata("MEDIUM")
histFrame:SetBackdrop({
    bgFile="Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}
})
histFrame:SetBackdropColor(0,0,0,0.5)
histFrame:SetMovable(true)
histFrame:EnableMouse(true)
histFrame:RegisterForDrag("LeftButton")
histFrame:SetScript("OnDragStart", histFrame.StartMoving)
histFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if IRLBountiesDB then
        IRLBountiesDB.histPosX = self:GetLeft()
        IRLBountiesDB.histPosY = self:GetBottom()
    end
end)
histFrame:Hide()
MakeAddonPanelInteractive(histFrame)
histFrame:SetBackdropColor(0,0,0,0.9)

local histTitle = histFrame:CreateFontString(nil,"OVERLAY","GameFontNormal")
histTitle:SetPoint("TOPLEFT",12,-10)
histTitle:SetText("|cFF00FFFFIRL Training History|r")

local histCloseBtn = CreateFrame("Button", nil, histFrame, "UIPanelCloseButton")
histCloseBtn:SetSize(24, 24)
histCloseBtn:SetPoint("TOPRIGHT", -2, -2)
histCloseBtn:SetScript("OnClick", function() histFrame:Hide() end)

local histSep = histFrame:CreateTexture(nil,"ARTWORK")
histSep:SetColorTexture(0.3,0.5,1.0,0.5)
histSep:SetHeight(1)
histSep:SetPoint("TOPLEFT",12,-26)
histSep:SetPoint("TOPRIGHT",-12,-26)

local scrollFrame = CreateFrame("ScrollFrame", "IRLBountiesHistoryScroll", histFrame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 12, -36)
scrollFrame:SetPoint("BOTTOMRIGHT", -30, 12)

local scrollChild = CreateFrame("Frame", nil, scrollFrame)
scrollChild:SetSize(180, 10)
scrollFrame:SetScrollChild(scrollChild)

local histText = scrollChild:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
histText:SetPoint("TOPLEFT", 0, 0)
histText:SetWidth(180)
histText:SetJustifyH("LEFT")
histText:SetJustifyV("TOP")

UpdateHistoryText = function()
    if not IRLBountiesDB or not IRLBountiesDB.history then return end
    local lines = {}
    for i, h in ipairs(IRLBountiesDB.history) do
        table.insert(lines, "|cFF888888"..h.date.."|r  "..h.amount.."x |cFF55AAFF"..h.ex.."|r")
    end
    if #lines == 0 then
        histText:SetText("|cFF888888No history yet.|r")
    else
        histText:SetText(table.concat(lines, "\n"))
    end
    scrollChild:SetHeight(histText:GetStringHeight() + 20)
end

histBtn:SetScript("OnClick", function()
    if histFrame:IsShown() then
        histFrame:Hide()
    else
        histFrame:ClearAllPoints()
        if IRLBountiesDB and IRLBountiesDB.histPosX and IRLBountiesDB.histPosY then
            local sw,sh = GetScreenWidth(), GetScreenHeight()
            histFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 
                math.max(0,math.min(IRLBountiesDB.histPosX,sw-50)), 
                math.max(0,math.min(IRLBountiesDB.histPosY,sh-50)))
        else
            histFrame:SetPoint("TOPRIGHT", f, "TOPLEFT", -4, 0)
        end
        UpdateHistoryText()
        BringAddonFrameToFront(histFrame)
        histFrame:Show()
    end
end)

-- ── Settings Window (Mappings & Quests) ──────────────────────
local settings = CreateFrame("Frame", "IRLBountiesSettingsFrame", UIParent, "BackdropTemplate")
settings:SetSize(410, 560)
settings:SetFrameStrata("MEDIUM")
settings:SetBackdrop({
    bgFile="Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}
})
settings:SetBackdropColor(0,0,0,0.8)
settings:SetMovable(true)
settings:EnableMouse(true)
settings:RegisterForDrag("LeftButton")
settings:SetScript("OnDragStart", settings.StartMoving)
settings:SetScript("OnDragStop", settings.StopMovingOrSizing)
settings:Hide()
MakeAddonPanelInteractive(settings)
settings:SetBackdropColor(0,0,0,0.94)

local setTitle = settings:CreateFontString(nil,"OVERLAY","GameFontNormal")
setTitle:SetPoint("TOPLEFT",12,-10)
setTitle:SetText("|cFF00FFFFMappings & IRL Quests|r")

local setCloseBtn = CreateFrame("Button", nil, settings, "UIPanelCloseButton")
setCloseBtn:SetSize(24, 24)
setCloseBtn:SetPoint("TOPRIGHT", -2, -2)
setCloseBtn:SetScript("OnClick", function() settings:Hide() end)

local setSep = settings:CreateTexture(nil,"ARTWORK")
setSep:SetColorTexture(0.3,0.5,1.0,0.5)
setSep:SetHeight(1)
setSep:SetPoint("TOPLEFT",12,-26)
setSep:SetPoint("TOPRIGHT",-12,-26)

-- Ability Mapping Section
local mapLabel = settings:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
mapLabel:SetPoint("TOPLEFT", 12, -35)
mapLabel:SetText("|cFFFFFF00Map Spell to Exercise:|r")

local spellInput = CreateFrame("EditBox", "IRLBountiesSpellInput", settings, "InputBoxTemplate")
spellInput:SetSize(120, 20)
spellInput:SetPoint("TOPLEFT", 12, -55)
spellInput:SetAutoFocus(false)
spellInput:SetText("Spell Name")

local exDropdown = CreateFrame("Frame", "IRLBountiesExDropdown", settings, "UIDropDownMenuTemplate")
exDropdown:SetPoint("LEFT", spellInput, "RIGHT", -15, -3)
UIDropDownMenu_SetWidth(exDropdown, 100)

local selectedExKey = "punches"
local function ExDropdown_OnClick(self)
    selectedExKey = self.value
    UIDropDownMenu_SetSelectedValue(exDropdown, self.value)
    UIDropDownMenu_SetText(exDropdown, self.text)
end

UIDropDownMenu_Initialize(exDropdown, function(self, level)
    for _, ex in ipairs(EXERCISES) do
        local _, exName = GetExerciseLabel(ex)
        local info = UIDropDownMenu_CreateInfo()
        info.text = exName
        info.value = ex.key
        info.func = ExDropdown_OnClick
        UIDropDownMenu_AddButton(info, level)
    end
end)
UIDropDownMenu_SetSelectedValue(exDropdown, "punches")
UIDropDownMenu_SetText(exDropdown, "Punches")

local addMapBtn = CreateFrame("Button", nil, settings, "GameMenuButtonTemplate")
addMapBtn:SetSize(60, 20)
addMapBtn:SetPoint("LEFT", exDropdown, "RIGHT", -10, 3)
addMapBtn:SetText("Add")
addMapBtn:SetScript("OnClick", function()
    local name = spellInput:GetText()
    if name == "" or name == "Spell Name" then return end
    IRLBountiesDB.mappings[name] = selectedExKey
    print("|cFF00FF00[Fitness]|r Mapped |cFFFFFF00"..name.."|r to |cFF55AAFF"..selectedExKey.."|r")
    spellInput:SetText("")
end)

-- Mapping List (Scrollable)
local mapListFrame = CreateFrame("Frame", nil, settings, "BackdropTemplate")
mapListFrame:SetSize(310, 130)
mapListFrame:SetPoint("TOPLEFT", 12, -85)
mapListFrame:SetBackdrop({
    bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}
})

local mapScroll = CreateFrame("ScrollFrame", "IRLBountiesMapScroll", mapListFrame, "UIPanelScrollFrameTemplate")
mapScroll:SetPoint("TOPLEFT", 5, -5)
mapScroll:SetPoint("BOTTOMRIGHT", -25, 5)

local mapContent = CreateFrame("Frame", nil, mapScroll)
mapContent:SetSize(260, 10)
mapScroll:SetScrollChild(mapContent)

local mapText = mapContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
mapText:SetPoint("TOPLEFT", 5, -5)
mapText:SetWidth(250)
mapText:SetJustifyH("LEFT")

local function UpdateMapList()
    if not IRLBountiesDB or not IRLBountiesDB.mappings then return end
    local lines = {}
    for spell, exKey in pairs(IRLBountiesDB.mappings) do
        local ex = GetExerciseByKey(exKey)
        local exName = exKey
        if ex then
            local _
            _, exName = GetExerciseLabel(ex)
        end
        table.insert(lines, "|cFF888888"..spell.."|r -> |cFF55AAFF"..exName.."|r")
    end
    table.sort(lines)
    if #lines == 0 then
        mapText:SetText("|cFF888888No custom mappings.|r")
    else
        mapText:SetText(table.concat(lines, "\n"))
    end
    mapContent:SetHeight(mapText:GetStringHeight() + 20)
end

-- Game Quest Tracker Section
local questSep = settings:CreateTexture(nil,"ARTWORK")
questSep:SetColorTexture(0.3,0.5,1.0,0.3)
questSep:SetHeight(1)
questSep:SetPoint("TOPLEFT",12,-225)
questSep:SetPoint("TOPRIGHT",-12,-225)

local questLabel = settings:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
questLabel:SetPoint("TOPLEFT", 12, -235)
questLabel:SetText("|cFFFFFF00Completed Game Quests -> IRL Quests:|r")

local questListFrame = CreateFrame("Frame", nil, settings, "BackdropTemplate")
questListFrame:SetSize(380, 92)
questListFrame:SetPoint("TOPLEFT", 12, -255)
questListFrame:SetBackdrop({
    bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=12,
    insets={left=3,right=3,top=3,bottom=3}
})

local questScroll = CreateFrame("ScrollFrame", "IRLBountiesQuestScroll", questListFrame, "UIPanelScrollFrameTemplate")
questScroll:SetPoint("TOPLEFT", 5, -5)
questScroll:SetPoint("BOTTOMRIGHT", -25, 5)

local questContent = CreateFrame("Frame", nil, questScroll)
questContent:SetSize(335, 10)
questScroll:SetScrollChild(questContent)

local questText = questContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
questText:SetPoint("TOPLEFT", 5, -5)
questText:SetWidth(325)
questText:SetJustifyH("LEFT")
questText:SetJustifyV("TOP")

local questPickInput = CreateFrame("EditBox", "IRLBountiesQuestPickInput", settings, "InputBoxTemplate")
questPickInput:SetSize(36, 20)
questPickInput:SetPoint("TOPLEFT", 14, -355)
questPickInput:SetAutoFocus(false)
questPickInput:SetNumeric(true)
questPickInput:SetText("1")

local questPickLabel = settings:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
questPickLabel:SetPoint("LEFT", questPickInput, "RIGHT", 8, 0)
questPickLabel:SetText("selected quest #")

local questTitleInput = CreateFrame("EditBox", "IRLBountiesQuestTitleInput", settings, "InputBoxTemplate")
questTitleInput:SetSize(350, 20)
questTitleInput:SetPoint("TOPLEFT", 14, -382)
questTitleInput:SetAutoFocus(false)
questTitleInput:SetText("IRL objective")

local questModeDropdown = CreateFrame("Frame", "IRLBountiesQuestModeDropdown", settings, "UIDropDownMenuTemplate")
questModeDropdown:SetPoint("TOPLEFT", -10, -407)
UIDropDownMenu_SetWidth(questModeDropdown, 110)
UIDropDownMenu_SetButtonWidth(questModeDropdown, 130)

local QUEST_MODES = {
    { key = "bounty", text = "Pay Bounty" },
    { key = "custom", text = "Custom Task" },
}
local selectedQuestMode = "bounty"

local function QuestMode_OnClick(self)
    selectedQuestMode = self.value
    UIDropDownMenu_SetSelectedValue(questModeDropdown, self.value)
    UIDropDownMenu_SetText(questModeDropdown, self.text)
end

UIDropDownMenu_Initialize(questModeDropdown, function(self, level)
    for _, mode in ipairs(QUEST_MODES) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = mode.text
        info.value = mode.key
        info.func = QuestMode_OnClick
        UIDropDownMenu_AddButton(info, level)
    end
end)
UIDropDownMenu_SetSelectedValue(questModeDropdown, "bounty")
UIDropDownMenu_SetText(questModeDropdown, "Pay Bounty")

local questExDropdown = CreateFrame("Frame", "IRLBountiesQuestExDropdown", settings, "UIDropDownMenuTemplate")
questExDropdown:SetPoint("LEFT", questModeDropdown, "RIGHT", -12, 0)
UIDropDownMenu_SetWidth(questExDropdown, 105)
UIDropDownMenu_SetButtonWidth(questExDropdown, 125)

local selectedQuestKey = "pushups"
local function QuestDropdown_OnClick(self)
    selectedQuestKey = self.value
    UIDropDownMenu_SetSelectedValue(questExDropdown, self.value)
    UIDropDownMenu_SetText(questExDropdown, self.text)
end

UIDropDownMenu_Initialize(questExDropdown, function(self, level)
    for _, ex in ipairs(EXERCISES) do
        local _, exName = GetExerciseLabel(ex)
        local info = UIDropDownMenu_CreateInfo()
        info.text = exName
        info.value = ex.key
        info.func = QuestDropdown_OnClick
        UIDropDownMenu_AddButton(info, level)
    end
end)

local questAmtInput = CreateFrame("EditBox", "IRLBountiesQuestAmtInput", settings, "InputBoxTemplate")
questAmtInput:SetSize(44, 20)
questAmtInput:SetPoint("LEFT", questExDropdown, "RIGHT", -4, 3)
questAmtInput:SetAutoFocus(false)
questAmtInput:SetNumeric(true)
questAmtInput:SetText("10")

local questStatus = settings:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
questStatus:SetPoint("TOPLEFT", 16, -442)
questStatus:SetWidth(370)
questStatus:SetJustifyH("LEFT")

local selectedQuestEntryId = nil

local function GetQuestExerciseName(key)
    local ex = GetExerciseByKey(key)
    if ex then
        local _, exName = GetExerciseLabel(ex)
        return exName
    end
    return key or "Exercise"
end

local function EnsureQuestTracker(db)
    db.questTracker = db.questTracker or {}
    db.questTracker.nextId = db.questTracker.nextId or 1
    db.questTracker.entries = db.questTracker.entries or {}
    return db.questTracker
end

local function MigrateLegacyIRLQuest(db)
    if db.irlQuestMigrated or not db.irlQuest or not db.irlQuest.active then return end
    local tracker = EnsureQuestTracker(db)
    table.insert(tracker.entries, 1, {
        id = tracker.nextId,
        gameQuestId = nil,
        gameTitle = "Legacy IRL Quest",
        gameCompletedAt = db.irlQuest.createdAt or date("%b %d, %H:%M"),
        status = "assigned",
        mode = "bounty",
        key = db.irlQuest.key or "pushups",
        amount = db.irlQuest.amount or 10,
        irlTitle = db.irlQuest.title or "IRL Quest",
    })
    tracker.nextId = tracker.nextId + 1
    db.irlQuest.active = false
    db.irlQuestMigrated = true
end

local function GetQuestEntryByDisplayIndex(index)
    if not IRLBountiesDB then return nil end
    local tracker = EnsureQuestTracker(IRLBountiesDB)
    return tracker.entries[index]
end

local function GetSelectedQuestEntry()
    local index = tonumber(questPickInput:GetText()) or 1
    return GetQuestEntryByDisplayIndex(index)
end

local function AddTrackedGameQuest(questID, questTitle)
    if not IRLBountiesDB then return end
    local tracker = EnsureQuestTracker(IRLBountiesDB)
    local titleText = questTitle
    if (not titleText or titleText == "") and questID and C_QuestLog and C_QuestLog.GetTitleForQuestID then
        titleText = C_QuestLog.GetTitleForQuestID(questID)
    end
    titleText = titleText or ("Quest #"..tostring(questID or tracker.nextId))

    table.insert(tracker.entries, 1, {
        id = tracker.nextId,
        gameQuestId = questID,
        gameTitle = titleText,
        gameCompletedAt = date("%b %d, %H:%M"),
        status = "pending",
        mode = "bounty",
        key = "pushups",
        amount = 10,
        irlTitle = "",
    })
    tracker.nextId = tracker.nextId + 1
    while #tracker.entries > 50 do table.remove(tracker.entries) end
    selectedQuestEntryId = tracker.entries[1].id
    questPickInput:SetText("1")
    print("|cFF00FFFF[IRL Bounties]|r Game quest tracked: |cFFFFFF00"..titleText.."|r")
end

local function AddQuestHistory(entry)
    IRLBountiesDB.history = IRLBountiesDB.history or {}
    local action
    if entry.mode == "bounty" then
        action = (entry.irlTitle ~= "" and entry.irlTitle or "Paid bounty").." ("..GetQuestExerciseName(entry.key)..")"
    else
        action = entry.irlTitle ~= "" and entry.irlTitle or "Custom IRL task"
    end
    table.insert(IRLBountiesDB.history, 1, {
        date = date("%b %d, %H:%M"),
        ex = "Quest: "..entry.gameTitle.." -> "..action,
        amount = entry.mode == "bounty" and tostring(entry.amount or 0) or "1"
    })
    if #IRLBountiesDB.history > 100 then table.remove(IRLBountiesDB.history) end
end

local function UpdateQuestSettings()
    if not IRLBountiesDB then return end
    local tracker = EnsureQuestTracker(IRLBountiesDB)
    local lines = {}

    for i, entry in ipairs(tracker.entries) do
        local statusColor = entry.status == "done" and "|cFF88FF88Done|r" or (entry.status == "assigned" and "|cFFFFFF00IRL|r" or "|cFFFF8855New|r")
        local irlText = ""
        if entry.status ~= "pending" and entry.irlTitle and entry.irlTitle ~= "" then
            irlText = " -> "..entry.irlTitle
        end
        table.insert(lines, i..". "..statusColor.." |cFF55AAFF"..entry.gameTitle.."|r"..irlText)
    end

    if #lines == 0 then
        questText:SetText("|cFF888888No completed game quests tracked yet.|r")
    else
        questText:SetText(table.concat(lines, "\n"))
    end
    questContent:SetHeight(questText:GetStringHeight() + 20)

    local entry = GetSelectedQuestEntry()
    if entry then
        selectedQuestEntryId = entry.id
        selectedQuestMode = entry.mode or "bounty"
        selectedQuestKey = entry.key or "pushups"
        local modeText = selectedQuestMode == "custom" and "Custom Task" or "Pay Bounty"
        local exName = GetQuestExerciseName(selectedQuestKey)

        UIDropDownMenu_SetSelectedValue(questModeDropdown, selectedQuestMode)
        UIDropDownMenu_SetText(questModeDropdown, modeText)
        UIDropDownMenu_SetSelectedValue(questExDropdown, selectedQuestKey)
        UIDropDownMenu_SetText(questExDropdown, exName)
        questTitleInput:SetText((entry.irlTitle and entry.irlTitle ~= "" and entry.irlTitle) or "IRL objective")
        questAmtInput:SetText(tostring(entry.amount or 10))
        questStatus:SetText("|cFFAAAAAASelected:|r "..entry.gameTitle.." |cFF888888("..(entry.gameCompletedAt or "?")..")|r")
    else
        questStatus:SetText("|cFF888888Complete a WoW quest, then select it here.|r")
    end
end

local selectQuestBtn = CreateFrame("Button", nil, settings, "GameMenuButtonTemplate")
selectQuestBtn:SetSize(70, 20)
selectQuestBtn:SetPoint("LEFT", questPickLabel, "RIGHT", 10, 0)
selectQuestBtn:SetText("Load")
selectQuestBtn:SetScript("OnClick", UpdateQuestSettings)

local assignQuestBtn = CreateFrame("Button", nil, settings, "GameMenuButtonTemplate")
assignQuestBtn:SetSize(92, 22)
assignQuestBtn:SetPoint("TOPLEFT", 16, -490)
assignQuestBtn:SetText("Assign IRL")
assignQuestBtn:SetScript("OnClick", function()
    local entry = GetSelectedQuestEntry()
    if not entry then return end
    local titleText = questTitleInput:GetText()
    if titleText == "" or titleText == "IRL objective" then
        titleText = selectedQuestMode == "custom" and "Custom IRL task" or "Pay bounty"
    end
    entry.irlTitle = titleText
    entry.mode = selectedQuestMode
    entry.key = selectedQuestKey
    entry.amount = tonumber(questAmtInput:GetText()) or 0
    entry.status = "assigned"
    if entry.mode == "bounty" and entry.amount <= 0 then entry.amount = 1 end
    -- Log to history
    IRLBountiesDB.history = IRLBountiesDB.history or {}
    local assignLabel = (entry.irlTitle ~= "" and entry.irlTitle) or "IRL Quest"
    table.insert(IRLBountiesDB.history, 1, {
        date = date("%b %d, %H:%M"),
        ex = "[Assigned] "..entry.gameTitle.." -> "..assignLabel,
        amount = "1"
    })
    if #IRLBountiesDB.history > 100 then table.remove(IRLBountiesDB.history) end
    if UpdateHistoryText then UpdateHistoryText() end
    UpdateQuestSettings()
    print("|cFF00FF00[IRL Quest]|r Assigned IRL objective for: "..entry.gameTitle)
end)

local completeQuestBtn = CreateFrame("Button", nil, settings, "GameMenuButtonTemplate")
completeQuestBtn:SetSize(92, 22)
completeQuestBtn:SetPoint("LEFT", assignQuestBtn, "RIGHT", 8, 0)
completeQuestBtn:SetText("Complete")
completeQuestBtn:SetScript("OnClick", function()
    if not IRLBountiesDB then return end
    local entry = GetSelectedQuestEntry()
    if not entry or entry.status == "done" then return end

    if entry.status == "pending" then
        entry.irlTitle = questTitleInput:GetText()
        if entry.irlTitle == "" or entry.irlTitle == "IRL objective" then entry.irlTitle = "IRL objective" end
        entry.mode = selectedQuestMode
        entry.key = selectedQuestKey
        entry.amount = tonumber(questAmtInput:GetText()) or 1
    end

    if entry.mode == "bounty" then
        local amount = math.max(1, tonumber(entry.amount) or 1)
        IRLBountiesDB.irl[entry.key] = (IRLBountiesDB.irl[entry.key] or 0) + amount
        IRLBountiesDB.life[entry.key] = (IRLBountiesDB.life[entry.key] or 0) + amount
        CheckAchievement(entry.key, IRLBountiesDB.irl[entry.key], true)
    end

    entry.status = "done"
    entry.irlCompletedAt = date("%b %d, %H:%M")
    AddQuestHistory(entry)
    UpdateQuestSettings()
    if UpdateHistoryText then UpdateHistoryText() end
    print("|cFF00FF00[IRL Quest]|r Completed IRL objective for: "..entry.gameTitle)
end)

local manualQuestBtn = CreateFrame("Button", nil, settings, "GameMenuButtonTemplate")
manualQuestBtn:SetSize(88, 22)
manualQuestBtn:SetPoint("LEFT", completeQuestBtn, "RIGHT", 8, 0)
manualQuestBtn:SetText("Add Game")
manualQuestBtn:SetScript("OnClick", function()
    if not IRLBountiesDB then return end
    local titleText = questTitleInput:GetText()
    if titleText == "" or titleText == "IRL objective" then titleText = "Manual Game Quest" end
    AddTrackedGameQuest(nil, titleText)
    UpdateQuestSettings()
end)

local clearDoneQuestBtn = CreateFrame("Button", nil, settings, "GameMenuButtonTemplate")
clearDoneQuestBtn:SetSize(78, 22)
clearDoneQuestBtn:SetPoint("LEFT", manualQuestBtn, "RIGHT", 8, 0)
clearDoneQuestBtn:SetText("Clean")
clearDoneQuestBtn:SetScript("OnClick", function()
    if not IRLBountiesDB then return end
    local tracker = EnsureQuestTracker(IRLBountiesDB)
    for i = #tracker.entries, 1, -1 do
        if tracker.entries[i].status == "done" then table.remove(tracker.entries, i) end
    end
    questPickInput:SetText("1")
    UpdateQuestSettings()
end)

settingsBtn:SetScript("OnClick", function()
    if settings:IsShown() then
        settings:Hide()
    else
        settings:ClearAllPoints()
        if IRLBountiesDB and IRLBountiesDB.setPosX and IRLBountiesDB.setPosY then
            local sw,sh = GetScreenWidth(), GetScreenHeight()
            settings:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 
                math.max(0,math.min(IRLBountiesDB.setPosX,sw-50)), 
                math.max(0,math.min(IRLBountiesDB.setPosY,sh-50)))
        else
            settings:SetPoint("TOPRIGHT", f, "TOPLEFT", -4, 0)
        end
        UpdateMapList()
        UpdateQuestSettings()
        BringAddonFrameToFront(settings)
        settings:Show()
    end
end)

-- Save Settings Position
settings:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if IRLBountiesDB then
        IRLBountiesDB.setPosX = self:GetLeft()
        IRLBountiesDB.setPosY = self:GetBottom()
    end
end)


-- ── Tracking engine ──────────────────────────────────────────
local lastX, lastY, lastMap
local pendingCompletedQuestTitle

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGOUT")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
f:RegisterEvent("QUEST_COMPLETE")
f:RegisterEvent("QUEST_TURNED_IN")

f:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "IRLBounties" then
        IRLBountiesDB = IRLBountiesDB or {}
        local db = IRLBountiesDB
        db.game = db.game or {}
        db.irl  = db.irl  or {}
        db.life = db.life or {}
        db.history = db.history or {}
        db.achievements = db.achievements or {}

        for _,ex in ipairs(EXERCISES) do
            db.game[ex.key] = db.game[ex.key] or 0
            db.irl[ex.key]  = db.irl[ex.key]  or 0
            db.life[ex.key] = db.life[ex.key] or 0
        end

        db.locked   = db.locked or false
        db.scale    = db.scale  or 1.0
        db.width    = db.width  or MAIN_DEFAULT_WIDTH
        db.height   = db.height or MAIN_DEFAULT_HEIGHT
        db.sortMode = db.sortMode or 1
        db.minimized = db.minimized or false
        currentSortIdx = db.sortMode

        ApplyDefaultMappings(db)
        db.irlQuest = db.irlQuest or { title = "", key = "pushups", amount = 10, active = false }
        EnsureQuestTracker(db)
        MigrateLegacyIRLQuest(db)
        
        -- Make sure we don't load an invalid index if we removed one
        if not SORT_MODES[currentSortIdx] then currentSortIdx = 1 end

        db.focus = db.focus or { key = nil, shown = false, locked = false, minimized = false }
        db.locale = db.locale or "en"
        if not L[db.locale] then db.locale = "en" end
        currentLocale = db.locale
        db.rate = db.rate or 1.0

        UpdateTitle()
        f:SetScale(db.scale)
        ApplyMainFrameMode()
        -- Restore the focus spotlight window if it was open last session.
        if db.focus.shown and db.focus.key then
            ApplyFocusMode()
            UpdateFocusWindow(db)
        else
            focusFrame:Hide()
        end
        print("|cFF00FFFF[IRL Bounties V11]|r Class mappings and quests online!")

    elseif event == "PLAYER_LOGOUT" then
        if IRLBountiesDB then
            if IRLBountiesDB.minimized then
                SaveFramePosition(f, "miniPosX", "miniPosY")
            else
                IRLBountiesDB.width = f:GetWidth()
                IRLBountiesDB.height = f:GetHeight()
                SaveFramePosition(f, "posX", "posY")
            end
        end

    elseif event == "PLAYER_ENTERING_WORLD" then
        if IRLBountiesDB then
            if CheckCharacterIdentity(IRLBountiesDB) then
                UpdateTitle()  -- board refreshes itself via OnUpdate (0.5s)
            end
        end
        JoinChannelByName(SYNC_CHANNEL)

    elseif event == "QUEST_COMPLETE" then
        if GetTitleText then
            pendingCompletedQuestTitle = GetTitleText()
        end

    elseif event == "QUEST_TURNED_IN" then
        local questID = arg1
        AddTrackedGameQuest(questID, pendingCompletedQuestTitle)
        pendingCompletedQuestTitle = nil
        if settings:IsShown() then UpdateQuestSettings() end

    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        local _, sub, _, sourceGUID, _, _, _, _, _, _, _, spellID, spellName = CombatLogGetCurrentEventInfo()
        if sourceGUID ~= UnitGUID("player") then return end
        local db = IRLBountiesDB
        if not db then return end

        local rate = db.rate or 1  -- action -> bounty rate multiplier

        local function AddMappedBounty(mapping)
            local ex = GetExerciseByKey(mapping)
            if ex then
                db.game[mapping] = (db.game[mapping] or 0) + ex.mult * rate
                db.life[mapping] = (db.life[mapping] or 0) + ex.mult * rate

                local bounty = math.max(0, db.game[mapping] - (db.irl[mapping] or 0))
                CheckAchievement(mapping, bounty, false)
                CheckAchievement(mapping, (db.irl[mapping] or 0), true)
            end
        end

        if sub == "SWING_DAMAGE" then
            db.game.punches = (db.game.punches or 0) + rate
            db.life.punches = (db.life.punches or 0) + rate
            
            local bounty = math.max(0, db.game.punches - (db.irl.punches or 0))
            CheckAchievement("punches", bounty, false)
            CheckAchievement("punches", (db.irl.punches or 0), true)

        elseif sub == "SPELL_CAST_SUCCESS" and spellName and not IsRangedShot(spellName) then
            local mapping = db.mappings[spellName]
            if mapping then
                AddMappedBounty(mapping)
            end

        elseif (sub == "RANGE_DAMAGE" or sub == "RANGE_MISSED") and IsRangedShot(spellName) then
            local mapping = db.mappings[spellName] or db.mappings["Auto Shot"] or "pullups"
            if mapping then
                AddMappedBounty(mapping)
            end
        end

    end
end)

function FormatNum(n)
    if n >= 1000000 then
        return string.format("%.1fm", n / 1000000):gsub("%.0m", "m")
    end
    
    local intPart = math.floor(n)
    local fracPart = n - intPart
    local formatted = tostring(intPart)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        if k == 0 then break end
    end
    
    if fracPart > 0 then
        return formatted .. string.format("%.1f", fracPart):sub(2)
    end
    return formatted
end

-- ── OnUpdate: distance + display (0.5s throttle) ─────────────
f:SetScript("OnUpdate", function(self, elapsed)
    self.timer = (self.timer or 0) + elapsed
    if self.timer < 0.5 or not IRLBountiesDB then return end
    self.timer = 0
    local db = IRLBountiesDB

    -- Distance tracking
    local mapID = C_Map.GetBestMapForUnit("player")
    if mapID then
        local pos = C_Map.GetPlayerMapPosition(mapID,"player")
        if pos then
            local x,y = pos:GetXY()
            if lastX and lastMap == mapID then
                local d = math.sqrt((x-lastX)^2+(y-lastY)^2)*1000
                if d > 0 and d < 100 then
                    db.game.dist = (db.game.dist or 0) + (d/10)
                    db.life.dist = (db.life.dist or 0) + (d/10)
                end
            end
            lastX,lastY,lastMap = x,y,mapID
        end
    end

    -- Build sorted/filtered exercise list
    local mode = GetSortMode()
    local sorted = {}
    for _,ex in ipairs(EXERCISES) do
        local g = db.game[ex.key] or 0
        local r = db.irl[ex.key]  or 0
        local l = db.life[ex.key] or 0
        local bounty = math.max(0, g - r)
        local include = true

        -- Category filters
        if     mode == "drills"   and ex.cat ~= "drill"    then include = false
        elseif mode == "exercise" and ex.cat ~= "exercise" then include = false
        elseif mode == "time"     and (ex.cat ~= "time" and ex.cat ~= "cardio") then include = false
        end

        if include then
            table.insert(sorted, { ex=ex, bounty=bounty, game=g, life=l })
        end
    end

    -- Apply sort
    if mode == "bounty" then
        table.sort(sorted, function(a,b) return a.bounty > b.bounty end)
    elseif mode == "lowest" then
        table.sort(sorted, function(a,b) return a.bounty < b.bounty end)
    elseif mode == "alpha" then
        table.sort(sorted, function(a,b)
            local _, aName = GetExerciseLabel(a.ex)
            local _, bName = GetExerciseLabel(b.ex)
            return aName < bName
        end)
    end
    -- drills/exercise/time keep the natural order, just filtered

  if db.minimized then
    for i = 1, #rowPool do rowPool[i]:Hide() end
  else
    -- Header lines (quest summary + active IRL quests) go in the FontString.
    local headerLines = {}
    local tracker = EnsureQuestTracker(db)
    local pendingGameQuests = 0
    local assignedIRLQuests = 0
    local doneIRLQuests = 0
    for _, entry in ipairs(tracker.entries) do
        if entry.status == "pending" then
            pendingGameQuests = pendingGameQuests + 1
        elseif entry.status == "assigned" then
            assignedIRLQuests = assignedIRLQuests + 1
        elseif entry.status == "done" then
            doneIRLQuests = doneIRLQuests + 1
        end
    end
    if pendingGameQuests > 0 or assignedIRLQuests > 0 or doneIRLQuests > 0 then
        table.insert(headerLines, "|cFFFFFF00"..T("q_quests").."|r "..pendingGameQuests.." "..T("q_pending").." |cFF888888/|r "..assignedIRLQuests.." "..T("q_active").." |cFF88FF88/|r "..doneIRLQuests.." "..T("q_done").."|r")
    end
    -- Active IRL quests: one highlighted line per assigned entry
    for _, entry in ipairs(tracker.entries) do
        if entry.status == "assigned" then
            local questLine
            if entry.mode == "bounty" then
                local ex = GetExerciseByKey(entry.key)
                local exAbbr = entry.key
                local exName = entry.key
                if ex then exAbbr, exName = GetExerciseLabel(ex) end
                local amtStr
                if ex and ex.secsEach > 0 then
                    amtStr = ((entry.amount or 1) * ex.secsEach).."s "
                else
                    amtStr = tostring(entry.amount or 1).."x "
                end
                local label = (entry.irlTitle and entry.irlTitle ~= "" and entry.irlTitle) or exName
                questLine = "|cFFFF8C00>> IRL Quest:|r |cFF55AAFF["..exAbbr.."]|r "..amtStr..label
            else
                questLine = "|cFFFF8C00>> IRL Quest:|r "..(entry.irlTitle and entry.irlTitle ~= "" and entry.irlTitle or "Custom Task")
            end
            table.insert(headerLines, questLine)
        end
    end
    display:SetText(table.concat(headerLines, "\n"))
    local headerH = (#headerLines > 0) and (display:GetStringHeight() + 6) or 0

    -- Exercise bounties: one clickable row each (right-click to focus).
    local focusKey = db.focus and db.focus.shown and db.focus.key
    local frameH = f:GetHeight()
    local startY = -34 - headerH
    local rowIndex = 0
    for _, item in ipairs(sorted) do
        local ex = item.ex
        local bounty = item.bounty
        local total = item.game

        local bStr, tStr
        if ex.secsEach > 0 then
            bStr = FormatNum(bounty * ex.secsEach).."s"
            tStr = FormatNum(total * ex.secsEach).."s"
        elseif ex.key == "dist" then
            bStr = FormatNum(math.floor(bounty)).."m"
            tStr = FormatNum(math.floor(total)).."m"
        else
            bStr = FormatNum(bounty)
            tStr = FormatNum(total)
        end

        local exAbbr, exName = GetExerciseLabel(ex)
        local tag    = "|cFF55AAFF["..exAbbr.."]|r"
        local bColor = (bounty > 0) and "|cFFFFD700" or "|cFF88FF88"

        rowIndex = rowIndex + 1
        local row = GetBountyRow(rowIndex)
        local yTop = startY - (rowIndex - 1) * ROW_HEIGHT
        if -yTop > frameH - 16 then
            row:Hide()  -- below the visible area
        else
            row.exKey = ex.key
            row.text:SetText(tag.." "..exName.."  "..bColor..bStr.."|r |cFF888888/ "..tStr.."|r")
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", f, "TOPLEFT", 12, yTop)
            row:SetPoint("RIGHT", f, "RIGHT", -14, 0)
            if focusKey == ex.key then row.hl:Show() else row.hl:Hide() end
            row:Show()
        end
    end
    for i = rowIndex + 1, #rowPool do rowPool[i]:Hide() end
    if rowIndex == 0 and #headerLines == 0 then
        display:SetText("|cFF888888"..T("no_ex").."|r")
    end
  end

    -- Keep the focus spotlight window in sync.
    UpdateFocusWindow(db)

    -- ── Broadcast to Visualizer (every 2 seconds if changed) ──
    syncTimer = syncTimer + elapsed
    if syncTimer >= 2.0 then
        syncTimer = 0
        local syncParts = {}
        for _, item in ipairs(sorted) do
            local ex = item.ex
            local bStr
            if ex.secsEach > 0 then
                bStr = FormatNum(item.bounty * ex.secsEach).."s"
            elseif ex.key == "dist" then
                bStr = FormatNum(math.floor(item.bounty)).."m"
            else
                bStr = FormatNum(item.bounty)
            end
            local exAbbr, exName = GetExerciseLabel(ex)
            table.insert(syncParts, exAbbr.."|"..exName.."|"..bStr)
        end
        
        local syncStr = table.concat(syncParts, "^")
        if syncStr ~= lastSyncStr then
            local chanID = GetChannelName(SYNC_CHANNEL)
            if chanID and chanID > 0 then
                SendChatMessage("[IRLSync] " .. syncStr, "CHANNEL", nil, chanID)
                lastSyncStr = syncStr
            end
        end
    end
end)

-- ── Slash commands ────────────────────────────────────────────
-- ── Options window (tabbed: General / Rates) ─────────────────
local optFrame = CreateFrame("Frame", "IRLBountiesOptionsFrame", UIParent, "BackdropTemplate")
optFrame:SetSize(330, 220)
optFrame:SetPoint("CENTER")
optFrame:SetFrameStrata("DIALOG")
optFrame:SetMovable(true)
optFrame:EnableMouse(true)
optFrame:RegisterForDrag("LeftButton")
optFrame:SetScript("OnDragStart", optFrame.StartMoving)
optFrame:SetScript("OnDragStop", optFrame.StopMovingOrSizing)
optFrame:SetBackdrop({
    bgFile="Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true, tileSize=16, edgeSize=14,
    insets={left=4,right=4,top=4,bottom=4}
})
optFrame:SetBackdropColor(0,0,0,0.9)
optFrame:Hide()
MakeAddonPanelInteractive(optFrame)

local optTitle = optFrame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
optTitle:SetPoint("TOP", 0, -12)

local optClose = CreateFrame("Button", nil, optFrame, "UIPanelCloseButton")
optClose:SetPoint("TOPRIGHT", 2, 2)
optClose:SetScript("OnClick", function() optFrame:Hide() end)

local tabGen = CreateFrame("Button", nil, optFrame, "UIPanelButtonTemplate")
tabGen:SetSize(140, 22)
tabGen:SetPoint("TOPLEFT", 14, -40)
local tabRate = CreateFrame("Button", nil, optFrame, "UIPanelButtonTemplate")
tabRate:SetSize(140, 22)
tabRate:SetPoint("LEFT", tabGen, "RIGHT", 6, 0)

local genPanel = CreateFrame("Frame", nil, optFrame)
genPanel:SetPoint("TOPLEFT", 16, -72)
genPanel:SetPoint("BOTTOMRIGHT", -16, 14)
local ratePanel = CreateFrame("Frame", nil, optFrame)
ratePanel:SetPoint("TOPLEFT", 16, -72)
ratePanel:SetPoint("BOTTOMRIGHT", -16, 14)
ratePanel:Hide()

-- General tab: language
local langLabel = genPanel:CreateFontString(nil,"OVERLAY","GameFontNormal")
langLabel:SetPoint("TOPLEFT", 0, -6)
local langDrop = CreateFrame("Frame", "IRLBountiesLangDropdown", genPanel, "UIDropDownMenuTemplate")
langDrop:SetPoint("TOPLEFT", -16, -24)
UIDropDownMenu_SetWidth(langDrop, 170)

-- Rates tab: action -> bounty multiplier
local rateLabel = ratePanel:CreateFontString(nil,"OVERLAY","GameFontNormal")
rateLabel:SetPoint("TOPLEFT", 0, -6)
local rateDesc = ratePanel:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
rateDesc:SetPoint("TOPLEFT", 0, -26)
rateDesc:SetPoint("RIGHT", ratePanel, "RIGHT", 0, 0)
rateDesc:SetJustifyH("LEFT")
rateDesc:SetTextColor(0.8,0.8,0.8)
local rateValue = ratePanel:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
rateValue:SetPoint("TOP", 0, -64)
rateValue:SetTextColor(1.0,0.84,0.0)
local rateMinus = CreateFrame("Button", nil, ratePanel, "UIPanelButtonTemplate")
rateMinus:SetSize(34, 26)
rateMinus:SetPoint("RIGHT", rateValue, "LEFT", -18, 0)
rateMinus:SetText("-")
local ratePlus = CreateFrame("Button", nil, ratePanel, "UIPanelButtonTemplate")
ratePlus:SetSize(34, 26)
ratePlus:SetPoint("LEFT", rateValue, "RIGHT", 18, 0)
ratePlus:SetText("+")
local rateReset = CreateFrame("Button", nil, ratePanel, "UIPanelButtonTemplate")
rateReset:SetSize(110, 22)
rateReset:SetPoint("TOP", rateValue, "BOTTOM", 0, -16)

local function UpdateRateValue()
    rateValue:SetText(string.format("x%.1f", (IRLBountiesDB and IRLBountiesDB.rate) or 1.0))
end

local function RefreshOptionsTexts()
    optTitle:SetText(T("opt_title"))
    tabGen:SetText(T("tab_general"))
    tabRate:SetText(T("tab_rates"))
    langLabel:SetText(T("opt_language"))
    rateLabel:SetText(T("opt_rate"))
    rateDesc:SetText(T("opt_rate_desc"))
    rateReset:SetText(T("opt_reset"))
    SetIRLDropdownText(langDrop, LOCALE_NAMES[currentLocale] or currentLocale)
    UpdateRateValue()
end

tabGen:SetScript("OnClick", function() genPanel:Show(); ratePanel:Hide() end)
tabRate:SetScript("OnClick", function() ratePanel:Show(); genPanel:Hide() end)

local function AdjustRate(delta)
    if not IRLBountiesDB then return end
    local v = (IRLBountiesDB.rate or 1.0) + delta
    if v < 0.1 then v = 0.1 elseif v > 5.0 then v = 5.0 end
    IRLBountiesDB.rate = math.floor(v * 10 + 0.5) / 10
    UpdateRateValue()
end
rateMinus:SetScript("OnClick", function() AdjustRate(-0.1) end)
ratePlus:SetScript("OnClick", function() AdjustRate(0.1) end)
rateReset:SetScript("OnClick", function()
    if IRLBountiesDB then IRLBountiesDB.rate = 1.0 end
    UpdateRateValue()
end)

local function SelectLocale(code)
    if not IRLBountiesDB or not L[code] then return end
    IRLBountiesDB.locale = code
    currentLocale = code
    UpdateTitle()
    RefreshOptionsTexts()
    UIDropDownMenu_SetSelectedValue(langDrop, code)
end

UIDropDownMenu_Initialize(langDrop, function(self, level)
    for _, code in ipairs(LOCALE_ORDER) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = LOCALE_NAMES[code]
        info.value = code
        info.func = function() SelectLocale(code); CloseDropDownMenus() end
        info.checked = (code == currentLocale)
        UIDropDownMenu_AddButton(info, level)
    end
end)

local function ShowOptions()
    RefreshOptionsTexts()
    UIDropDownMenu_SetSelectedValue(langDrop, currentLocale)
    genPanel:Show(); ratePanel:Hide()
    optFrame:Show()
    optFrame:Raise()
end

SLASH_FITOPT1 = "/fitopt"
SlashCmdList["FITOPT"] = function()
    if optFrame:IsShown() then optFrame:Hide() else ShowOptions() end
end

SLASH_FITNAME1  = "/fitname"
SlashCmdList["FITNAME"] = function(msg)
    IRLBountiesDB.customName = (msg~="") and msg or nil
    UpdateTitle()
    print("|cFF00FF00[Fitness]|r Name: "..(IRLBountiesDB.customName or UnitName("player")))
end

SLASH_FITLOCK1  = "/fitlock"
SlashCmdList["FITLOCK"] = function()
    IRLBountiesDB.locked = not IRLBountiesDB.locked
    print("|cFF00FF00[Fitness]|r Window "..(IRLBountiesDB.locked and "|cFFFF4444Locked|r" or "|cFF00FF00Unlocked|r"))
end

SLASH_FITSCALE1 = "/fitscale"
SlashCmdList["FITSCALE"] = function(msg)
    local val = tonumber(msg)
    if not val or val<0.5 or val>2.0 then
        print("|cFFFF4444[Fitness]|r Usage: /fitscale [0.5-2.0]") return
    end
    IRLBountiesDB.scale = val
    f:SetScale(val)
    print("|cFF00FF00[Fitness]|r Scale → "..val)
end

SLASH_FITMIN1 = "/fitmin"
SlashCmdList["FITMIN"] = function()
    ToggleMainFrameMinimized()
end

SLASH_FITRESET1 = "/fitreset"
SlashCmdList["FITRESET"] = function()
    f:ClearAllPoints()
    f:SetPoint("CENTER",UIParent,"CENTER",0,100)
    f:SetScale(1.0)
    f:SetSize(MAIN_DEFAULT_WIDTH,MAIN_DEFAULT_HEIGHT)
    if IRLBountiesDB then
        IRLBountiesDB.posX=nil IRLBountiesDB.posY=nil
        IRLBountiesDB.miniPosX=nil IRLBountiesDB.miniPosY=nil
        IRLBountiesDB.cfgPosX=nil IRLBountiesDB.cfgPosY=nil
        IRLBountiesDB.histPosX=nil IRLBountiesDB.histPosY=nil
        IRLBountiesDB.setPosX=nil IRLBountiesDB.setPosY=nil
        IRLBountiesDB.scale=1.0
        IRLBountiesDB.width=MAIN_DEFAULT_WIDTH IRLBountiesDB.height=MAIN_DEFAULT_HEIGHT
        IRLBountiesDB.minimized=false
    end
    ApplyMainFrameMode()
    print("|cFF00FF00[Fitness]|r Window reset to center!")
end

-- Archives the current life and resets all bounties (manual hardcore reset).
-- Useful when the character was recreated BEFORE this feature existed, since
-- the old GUID was never saved and the automatic reset won't fire.
-- Use "/fitnewlife confirm" to avoid an accidental reset.
SLASH_FITNEWLIFE1 = "/fitnewlife"
SlashCmdList["FITNEWLIFE"] = function(msg)
    if not IRLBountiesDB then return end
    if (msg or ""):lower():gsub("%s","") ~= "confirm" then
        print("|cFFFFAA00[IRL Bounties]|r This will ARCHIVE the current life and RESET all bounties and quests.")
        print("|cFFFFAA00[IRL Bounties]|r Confirm with: |cFFFFFFFF/fitnewlife confirm|r")
        return
    end
    ArchiveDeadCharacter(IRLBountiesDB, "manual_reset")
    ResetBountyProgress(IRLBountiesDB)
    IRLBountiesDB.charGUID = UnitGUID("player")
    UpdateTitle()
    local n = #(IRLBountiesDB.graveyard or {})
    print("|cFFFF5555[IRL Bounties]|r Life archived (#"..n.."), bounties and quests reset. New life started!")
end

-- Shows a summary of the archived lives in the graveyard.
SLASH_FITGRAVES1 = "/fitgraves"
SlashCmdList["FITGRAVES"] = function()
    local g = IRLBountiesDB and IRLBountiesDB.graveyard
    if not g or #g == 0 then
        print("|cFF00FFFF[IRL Bounties]|r Graveyard is empty - no archived lives yet.")
        return
    end
    print("|cFF00FFFF[IRL Bounties]|r Graveyard ("..#g.." life/lives):")
    for i, snap in ipairs(g) do
        local run = (snap.game and snap.game.dist) or 0
        print(string.format("  |cFFFFFFFF#%d|r %s - %s - Run: %dm",
            i, snap.name or "?", snap.diedAt or "?", math.floor(run)))
    end
end
