local ADDON_NAME = "WarcraftLegacyMusic"
local BASE_PATH = "Interface\\AddOns\\WarcraftLegacyMusic\\Music\\"

-- Keybinding display strings (Bindings.xml)
BINDING_HEADER_WARCRAFTLEGACYMUSIC = "Warcraft Legacy Music"
BINDING_NAME_WLM_TOGGLE_GUI = "Open Settings / Jukebox"
BINDING_NAME_WLM_NEXT_TRACK = "Play / Skip Track"
BINDING_NAME_WLM_STOP_MUSIC = "Stop Music"
BINDING_NAME_WLM_TOGGLE_ENABLE = "Toggle Combat Music On/Off"

local DEFAULTS = {
    enabled = true,
    game = "all",          -- "wc1", "wc2", "wc12", "wc3", "all"
    style = "both",        -- "classic", "remastered", "both"
    race = "auto",         -- "auto" (Alliance=Human, Horde=Orc), "human", "orc", "both"
    shuffle = true,        -- true = non-repeating shuffle, false = sequential
    bossOnly = false,      -- true = only play combat music vs Boss/Elite
    combatDelay = 0,       -- seconds (0-5) before combat music kicks in
    chainPullGrace = 8,    -- seconds (0-15) to keep battle song playing between pulls
    wc3ZoneMix = true,     -- mix WC3 race music into matching WoW zones
    zoneMixChance = 40,    -- 0-100% chance on zone entry
    playVictory = true,    -- play Victory fanfare when surviving combat
    playDefeat = true,     -- play Defeat fanfare when dying
    shortFanfare = true,   -- true = 5s jingle, false = full track duration
    fadeOut = true,        -- smoothly fade out combat & fanfare music
    showToast = true,      -- show subtle Now Playing toast banner
    pauseInRaids = false,  -- skip combat music inside Raid instances
    bgContinuous = false,  -- keep RTS battle music playing in Battlegrounds
    volume = 0.7,          -- combat/stinger music volume (0.0 - 1.0)
    showMinimap = true,    -- show/hide minimap button
    minimapAngle = 220,    -- degrees around Minimap
}

local TRACKS = {
    classic = {
        human = {
            "wc1_classic\\human_1.ogg",
            "wc1_classic\\human_2.ogg",
            "wc1_classic\\human_3.ogg",
            "wc1_classic\\human_4.ogg",
            "wc1_classic\\human_5.ogg",
            "wc2_classic\\human_1.ogg",
            "wc2_classic\\human_2.ogg",
            "wc2_classic\\human_3.ogg",
            "wc2_classic\\human_4.ogg",
            "wc2_classic\\human_5.ogg",
            "wc2_classic\\human_6.ogg",
            "wc3\\human_1.mp3",
            "wc3\\human_2.mp3",
            "wc3\\human_3.mp3",
            "wc3\\human_4.mp3",
            "wc3\\nightelf_1.mp3",
            "wc3\\nightelf_2.mp3",
            "wc3\\nightelf_3.mp3",
            "wc3\\nightelf_4.mp3",
        },
        orc = {
            "wc1_classic\\orc_1.ogg",
            "wc1_classic\\orc_2.ogg",
            "wc1_classic\\orc_3.ogg",
            "wc1_classic\\orc_4.ogg",
            "wc1_classic\\orc_5.ogg",
            "wc2_classic\\orc_1.ogg",
            "wc2_classic\\orc_2.ogg",
            "wc2_classic\\orc_3.ogg",
            "wc2_classic\\orc_4.ogg",
            "wc2_classic\\orc_5.ogg",
            "wc2_classic\\orc_6.ogg",
            "wc3\\orc_1.mp3",
            "wc3\\orc_2.mp3",
            "wc3\\orc_3.mp3",
            "wc3\\orc_4.mp3",
            "wc3\\undead_1.mp3",
            "wc3\\undead_2.mp3",
            "wc3\\undead_3.mp3",
            "wc3\\undead_4.mp3",
        },
    },
    remastered = {
        human = {
            "wc1_remastered\\human_1.ogg",
            "wc1_remastered\\human_2.ogg",
            "wc1_remastered\\human_3.ogg",
            "wc2_remastered\\human_1.ogg",
            "wc2_remastered\\human_2.ogg",
            "wc2_remastered\\human_3.ogg",
            "wc2_remastered\\human_4.ogg",
            "wc2_remastered\\human_5.ogg",
            "wc2_remastered\\human_6.ogg",
            "wc3_remastered\\human_1.ogg",
            "wc3_remastered\\human_2.ogg",
            "wc3_remastered\\human_3.ogg",
            "wc3_remastered\\human_4.ogg",
            "wc3_remastered\\nightelf_1.ogg",
            "wc3_remastered\\nightelf_2.ogg",
            "wc3_remastered\\nightelf_3.ogg",
            "wc3_remastered\\nightelf_4.ogg",
        },
        orc = {
            "wc1_remastered\\orc_1.ogg",
            "wc1_remastered\\orc_2.ogg",
            "wc1_remastered\\orc_3.ogg",
            "wc2_remastered\\orc_1.ogg",
            "wc2_remastered\\orc_2.ogg",
            "wc2_remastered\\orc_3.ogg",
            "wc2_remastered\\orc_4.ogg",
            "wc2_remastered\\orc_5.ogg",
            "wc2_remastered\\orc_6.ogg",
            "wc3_remastered\\orc_1.ogg",
            "wc3_remastered\\orc_2.ogg",
            "wc3_remastered\\orc_3.ogg",
            "wc3_remastered\\orc_4.ogg",
            "wc3_remastered\\undead_1.ogg",
            "wc3_remastered\\undead_2.ogg",
            "wc3_remastered\\undead_3.ogg",
            "wc3_remastered\\undead_4.ogg",
            "wc3_remastered\\forsaken_1.ogg",
            "wc3_remastered\\forsaken_2.ogg",
            "wc3_remastered\\forsaken_3.ogg",
            "wc3_remastered\\naxx_1.ogg",
            "wc3_remastered\\naxx_2.ogg",
            "wc3_remastered\\naxx_3.ogg",
        },
    },
}

local STINGERS = {
    victory = {
        classic = {
            human = { "wc2_classic\\human_victory.ogg", "wc3\\human_victory.mp3", "wc3\\nightelf_victory.mp3" },
            orc   = { "wc2_classic\\orc_victory.ogg", "wc3\\orc_victory.mp3", "wc3\\undead_victory.mp3" },
        },
        remastered = {
            human = { "wc1_remastered\\human_victory.ogg", "wc2_remastered\\human_victory.ogg" },
            orc   = { "wc1_remastered\\orc_victory.ogg", "wc2_remastered\\orc_victory.ogg" },
        },
    },
    defeat = {
        classic = {
            human = { "wc2_classic\\human_defeat.ogg", "wc3\\human_defeat.mp3", "wc3\\nightelf_defeat.mp3" },
            orc   = { "wc2_classic\\orc_defeat.ogg", "wc3\\orc_defeat.mp3", "wc3\\undead_defeat.mp3" },
        },
        remastered = {
            human = { "wc1_remastered\\human_defeat.ogg", "wc2_remastered\\human_defeat.ogg" },
            orc   = { "wc1_remastered\\orc_defeat.ogg", "wc2_remastered\\orc_defeat.ogg" },
        },
    },
}

local ZONE_RACES = {
    -- Eastern Kingdoms: Alliance / Human & Dwarven Kingdoms
    ["Elwynn Forest"] = "human", ["Stormwind City"] = "human", ["Stormwind"] = "human",
    ["Westfall"] = "human", ["Redridge Mountains"] = "human",
    ["Dun Morogh"] = "human", ["Ironforge"] = "human", ["Loch Modan"] = "human",
    ["Wetlands"] = "human", ["The Hinterlands"] = "human",
    ["Arathi Highlands"] = "human", ["Alterac Mountains"] = "human", ["Alterac Valley"] = "human",
    -- Eastern Kingdoms: Undead / Forsaken / Dark Gothic & Cursed
    ["Tirisfal Glades"] = "undead", ["Undercity"] = "undead", ["Silverpine Forest"] = "undead",
    ["Western Plaguelands"] = "undead", ["Eastern Plaguelands"] = "undead", ["Naxxramas"] = "undead",
    ["Duskwood"] = "undead", ["Deadwind Pass"] = "undead",
    ["Gilneas"] = "undead", ["Battle for Gilneas"] = "undead",
    -- Eastern Kingdoms: Orcish Invasion & Blackrock Badlands
    ["Swamp of Sorrows"] = "orc", ["Blasted Lands"] = "orc",
    ["Badlands"] = "orc", ["Searing Gorge"] = "orc", ["Burning Steppes"] = "orc",
    -- Contested Alliance-vs-Horde Warfronts (matches your character's faction)
    ["Riverglades"] = "faction", ["Hillsbrad Foothills"] = "faction",
    ["Stranglethorn Vale"] = "faction", ["Dustwallow Marsh"] = "faction",
    -- Kalimdor: Night Elf, Highborne & WoW Forever Custom Zones
    ["Teldrassil"] = "nightelf", ["Darnassus"] = "nightelf", ["Darkshore"] = "nightelf",
    ["Ashenvale"] = "nightelf", ["Moonglade"] = "nightelf", ["Winterspring"] = "nightelf",
    ["Feralas"] = "nightelf", ["Azshara"] = "nightelf",
    ["Mount Hyjal"] = "nightelf", ["Hyjal Caverns"] = "nightelf", ["Hyjal Crater"] = "nightelf",
    ["Shen'dralas"] = "nightelf", ["Zephras Isle"] = "nightelf",
    -- Kalimdor: Horde Heartland, Canyons & Primal Wilds
    ["Durotar"] = "orc", ["Orgrimmar"] = "orc", ["The Barrens"] = "orc",
    ["Northern Barrens"] = "orc", ["Southern Barrens"] = "orc",
    ["Mulgore"] = "orc", ["Thunder Bluff"] = "orc",
    ["Stonetalon Mountains"] = "orc", ["Thousand Needles"] = "orc",
    ["Tanaris"] = "orc", ["Un'Goro Crater"] = "orc", ["Desolace"] = "orc",
    -- Kalimdor: Corrupted / Eerie Wastes
    ["Felwood"] = "corrupted", ["Silithus"] = "undead",
    -- Retail / Expansion Zones
    ["Boralus"] = "human", ["Tiragarde Sound"] = "human", ["Stormsong Valley"] = "human", ["Drustvar"] = "undead",
    ["Val'sharah"] = "nightelf", ["Amirdrassil"] = "nightelf", ["Bel'ameth"] = "nightelf",
    ["Nagrand"] = "orc", ["Hellfire Peninsula"] = "orc", ["Frostfire Ridge"] = "orc", ["Gorgrond"] = "orc",
    ["Ghostlands"] = "undead", ["Icecrown"] = "undead", ["Dragonblight"] = "undead",
    ["Howling Fjord"] = "undead", ["Grizzly Hills"] = "undead", ["Maldraxxus"] = "undead", ["Revendreth"] = "undead",
}

local WC3_ZONE_TRACKS = {
    human = {
        "wc3\\human_1.mp3", "wc3\\human_2.mp3", "wc3\\human_3.mp3", "wc3\\human_4.mp3",
        "wc3_remastered\\human_1.ogg", "wc3_remastered\\human_2.ogg", "wc3_remastered\\human_3.ogg", "wc3_remastered\\human_4.ogg",
    },
    nightelf = {
        "wc3\\nightelf_1.mp3", "wc3\\nightelf_2.mp3", "wc3\\nightelf_3.mp3", "wc3\\nightelf_4.mp3",
        "wc3_remastered\\nightelf_1.ogg", "wc3_remastered\\nightelf_2.ogg", "wc3_remastered\\nightelf_3.ogg", "wc3_remastered\\nightelf_4.ogg",
    },
    orc = {
        "wc3\\orc_1.mp3", "wc3\\orc_2.mp3", "wc3\\orc_3.mp3", "wc3\\orc_4.mp3",
        "wc3_remastered\\orc_1.ogg", "wc3_remastered\\orc_2.ogg", "wc3_remastered\\orc_3.ogg", "wc3_remastered\\orc_4.ogg",
    },
    undead = {
        "wc3\\undead_1.mp3", "wc3\\undead_2.mp3", "wc3\\undead_3.mp3", "wc3\\undead_4.mp3",
        "wc3_remastered\\undead_1.ogg", "wc3_remastered\\undead_2.ogg", "wc3_remastered\\undead_3.ogg", "wc3_remastered\\undead_4.ogg",
        "wc3_remastered\\forsaken_1.ogg", "wc3_remastered\\forsaken_2.ogg", "wc3_remastered\\forsaken_3.ogg",
        "wc3_remastered\\naxx_1.ogg", "wc3_remastered\\naxx_2.ogg", "wc3_remastered\\naxx_3.ogg",
    },
    corrupted = {
        "wc3\\nightelf_2.mp3", "wc3\\nightelf_4.mp3", "wc3\\undead_1.mp3", "wc3\\undead_3.mp3",
        "wc3_remastered\\nightelf_2.ogg", "wc3_remastered\\nightelf_4.ogg",
        "wc3_remastered\\undead_1.ogg", "wc3_remastered\\forsaken_2.ogg", "wc3_remastered\\naxx_1.ogg",
    },
}

local db
local playMode = nil        -- nil | "combat" | "test" | "stinger" | "zone"
local wasInCombat = false
local warnedMuted = false
local trackTimer = nil
local fadeTicker = nil
local delayTimer = nil
local graceTimer = nil
local toastTimer = nil
local seqIndex = 0
local lastTrack = nil
local lastZoneName = nil
local guiFrame = nil
local guiRefresh = nil
local minimapBtn = nil
local toastFrame = nil

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[Warcraft Legacy Music]|r " .. tostring(msg))
end

local function GetTrackDuration(path, fallback)
    local d = WLM_TRACK_DURATIONS and WLM_TRACK_DURATIONS[path]
    if d and d > 0 then return d end
    return fallback or 180
end

local function FormatTrackName(path)
    if not path then return "" end
    local folder, file = path:match("^([^\\]+)\\(.+)%.[^%.]+$")
    if not folder or not file then return path end

    local prefixMap = {
        wc1_classic    = "WC1 Classic",
        wc1_remastered = "WC1 Remastered",
        wc2_classic    = "WC2 Classic",
        wc2_remastered = "WC2 Remastered",
        wc3            = "WC3 Classic",
        wc3_remastered = "WC3 Reforged",
    }
    local prefix = prefixMap[folder] or folder
    if file:sub(1, 8) == "forsaken" or file:sub(1, 4) == "naxx" then
        prefix = "WC3 Forsaken Kingdom"
    end

    local kind, num = file:match("^([a-z]+)_(%d+)$")
    if kind and num then
        local raceNames = {
            human = "Human Battle",
            orc = "Orc Battle",
            nightelf = "Night Elf",
            undead = "Undead",
            forsaken = "Forsaken",
            naxx = "Naxxramas",
        }
        return prefix .. " - " .. (raceNames[kind] or kind) .. " " .. num
    end

    local pretty = file:gsub("_", " "):gsub("(%a)([%w']*)", function(a, b) return a:upper() .. b end)
    return prefix .. " - " .. pretty
end

-- =========================================================================
-- Subtle "Now Playing" Toast Banner
-- =========================================================================
local function ShowNowPlayingToast(text)
    if not db or not db.showToast or not text or text == "" then return end
    if not toastFrame then
        local tf = CreateFrame("Frame", "WLMToastFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
        tf:SetSize(360, 30)
        tf:SetPoint("TOP", UIParent, "TOP", 0, -90)
        tf:SetFrameStrata("HIGH")
        tf:EnableMouse(false)
        if tf.SetBackdrop then
            tf:SetBackdrop({
                bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
                edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                tile = true, tileSize = 16, edgeSize = 12,
                insets = { left = 3, right = 3, top = 3, bottom = 3 },
            })
            tf:SetBackdropColor(0.06, 0.06, 0.09, 0.82)
            tf:SetBackdropBorderColor(0.85, 0.68, 0.2, 0.9)
        end
        local fs = tf:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        fs:SetPoint("CENTER")
        tf.text = fs
        tf:Hide()
        toastFrame = tf
    end

    toastFrame.text:SetText("|cffffd100♪|r " .. text)
    toastFrame:SetWidth(math.max(220, toastFrame.text:GetStringWidth() + 34))
    toastFrame:SetAlpha(1)
    toastFrame:Show()

    if toastTimer then
        toastTimer:Cancel()
        toastTimer = nil
    end
    if C_Timer and C_Timer.NewTimer then
        toastTimer = C_Timer.NewTimer(3.5, function()
            toastTimer = nil
            if toastFrame then
                if UIFrameFadeOut then
                    UIFrameFadeOut(toastFrame, 0.8, 1, 0)
                else
                    toastFrame:Hide()
                end
            end
        end)
    end
end

local function RestoreMusicVolume()
    if db and db.savedMusicVolume ~= nil then
        SetCVar("Sound_MusicVolume", string.format("%.2f", db.savedMusicVolume))
        db.savedMusicVolume = nil
    end
end

local function ApplyCombatVolume()
    if db.savedMusicVolume == nil then
        db.savedMusicVolume = tonumber(GetCVar("Sound_MusicVolume"))
    end
    SetCVar("Sound_MusicVolume", string.format("%.2f", db.volume or 0.7))
end

local function CheckMusicEnabled()
    if GetCVar("Sound_EnableMusic") == "0" and not warnedMuted then
        warnedMuted = true
        Print("|cffff5555Note:|r WoW's Music is muted in System -> Audio (Sound_EnableMusic = 0). Enable Music in WoW settings to hear tracks.")
    end
end

local function InitDB()
    if type(WarcraftLegacyMusicDB) ~= "table" then
        WarcraftLegacyMusicDB = {}
    end
    for k, v in pairs(DEFAULTS) do
        if WarcraftLegacyMusicDB[k] == nil then
            WarcraftLegacyMusicDB[k] = v
        end
    end
    if type(WarcraftLegacyMusicDB.disabledTracks) ~= "table" then
        WarcraftLegacyMusicDB.disabledTracks = {}
    end
    db = WarcraftLegacyMusicDB
    RestoreMusicVolume()
end

local function MatchesGameFilter(file)
    if db.game == "all" or db.game == "both" then return true end
    if db.game == "wc1" then return file:sub(1, 4) == "wc1_" end
    if db.game == "wc2" then return file:sub(1, 4) == "wc2_" end
    if db.game == "wc12" then return file:sub(1, 4) == "wc1_" or file:sub(1, 4) == "wc2_" end
    if db.game == "wc3" then return file:sub(1, 3) == "wc3" end
    return true
end

local function GetAllTracksList()
    local list, seen = {}, {}
    for _, styleKey in ipairs({ "classic", "remastered" }) do
        for _, raceKey in ipairs({ "human", "orc" }) do
            for _, file in ipairs(TRACKS[styleKey][raceKey]) do
                if not seen[file] then
                    seen[file] = true
                    list[#list + 1] = file
                end
            end
        end
    end
    return list
end

local function GetActivePool()
    local pool = {}
    local styles = (db.style == "classic") and { "classic" }
        or (db.style == "remastered") and { "remastered" }
        or { "classic", "remastered" }

    local races
    if db.race == "human" then
        races = { "human" }
    elseif db.race == "orc" then
        races = { "orc" }
    elseif db.race == "both" then
        races = { "human", "orc" }
    else
        races = (UnitFactionGroup("player") == "Horde") and { "orc" } or { "human" }
    end

    for _, s in ipairs(styles) do
        for _, r in ipairs(races) do
            local list = TRACKS[s] and TRACKS[s][r]
            if list then
                for _, file in ipairs(list) do
                    if MatchesGameFilter(file) and not (db.disabledTracks and db.disabledTracks[file]) then
                        pool[#pool + 1] = file
                    end
                end
            end
        end
    end
    return pool
end

local function PickNextTrack()
    local pool = GetActivePool()
    local count = #pool
    if count == 0 then return nil end

    local chosen
    if db.shuffle then
        if count == 1 then
            chosen = pool[1]
        else
            for _ = 1, 8 do
                local idx = math.random(1, count)
                if pool[idx] ~= lastTrack then
                    chosen = pool[idx]
                    break
                end
            end
            chosen = chosen or pool[math.random(1, count)]
        end
    else
        seqIndex = (seqIndex % count) + 1
        chosen = pool[seqIndex]
    end
    lastTrack = chosen
    return chosen
end

local function CancelTimers()
    if trackTimer then trackTimer:Cancel(); trackTimer = nil end
    if fadeTicker then fadeTicker:Cancel(); fadeTicker = nil end
    if delayTimer then delayTimer:Cancel(); delayTimer = nil end
    if graceTimer then graceTimer:Cancel(); graceTimer = nil end
end

local function IsBossOrEliteUnit(unit)
    if UnitExists(unit) and UnitCanAttack("player", unit) and not UnitIsDead(unit) then
        local c = UnitClassification(unit)
        if c == "worldboss" or c == "rareelite" or c == "elite" then
            return true
        end
    end
    return false
end

local function IsBossOrEliteCombat()
    if IsBossOrEliteUnit("target") then return true end
    for i = 1, 5 do
        if IsBossOrEliteUnit("boss" .. i) then return true end
    end
    for i = 1, 4 do
        if IsBossOrEliteUnit("party" .. i .. "target") then return true end
    end
    if C_NamePlate and C_NamePlate.GetNamePlates then
        for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
            local u = plate.namePlateUnitToken
            if u and UnitAffectingCombat(u) and IsBossOrEliteUnit(u) then
                return true
            end
        end
    end
    return false
end

local function StopAddonMusic()
    CancelTimers()
    if playMode ~= nil then
        StopMusic()
        playMode = nil
        RestoreMusicVolume()
        if guiRefresh then guiRefresh() end
    end
end

local function FadeOutAndStop(fadeDur)
    if not db or not db.fadeOut or not (C_Timer and C_Timer.NewTicker) then
        StopAddonMusic()
        return
    end
    CancelTimers()
    local dur = fadeDur or 1.5
    local steps = math.max(1, math.floor(dur / 0.1 + 0.5))
    local startVol = tonumber(GetCVar("Sound_MusicVolume")) or tonumber(db.volume) or 0.7
    local step = 0
    fadeTicker = C_Timer.NewTicker(0.1, function()
        step = step + 1
        if wasInCombat then
            if fadeTicker then fadeTicker:Cancel(); fadeTicker = nil end
            return
        end
        if step >= steps then
            if fadeTicker then fadeTicker:Cancel(); fadeTicker = nil end
            StopAddonMusic()
        else
            local vol = startVol * (1 - (step / steps))
            SetCVar("Sound_MusicVolume", string.format("%.2f", math.max(0, vol)))
        end
    end, steps)
end

local StartCombatMusic
local function PlaySpecificTrack(track, mode, announce)
    if not track then return end
    CancelTimers()
    CheckMusicEnabled()
    ApplyCombatVolume()
    PlayMusic(BASE_PATH .. track)
    playMode = mode or "test"
    lastTrack = track
    ShowNowPlayingToast(FormatTrackName(track))
    if announce then
        Print("Playing: " .. FormatTrackName(track))
    end
    if guiRefresh then guiRefresh() end

    if C_Timer and C_Timer.NewTimer then
        local dur = GetTrackDuration(track, 180)
        trackTimer = C_Timer.NewTimer(dur + 0.5, function()
            trackTimer = nil
            if playMode == "combat" and (wasInCombat or (db and db.bgContinuous and select(2, IsInInstance()) == "pvp")) and db and db.enabled then
                StartCombatMusic("combat", false)
            elseif playMode == "test" then
                StartCombatMusic("test", false)
            end
        end)
    end
end

StartCombatMusic = function(mode, announce)
    local track = PickNextTrack()
    if not track then return end
    PlaySpecificTrack(track, mode or "combat", announce)
end

local function PlayStinger(kind)
    local tableSet = STINGERS[kind]
    if not tableSet then return end
    local styles = (db.style == "classic") and { "classic" }
        or (db.style == "remastered") and { "remastered" }
        or { "classic", "remastered" }
    local races
    if db.race == "human" then
        races = { "human" }
    elseif db.race == "orc" then
        races = { "orc" }
    elseif db.race == "both" then
        races = { "human", "orc" }
    else
        races = (UnitFactionGroup("player") == "Horde") and { "orc" } or { "human" }
    end
    local pool = {}
    for _, s in ipairs(styles) do
        for _, r in ipairs(races) do
            local list = tableSet[s] and tableSet[s][r]
            if list then
                for _, file in ipairs(list) do
                    if MatchesGameFilter(file) then
                        pool[#pool + 1] = file
                    end
                end
            end
        end
    end
    if #pool == 0 then
        for _, s in ipairs(styles) do
            for _, r in ipairs(races) do
                local list = tableSet[s] and tableSet[s][r]
                if list then
                    for _, file in ipairs(list) do
                        pool[#pool + 1] = file
                    end
                end
            end
        end
    end
    if #pool > 0 then
        CancelTimers()
        local chosen = pool[math.random(1, #pool)]
        ApplyCombatVolume()
        PlayMusic(BASE_PATH .. chosen)
        playMode = "stinger"
        lastTrack = chosen
        if guiRefresh then guiRefresh() end
        if C_Timer and C_Timer.NewTimer then
            local fullDur = GetTrackDuration(chosen, 12)
            local dur = db.shortFanfare and math.min(5, fullDur) or fullDur
            local fadeDur = db.fadeOut and math.min(1.5, dur * 0.4) or 0
            local holdDur = math.max(0.1, dur - fadeDur)
            trackTimer = C_Timer.NewTimer(holdDur, function()
                trackTimer = nil
                if playMode ~= "stinger" or wasInCombat then return end
                if fadeDur > 0 then
                    FadeOutAndStop(fadeDur)
                else
                    StopAddonMusic()
                end
            end)
        end
    end
end

local function OnZoneChanged()
    if not db then return end
    local _, instType = IsInInstance()
    if db.enabled and db.bgContinuous and instType == "pvp" then
        if playMode ~= "combat" then
            StartCombatMusic("combat", false)
        end
        return
    end
    if wasInCombat or InCombatLockdown() then return end

    local zone = GetRealZoneText()
    if zone == lastZoneName then return end
    lastZoneName = zone

    if playMode == "zone" then
        StopAddonMusic()
    end

    if not db.enabled or not db.wc3ZoneMix or instType == "raid" or instType == "party" then
        return
    end
    local race = zone and ZONE_RACES[zone]
    if race == "faction" then
        race = (UnitFactionGroup("player") == "Horde") and "orc" or "human"
    end
    if not race then return end

    local chance = tonumber(db.zoneMixChance) or 40
    if chance <= 0 or math.random(1, 100) > chance then return end

    local list = WC3_ZONE_TRACKS[race]
    if not list or #list == 0 then return end
    local pool = {}
    for _, file in ipairs(list) do
        local isRemaster = (file:sub(1, 14) == "wc3_remastered")
        if (db.style == "both"
            or (db.style == "classic" and not isRemaster)
            or (db.style == "remastered" and isRemaster))
            and not (db.disabledTracks and db.disabledTracks[file]) then
            pool[#pool + 1] = file
        end
    end
    if #pool == 0 then return end

    local chosen = pool[math.random(1, #pool)]
    PlayMusic(BASE_PATH .. chosen)
    playMode = "zone"
    lastTrack = chosen
    ShowNowPlayingToast("|cff66ccffZone:|r " .. FormatTrackName(chosen))
    if guiRefresh then guiRefresh() end

    if C_Timer and C_Timer.NewTimer then
        local dur = GetTrackDuration(chosen, 180)
        trackTimer = C_Timer.NewTimer(dur, function()
            trackTimer = nil
            if playMode == "zone" then
                StopAddonMusic()
            end
        end)
    end
end

local function TryTriggerCombatMusic()
    if not wasInCombat or not db or not db.enabled then return end
    -- If we re-entered combat during Chain-Pull Grace, keep the current battle song playing!
    if graceTimer then
        graceTimer:Cancel()
        graceTimer = nil
        if playMode == "combat" then
            ApplyCombatVolume()
            return
        end
    end
    if playMode == "combat" or delayTimer then return end

    local _, instType = IsInInstance()
    if db.pauseInRaids and instType == "raid" then
        return
    end
    if db.bossOnly and not IsBossOrEliteCombat() then
        return
    end

    local delay = tonumber(db.combatDelay) or 0
    if delay > 0 and C_Timer and C_Timer.NewTimer then
        CancelTimers()
        delayTimer = C_Timer.NewTimer(delay, function()
            delayTimer = nil
            if wasInCombat and db and db.enabled then
                StartCombatMusic("combat", false)
            end
        end)
    else
        StartCombatMusic("combat", false)
    end
end

-- =========================================================================
-- Cross-Client Tabbed GUI (Settings | Jukebox)
-- =========================================================================
local function MakeCrossClientSlider(parent, x, y, width, minVal, maxVal, step, lowLabel, highLabel, onChanged)
    local s = CreateFrame("Slider", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    s:SetPoint("TOPLEFT", x, y)
    s:SetSize(width, 16)
    s:SetOrientation("HORIZONTAL")
    s:SetHitRectInsets(0, 0, -8, -8)
    if s.SetBackdrop then
        s:SetBackdrop({
            bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
            edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
            tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 3, right = 3, top = 6, bottom = 6 },
        })
    end
    s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    s:SetMinMaxValues(minVal, maxVal)
    s:SetValueStep(step)
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end

    local titleFS = s:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    titleFS:SetPoint("BOTTOM", s, "TOP", 0, 2)
    s.titleFS = titleFS

    local lowFS = s:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    lowFS:SetPoint("TOPLEFT", s, "BOTTOMLEFT", 2, 0)
    lowFS:SetText(lowLabel)

    local highFS = s:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    highFS:SetPoint("TOPRIGHT", s, "BOTTOMRIGHT", -2, 0)
    highFS:SetText(highLabel)

    s:SetScript("OnValueChanged", function(self, value)
        if self._updating then return end
        local snapped = math.floor((value - minVal) / step + 0.5) * step + minVal
        snapped = math.max(minVal, math.min(maxVal, snapped))
        onChanged(snapped, titleFS)
    end)

    return s
end

local function CreateOptionsGUI()
    if guiFrame then return guiFrame end

    local f = CreateFrame("Frame", "WarcraftLegacyMusicFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(570, 445)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetFrameStrata("DIALOG")
    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 24,
            insets = { left = 6, right = 6, top = 6, bottom = 6 },
        })
    end
    tinsert(UISpecialFrames, "WarcraftLegacyMusicFrame")

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 20, -14)
    title:SetText("Warcraft Legacy Music")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -4, -4)

    -- Tab buttons
    local settingsTabBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    settingsTabBtn:SetSize(96, 22)
    settingsTabBtn:SetPoint("TOPRIGHT", -142, -12)
    settingsTabBtn:SetText("Settings")

    local jukeboxTabBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    jukeboxTabBtn:SetSize(96, 22)
    jukeboxTabBtn:SetPoint("TOPRIGHT", -42, -12)
    jukeboxTabBtn:SetText("Jukebox")

    local settingsPanel = CreateFrame("Frame", nil, f)
    settingsPanel:SetPoint("TOPLEFT", 0, -36)
    settingsPanel:SetPoint("BOTTOMRIGHT", 0, 34)

    local jukeboxPanel = CreateFrame("Frame", nil, f)
    jukeboxPanel:SetPoint("TOPLEFT", 0, -36)
    jukeboxPanel:SetPoint("BOTTOMRIGHT", 0, 34)
    jukeboxPanel:Hide()

    local function SelectTab(which)
        if which == "jukebox" then
            settingsPanel:Hide()
            jukeboxPanel:Show()
            settingsTabBtn:UnlockHighlight()
            jukeboxTabBtn:LockHighlight()
        else
            jukeboxPanel:Hide()
            settingsPanel:Show()
            jukeboxTabBtn:UnlockHighlight()
            settingsTabBtn:LockHighlight()
        end
    end
    settingsTabBtn:SetScript("OnClick", function() SelectTab("settings") end)
    jukeboxTabBtn:SetScript("OnClick", function() SelectTab("jukebox") end)
    SelectTab("settings")

    local function MakeCheck(parent, x, y, label, onClick)
        local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
        cb:SetPoint("TOPLEFT", x, y)
        local txt = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        txt:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        txt:SetText(label)
        cb:SetScript("OnClick", function(self)
            onClick(self:GetChecked() and true or false)
            if guiRefresh then guiRefresh() end
        end)
        return cb
    end

    -- ==================== SETTINGS TAB: LEFT COLUMN ====================
    local col1Header = settingsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    col1Header:SetPoint("TOPLEFT", 22, -6)
    col1Header:SetText("|cffffd100Combat Music|r")

    local enableCB = MakeCheck(settingsPanel, 18, -22, "Enable Combat Music", function(v)
        db.enabled = v
        if not v then StopAddonMusic() end
    end)
    local shuffleCB = MakeCheck(settingsPanel, 18, -46, "Shuffle Tracks", function(v)
        db.shuffle = v
        seqIndex = 0
    end)
    local bossCB = MakeCheck(settingsPanel, 18, -70, "Boss / Elite Only", function(v)
        db.bossOnly = v
    end)
    local raidCB = MakeCheck(settingsPanel, 18, -94, "Pause in Raids", function(v)
        db.pauseInRaids = v
    end)
    local bgCB = MakeCheck(settingsPanel, 146, -94, "BG Always-On", function(v)
        db.bgContinuous = v
    end)

    local gameLabel = settingsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    gameLabel:SetPoint("TOPLEFT", 22, -124)
    gameLabel:SetText("Combat Game:")
    local gameBtns = {}
    local gameOpts = {
        { key = "wc1", label = "WC1" },
        { key = "wc2", label = "WC2" },
        { key = "wc12", label = "WC1+2" },
        { key = "wc3", label = "WC3" },
        { key = "all", label = "All" },
    }
    for i, opt in ipairs(gameOpts) do
        local b = CreateFrame("Button", nil, settingsPanel, "UIPanelButtonTemplate")
        b:SetSize(48, 20)
        b:SetPoint("TOPLEFT", 20 + (i - 1) * 51, -138)
        b:SetText(opt.label)
        b:SetScript("OnClick", function()
            db.game = opt.key; seqIndex = 0
            if guiRefresh then guiRefresh() end
        end)
        gameBtns[opt.key] = b
    end

    local styleLabel = settingsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    styleLabel:SetPoint("TOPLEFT", 22, -166)
    styleLabel:SetText("Music Style:")
    local styleBtns = {}
    local styleOpts = {
        { key = "classic", label = "Classic" },
        { key = "remastered", label = "Remastered" },
        { key = "both", label = "Both" },
    }
    for i, opt in ipairs(styleOpts) do
        local b = CreateFrame("Button", nil, settingsPanel, "UIPanelButtonTemplate")
        b:SetSize(80, 20)
        b:SetPoint("TOPLEFT", 20 + (i - 1) * 84, -180)
        b:SetText(opt.label)
        b:SetScript("OnClick", function()
            db.style = opt.key; seqIndex = 0
            if guiRefresh then guiRefresh() end
        end)
        styleBtns[opt.key] = b
    end

    local raceLabel = settingsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    raceLabel:SetPoint("TOPLEFT", 22, -208)
    raceLabel:SetText("Race / Faction:")
    local raceBtns = {}
    local raceOpts = {
        { key = "auto", label = "Auto" },
        { key = "human", label = "Human" },
        { key = "orc", label = "Orc" },
        { key = "both", label = "Both" },
    }
    for i, opt in ipairs(raceOpts) do
        local b = CreateFrame("Button", nil, settingsPanel, "UIPanelButtonTemplate")
        b:SetSize(59, 20)
        b:SetPoint("TOPLEFT", 20 + (i - 1) * 63, -222)
        b:SetText(opt.label)
        b:SetScript("OnClick", function()
            db.race = opt.key; seqIndex = 0
            if guiRefresh then guiRefresh() end
        end)
        raceBtns[opt.key] = b
    end

    local graceSlider = MakeCrossClientSlider(settingsPanel, 24, -264, 244, 0, 15, 1, "0s", "15s", function(sec, lbl)
        db.chainPullGrace = sec
        lbl:SetText("Chain-Pull Continuity: " .. sec .. "s")
    end)

    local delaySlider = MakeCrossClientSlider(settingsPanel, 24, -310, 244, 0, 5, 1, "0s", "5s", function(sec, lbl)
        db.combatDelay = sec
        lbl:SetText("Combat Start Delay: " .. sec .. "s")
    end)

    local minimapCB = MakeCheck(settingsPanel, 18, -342, "Show Minimap Button", function(v)
        db.showMinimap = v
        if minimapBtn then
            if v then minimapBtn:Show() else minimapBtn:Hide() end
        end
    end)

    -- ==================== SETTINGS TAB: RIGHT COLUMN ====================
    local col2X = 300
    local col2Header = settingsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    col2Header:SetPoint("TOPLEFT", col2X + 4, -6)
    col2Header:SetText("|cffffd100Zones, Fanfares & UI|r")

    local zoneCB = MakeCheck(settingsPanel, col2X, -22, "Mix WC3 Music in Matching Zones", function(v)
        db.wc3ZoneMix = v
        if not v and playMode == "zone" then StopAddonMusic() end
    end)

    local zoneChanceSlider = MakeCrossClientSlider(settingsPanel, col2X + 6, -68, 240, 0, 100, 5, "0%", "100%", function(pct, lbl)
        db.zoneMixChance = pct
        lbl:SetText("WC3 Zone Mix Chance: " .. pct .. "%")
    end)

    local victoryCB = MakeCheck(settingsPanel, col2X, -104, "Victory Fanfare on Survive", function(v)
        db.playVictory = v
    end)
    local defeatCB = MakeCheck(settingsPanel, col2X, -128, "Defeat Fanfare on Death", function(v)
        db.playDefeat = v
    end)
    local shortCB = MakeCheck(settingsPanel, col2X, -152, "Short Fanfare (5s jingle)", function(v)
        db.shortFanfare = v
    end)
    local fadeCB = MakeCheck(settingsPanel, col2X, -176, "Smooth Fade-Out", function(v)
        db.fadeOut = v
    end)
    local toastCB = MakeCheck(settingsPanel, col2X, -200, "Now Playing Toast Banner", function(v)
        db.showToast = v
    end)

    local volSlider = MakeCrossClientSlider(settingsPanel, col2X + 6, -248, 240, 0, 100, 5, "0%", "100%", function(pct, lbl)
        db.volume = pct / 100
        lbl:SetText("Combat Music Volume: " .. pct .. "%")
        if playMode == "combat" or playMode == "test" or playMode == "stinger" then
            SetCVar("Sound_MusicVolume", string.format("%.2f", db.volume))
        end
    end)

    local testBtn = CreateFrame("Button", nil, settingsPanel, "UIPanelButtonTemplate")
    testBtn:SetSize(118, 24)
    testBtn:SetPoint("TOPLEFT", col2X + 4, -296)
    testBtn:SetText("Play / Skip Track")
    testBtn:SetScript("OnClick", function() StartCombatMusic("test", false) end)

    local stopBtn = CreateFrame("Button", nil, settingsPanel, "UIPanelButtonTemplate")
    stopBtn:SetSize(118, 24)
    stopBtn:SetPoint("TOPLEFT", col2X + 128, -296)
    stopBtn:SetText("Stop Music")
    stopBtn:SetScript("OnClick", function() StopAddonMusic() end)

    -- ==================== JUKEBOX TAB ====================
    local jbHint = jukeboxPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    jbHint:SetPoint("TOPLEFT", 22, -6)
    jbHint:SetText("Check/uncheck tracks for shuffle rotation, or click Play to listen now:")

    local scrollFrame = CreateFrame("ScrollFrame", "WLMJukeboxScrollFrame", jukeboxPanel, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 20, -24)
    scrollFrame:SetPoint("BOTTOMRIGHT", -38, 6)

    local scrollChild = CreateFrame("Frame", nil, scrollFrame)
    local allTracks = GetAllTracksList()
    local rowH = 22
    scrollChild:SetSize(490, math.max(1, #allTracks * rowH))
    scrollFrame:SetScrollChild(scrollChild)

    local jukeboxChecks = {}
    for idx, file in ipairs(allTracks) do
        local y = -((idx - 1) * rowH)
        local cb = CreateFrame("CheckButton", nil, scrollChild, "UICheckButtonTemplate")
        cb:SetSize(20, 20)
        cb:SetPoint("TOPLEFT", 0, y)
        cb:SetScript("OnClick", function(self)
            db.disabledTracks[file] = (not self:GetChecked()) and true or nil
            if guiRefresh then guiRefresh() end
        end)
        jukeboxChecks[file] = cb

        local playBtn = CreateFrame("Button", nil, scrollChild, "UIPanelButtonTemplate")
        playBtn:SetSize(44, 18)
        playBtn:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        playBtn:SetText("Play")
        playBtn:SetScript("OnClick", function()
            PlaySpecificTrack(file, "test", false)
        end)

        local lbl = scrollChild:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", playBtn, "RIGHT", 8, 0)
        lbl:SetText(FormatTrackName(file))
    end

    -- Bottom Now Playing bar
    local statusText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusText:SetPoint("BOTTOM", 0, 14)
    statusText:SetWidth(530)
    statusText:SetJustifyH("CENTER")

    guiRefresh = function()
        enableCB:SetChecked(db.enabled)
        shuffleCB:SetChecked(db.shuffle)
        bossCB:SetChecked(db.bossOnly)
        raidCB:SetChecked(db.pauseInRaids)
        bgCB:SetChecked(db.bgContinuous)
        minimapCB:SetChecked(db.showMinimap ~= false)
        zoneCB:SetChecked(db.wc3ZoneMix)
        victoryCB:SetChecked(db.playVictory)
        defeatCB:SetChecked(db.playDefeat)
        shortCB:SetChecked(db.shortFanfare)
        fadeCB:SetChecked(db.fadeOut ~= false)
        toastCB:SetChecked(db.showToast ~= false)

        graceSlider._updating = true
        local grace = math.floor((db.chainPullGrace or 8) + 0.5)
        graceSlider:SetValue(grace)
        graceSlider.titleFS:SetText("Chain-Pull Continuity: " .. grace .. "s")
        graceSlider._updating = false

        delaySlider._updating = true
        local delay = math.floor((db.combatDelay or 0) + 0.5)
        delaySlider:SetValue(delay)
        delaySlider.titleFS:SetText("Combat Start Delay: " .. delay .. "s")
        delaySlider._updating = false

        zoneChanceSlider._updating = true
        local zc = math.floor((db.zoneMixChance or 40) + 0.5)
        zoneChanceSlider:SetValue(zc)
        zoneChanceSlider.titleFS:SetText("WC3 Zone Mix Chance: " .. zc .. "%")
        zoneChanceSlider._updating = false

        volSlider._updating = true
        local pct = math.floor(((db.volume or 0.7) * 100) + 0.5)
        volSlider:SetValue(pct)
        volSlider.titleFS:SetText("Combat Music Volume: " .. pct .. "%")
        volSlider._updating = false

        for k, b in pairs(gameBtns) do
            if db.game == k then b:LockHighlight() else b:UnlockHighlight() end
        end
        for k, b in pairs(styleBtns) do
            if db.style == k then b:LockHighlight() else b:UnlockHighlight() end
        end
        for k, b in pairs(raceBtns) do
            if db.race == k then b:LockHighlight() else b:UnlockHighlight() end
        end
        for file, cb in pairs(jukeboxChecks) do
            cb:SetChecked(not (db.disabledTracks and db.disabledTracks[file]))
        end

        if playMode and lastTrack then
            local tag = (playMode == "zone") and "|cff66ccffZone Mix:|r "
                or (playMode == "stinger") and "|cffffd100Fanfare:|r "
                or "|cff00ff00Now Playing:|r "
            statusText:SetText(tag .. FormatTrackName(lastTrack))
        else
            statusText:SetText("|cffaaaaaaReady:|r " .. #GetActivePool() .. " combat tracks in pool")
        end
    end

    f:SetScript("OnShow", function()
        if guiRefresh then guiRefresh() end
    end)

    f:Hide()
    guiFrame = f
    return f
end

local function ToggleGUI()
    local f = CreateOptionsGUI()
    if f:IsShown() then f:Hide() else f:Show() end
end

-- Native WoW Escape -> Options -> AddOns registration
local function RegisterBlizzardOptions()
    if not (Settings and Settings.RegisterCanvasLayoutCategory) then return end
    local panel = CreateFrame("Frame")
    panel.name = "Warcraft Legacy Music"
    local hdr = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    hdr:SetPoint("TOPLEFT", 16, -16)
    hdr:SetText("Warcraft Legacy Music")
    local desc = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", 16, -44)
    desc:SetText("WC1, WC2 (+ Dark Portal), and WC3 (+ Frozen Throne & Forsaken Kingdom) music in WoW.")
    local openBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    openBtn:SetSize(220, 26)
    openBtn:SetPoint("TOPLEFT", 16, -74)
    openBtn:SetText("Open Settings & Jukebox")
    openBtn:SetScript("OnClick", function() ToggleGUI() end)
    local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
end

-- Global functions for Bindings.xml & Retail Addon Compartment
function WarcraftLegacyMusic_ToggleGUI()
    InitDB()
    ToggleGUI()
end

function WarcraftLegacyMusic_NextTrack()
    InitDB()
    StartCombatMusic("test", true)
end

function WarcraftLegacyMusic_StopMusic()
    InitDB()
    StopAddonMusic()
    Print("Stopped.")
end

function WarcraftLegacyMusic_ToggleEnabled()
    InitDB()
    db.enabled = not db.enabled
    if not db.enabled then StopAddonMusic() end
    Print("Combat music: " .. (db.enabled and "ON" or "OFF"))
    if guiRefresh then guiRefresh() end
end

function WarcraftLegacyMusic_OnAddonCompartmentClick(_, buttonName)
    InitDB()
    if buttonName == "RightButton" then
        StartCombatMusic("test", true)
    else
        ToggleGUI()
    end
end

-- =========================================================================
-- Minimap Button (Cross-Client FileDataIDs)
-- =========================================================================
local function CreateMinimapButton()
    local btn = CreateFrame("Button", "WarcraftLegacyMusicMinimapButton", Minimap)
    btn:SetSize(31, 31)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:SetHighlightTexture(136477)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")

    local overlay = btn:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture(136430)
    overlay:SetPoint("TOPLEFT")

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(22, 22)
    bg:SetTexture(136467)
    bg:SetPoint("CENTER")

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetTexture(133841)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon:SetPoint("CENTER")

    local function UpdatePosition()
        local angle = math.rad(db.minimapAngle or 220)
        local radius = (Minimap:GetWidth() / 2) + 5
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
    end

    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            db.minimapAngle = math.deg(math.atan2(cy - my, cx - mx))
            UpdatePosition()
        end)
    end)

    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    btn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            StartCombatMusic("test", true)
        else
            ToggleGUI()
        end
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Warcraft Legacy Music", 1, 0.82, 0)
        GameTooltip:AddLine("Left-Click: Open Settings & Jukebox", 1, 1, 1)
        GameTooltip:AddLine("Right-Click: Play / Skip Track", 1, 1, 1)
        GameTooltip:AddLine("Drag: Move Button", 0.7, 0.7, 0.7)
        GameTooltip:AddLine(" ")
        if playMode and lastTrack then
            GameTooltip:AddLine("Playing: " .. FormatTrackName(lastTrack), 0.4, 1, 0.4)
        else
            local z = GetRealZoneText()
            GameTooltip:AddLine("Playing: WoW Zone Music" .. (z and z ~= "" and (" (" .. z .. ")") or ""), 0.6, 0.85, 1)
        end
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    UpdatePosition()
    if db.showMinimap == false then btn:Hide() end
    minimapBtn = btn
end

-- =========================================================================
-- Events & Slash Commands
-- =========================================================================
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LOGOUT")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("PLAYER_DEAD")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")

local function FinishCombatMusic()
    if db and db.enabled and db.playVictory and not UnitIsDeadOrGhost("player") then
        PlayStinger("victory")
    else
        FadeOutAndStop(1.5)
    end
end

frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        InitDB()
        CreateMinimapButton()
        RegisterBlizzardOptions()
    elseif event == "PLAYER_ENTERING_WORLD" then
        OnZoneChanged()
    elseif event == "PLAYER_LOGOUT" then
        RestoreMusicVolume()
    elseif event == "PLAYER_REGEN_DISABLED" then
        wasInCombat = true
        TryTriggerCombatMusic()
    elseif event == "PLAYER_TARGET_CHANGED" or event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        if wasInCombat and db and db.bossOnly then
            TryTriggerCombatMusic()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        local playedCombat = (playMode == "combat")
        wasInCombat = false
        local _, instType = IsInInstance()
        if db and db.bgContinuous and instType == "pvp" then
            return
        end
        if playedCombat then
            local grace = tonumber(db and db.chainPullGrace) or 0
            if grace > 0 and not UnitIsDeadOrGhost("player") and C_Timer and C_Timer.NewTimer then
                if graceTimer then graceTimer:Cancel() end
                graceTimer = C_Timer.NewTimer(grace, function()
                    graceTimer = nil
                    if not wasInCombat and playMode == "combat" then
                        FinishCombatMusic()
                    end
                end)
            else
                FinishCombatMusic()
            end
        elseif delayTimer then
            StopAddonMusic()
        end
    elseif event == "PLAYER_DEAD" then
        wasInCombat = false
        if db and db.enabled and db.playDefeat then
            PlayStinger("defeat")
        else
            StopAddonMusic()
        end
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        OnZoneChanged()
    end
end)

SLASH_WARCRAFTLEGACYMUSIC1 = "/wlm"
SLASH_WARCRAFTLEGACYMUSIC2 = "/wccombat"
SLASH_WARCRAFTLEGACYMUSIC3 = "/wcmusic"
SlashCmdList["WARCRAFTLEGACYMUSIC"] = function(msg)
    InitDB()
    local cmd = (msg or ""):match("^%s*(%S+)")
    cmd = cmd and cmd:lower() or ""

    if cmd == "" then
        ToggleGUI()
    elseif cmd == "on" then
        db.enabled = true
        Print("Enabled.")
    elseif cmd == "off" then
        db.enabled = false
        StopAddonMusic()
        Print("Disabled.")
    elseif cmd == "test" or cmd == "next" or cmd == "skip" then
        StartCombatMusic("test", true)
    elseif cmd == "stop" then
        StopAddonMusic()
        Print("Stopped.")
    elseif cmd == "minimap" then
        db.showMinimap = not (db.showMinimap ~= false)
        if minimapBtn then
            if db.showMinimap then minimapBtn:Show() else minimapBtn:Hide() end
        end
        Print("Minimap button: " .. (db.showMinimap and "SHOWN" or "HIDDEN"))
    else
        ToggleGUI()
    end
    if guiRefresh then guiRefresh() end
end
