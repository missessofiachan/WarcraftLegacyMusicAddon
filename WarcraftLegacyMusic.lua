local ADDON_NAME = "WarcraftLegacyMusic"
local BASE_PATH = "Interface\\AddOns\\WarcraftLegacyMusic\\Music\\"

local DEFAULTS = {
    enabled = true,
    game = "all",          -- "wc1", "wc2", "wc12", "wc3", "all"
    style = "both",        -- "classic", "remastered", "both"
    race = "auto",         -- "auto" (Alliance=Human, Horde=Orc), "human", "orc", "both"
    shuffle = true,        -- true = non-repeating shuffle, false = sequential
    bossOnly = false,      -- true = only play combat music vs Boss/Elite
    combatDelay = 0,       -- seconds (0-5) before combat music kicks in
    wc3ZoneMix = true,     -- mix WC3 race music into matching WoW zones
    zoneMixChance = 40,    -- 0-100% chance on zone entry
    playVictory = true,    -- play Victory fanfare when surviving combat
    playDefeat = true,     -- play Defeat fanfare when dying
    shortFanfare = true,   -- true = 5s jingle, false = full track duration
    fadeOut = true,        -- smoothly fade out combat & fanfare music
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
    -- Human
    ["Elwynn Forest"] = "human", ["Stormwind City"] = "human", ["Westfall"] = "human",
    ["Redridge Mountains"] = "human", ["Duskwood"] = "human", ["Hillsbrad Foothills"] = "human",
    ["Arathi Highlands"] = "human", ["Wetlands"] = "human", ["Alterac Mountains"] = "human",
    ["Dustwallow Marsh"] = "human", ["Boralus"] = "human", ["Tiragarde Sound"] = "human",
    ["Stormsong Valley"] = "human", ["Drustvar"] = "human",
    -- Night Elf
    ["Teldrassil"] = "nightelf", ["Darnassus"] = "nightelf", ["Darkshore"] = "nightelf",
    ["Ashenvale"] = "nightelf", ["Felwood"] = "nightelf", ["Moonglade"] = "nightelf",
    ["Feralas"] = "nightelf", ["Winterspring"] = "nightelf", ["Mount Hyjal"] = "nightelf",
    ["Val'sharah"] = "nightelf", ["Amirdrassil"] = "nightelf", ["Bel'ameth"] = "nightelf",
    -- Orc
    ["Durotar"] = "orc", ["Orgrimmar"] = "orc", ["The Barrens"] = "orc",
    ["Northern Barrens"] = "orc", ["Southern Barrens"] = "orc", ["Stonetalon Mountains"] = "orc",
    ["Desolace"] = "orc", ["Nagrand"] = "orc", ["Hellfire Peninsula"] = "orc",
    ["Frostfire Ridge"] = "orc", ["Gorgrond"] = "orc", ["Thousand Needles"] = "orc",
    -- Undead / Forsaken
    ["Tirisfal Glades"] = "undead", ["Undercity"] = "undead", ["Silverpine Forest"] = "undead",
    ["Western Plaguelands"] = "undead", ["Eastern Plaguelands"] = "undead", ["Ghostlands"] = "undead",
    ["Icecrown"] = "undead", ["Dragonblight"] = "undead", ["Howling Fjord"] = "undead",
    ["Grizzly Hills"] = "undead", ["Naxxramas"] = "undead", ["Maldraxxus"] = "undead",
    ["Revendreth"] = "undead",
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
}

local db
local playMode = nil        -- nil | "combat" | "test" | "stinger" | "zone"
local wasInCombat = false
local warnedMuted = false
local trackTimer = nil
local fadeTicker = nil
local delayTimer = nil
local seqIndex = 0
local lastTrack = nil
local lastZoneName = nil
local guiFrame = nil
local guiRefresh = nil
local minimapBtn = nil

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[Warcraft Legacy Music]|r " .. tostring(msg))
end

local function GetTrackDuration(path, fallback)
    local d = WLM_TRACK_DURATIONS and WLM_TRACK_DURATIONS[path]
    if d and d > 0 then
        return d
    end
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
    db = WarcraftLegacyMusicDB
    -- Recover normal music volume if previous session reloaded/crashed mid-combat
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
                    if MatchesGameFilter(file) then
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
    if trackTimer then
        trackTimer:Cancel()
        trackTimer = nil
    end
    if fadeTicker then
        fadeTicker:Cancel()
        fadeTicker = nil
    end
    if delayTimer then
        delayTimer:Cancel()
        delayTimer = nil
    end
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
StartCombatMusic = function(mode, announce)
    CancelTimers()
    local track = PickNextTrack()
    if not track then return end
    CheckMusicEnabled()
    ApplyCombatVolume()
    PlayMusic(BASE_PATH .. track)
    playMode = mode or "combat"
    if announce then
        Print("Playing: " .. FormatTrackName(track))
    end
    if guiRefresh then guiRefresh() end

    -- Auto-advance to the next track when this song ends in long fights / test mode
    if C_Timer and C_Timer.NewTimer then
        local dur = GetTrackDuration(track, 180)
        trackTimer = C_Timer.NewTimer(dur + 0.5, function()
            trackTimer = nil
            if playMode == "combat" and wasInCombat and db and db.enabled then
                StartCombatMusic("combat", false)
            elseif playMode == "test" then
                StartCombatMusic("test", false)
            end
        end)
    end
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
                if playMode ~= "stinger" or wasInCombat then
                    return
                end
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
    if not db or wasInCombat or InCombatLockdown() then
        return
    end
    local zone = GetRealZoneText()
    if zone == lastZoneName then
        return
    end
    lastZoneName = zone

    -- Always stop any previous WC3 zone track so it never bleeds into another zone or dungeon
    if playMode == "zone" then
        StopAddonMusic()
    end

    if not db.enabled or not db.wc3ZoneMix then
        return
    end
    local race = zone and ZONE_RACES[zone]
    if not race then return end

    local chance = tonumber(db.zoneMixChance) or 40
    if chance <= 0 or math.random(1, 100) > chance then
        return
    end

    local list = WC3_ZONE_TRACKS[race]
    if not list or #list == 0 then return end
    local pool = {}
    for _, file in ipairs(list) do
        local isRemaster = (file:sub(1, 14) == "wc3_remastered")
        if db.style == "both"
            or (db.style == "classic" and not isRemaster)
            or (db.style == "remastered" and isRemaster) then
            pool[#pool + 1] = file
        end
    end
    if #pool == 0 then pool = list end

    local chosen = pool[math.random(1, #pool)]
    -- Ambient zone mix uses WoW's normal music volume (does not override Sound_MusicVolume)
    PlayMusic(BASE_PATH .. chosen)
    playMode = "zone"
    lastTrack = chosen
    if guiRefresh then guiRefresh() end

    -- Play once for exact duration, then hand back seamlessly to WoW's native zone music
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
    if not wasInCombat or not db or not db.enabled or playMode == "combat" or delayTimer then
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
-- Cross-Client 2-Column Settings GUI Window (Classic / Forever / Retail 12.x)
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
    if s.SetObeyStepOnDrag then
        s:SetObeyStepOnDrag(true)
    end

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
    f:SetSize(560, 380)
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
    title:SetPoint("TOP", 0, -14)
    title:SetText("Warcraft Legacy Music")

    local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -4, -4)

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

    -- LEFT COLUMN: Combat Music
    local col1Header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    col1Header:SetPoint("TOPLEFT", 22, -40)
    col1Header:SetText("|cffffd100Combat Music|r")

    local enableCB = MakeCheck(f, 18, -58, "Enable Combat Music", function(v)
        db.enabled = v
        if not v then StopAddonMusic() end
    end)
    local shuffleCB = MakeCheck(f, 18, -84, "Shuffle Tracks", function(v)
        db.shuffle = v
        seqIndex = 0
    end)
    local bossCB = MakeCheck(f, 18, -110, "Boss / Elite Only", function(v)
        db.bossOnly = v
    end)

    -- Combat Game buttons
    local gameLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    gameLabel:SetPoint("TOPLEFT", 22, -142)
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
        local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        b:SetSize(48, 20)
        b:SetPoint("TOPLEFT", 20 + (i - 1) * 51, -156)
        b:SetText(opt.label)
        b:SetScript("OnClick", function()
            db.game = opt.key
            seqIndex = 0
            if guiRefresh then guiRefresh() end
        end)
        gameBtns[opt.key] = b
    end

    -- Style buttons
    local styleLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    styleLabel:SetPoint("TOPLEFT", 22, -184)
    styleLabel:SetText("Music Style:")
    local styleBtns = {}
    local styleOpts = {
        { key = "classic", label = "Classic" },
        { key = "remastered", label = "Remastered" },
        { key = "both", label = "Both" },
    }
    for i, opt in ipairs(styleOpts) do
        local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        b:SetSize(80, 20)
        b:SetPoint("TOPLEFT", 20 + (i - 1) * 84, -198)
        b:SetText(opt.label)
        b:SetScript("OnClick", function()
            db.style = opt.key
            seqIndex = 0
            if guiRefresh then guiRefresh() end
        end)
        styleBtns[opt.key] = b
    end

    -- Race buttons
    local raceLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    raceLabel:SetPoint("TOPLEFT", 22, -226)
    raceLabel:SetText("Race / Faction:")
    local raceBtns = {}
    local raceOpts = {
        { key = "auto", label = "Auto" },
        { key = "human", label = "Human" },
        { key = "orc", label = "Orc" },
        { key = "both", label = "Both" },
    }
    for i, opt in ipairs(raceOpts) do
        local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        b:SetSize(59, 20)
        b:SetPoint("TOPLEFT", 20 + (i - 1) * 63, -240)
        b:SetText(opt.label)
        b:SetScript("OnClick", function()
            db.race = opt.key
            seqIndex = 0
            if guiRefresh then guiRefresh() end
        end)
        raceBtns[opt.key] = b
    end

    -- Combat Start Delay slider
    local delaySlider = MakeCrossClientSlider(f, 24, -282, 244, 0, 5, 1, "0s", "5s", function(sec, lbl)
        db.combatDelay = sec
        lbl:SetText("Combat Start Delay: " .. sec .. "s")
    end)

    -- Show Minimap Button checkbox
    local minimapCB = MakeCheck(f, 18, -314, "Show Minimap Button", function(v)
        db.showMinimap = v
        if minimapBtn then
            if v then minimapBtn:Show() else minimapBtn:Hide() end
        end
    end)

    -- RIGHT COLUMN: Zones & Fanfares
    local col2X = 296
    local col2Header = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    col2Header:SetPoint("TOPLEFT", col2X + 4, -40)
    col2Header:SetText("|cffffd100Zones & Fanfares|r")

    local zoneCB = MakeCheck(f, col2X, -58, "Mix WC3 Music in Matching Zones", function(v)
        db.wc3ZoneMix = v
        if not v and playMode == "zone" then
            StopAddonMusic()
        end
    end)

    local zoneChanceSlider = MakeCrossClientSlider(f, col2X + 6, -106, 234, 0, 100, 5, "0%", "100%", function(pct, lbl)
        db.zoneMixChance = pct
        lbl:SetText("WC3 Zone Mix Chance: " .. pct .. "%")
    end)

    local victoryCB = MakeCheck(f, col2X, -142, "Victory Fanfare on Survive", function(v)
        db.playVictory = v
    end)
    local defeatCB = MakeCheck(f, col2X, -168, "Defeat Fanfare on Death", function(v)
        db.playDefeat = v
    end)
    local shortCB = MakeCheck(f, col2X, -194, "Short Fanfare (5s jingle)", function(v)
        db.shortFanfare = v
    end)
    local fadeCB = MakeCheck(f, col2X, -220, "Smooth Fade-Out (Combat & Fanfare)", function(v)
        db.fadeOut = v
    end)

    local volSlider = MakeCrossClientSlider(f, col2X + 6, -266, 234, 0, 100, 5, "0%", "100%", function(pct, lbl)
        db.volume = pct / 100
        lbl:SetText("Combat Music Volume: " .. pct .. "%")
        if playMode == "combat" or playMode == "test" or playMode == "stinger" then
            SetCVar("Sound_MusicVolume", string.format("%.2f", db.volume))
        end
    end)

    -- Test / Skip / Stop buttons
    local testBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    testBtn:SetSize(116, 24)
    testBtn:SetPoint("TOPLEFT", col2X + 4, -310)
    testBtn:SetText("Play / Skip Track")
    testBtn:SetScript("OnClick", function()
        StartCombatMusic("test", false)
    end)

    local stopBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    stopBtn:SetSize(116, 24)
    stopBtn:SetPoint("TOPLEFT", col2X + 126, -310)
    stopBtn:SetText("Stop Music")
    stopBtn:SetScript("OnClick", function()
        StopAddonMusic()
    end)

    -- Bottom Now Playing bar
    local statusText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusText:SetPoint("BOTTOM", 0, 16)
    statusText:SetWidth(520)
    statusText:SetJustifyH("CENTER")

    guiRefresh = function()
        enableCB:SetChecked(db.enabled)
        shuffleCB:SetChecked(db.shuffle)
        bossCB:SetChecked(db.bossOnly)
        minimapCB:SetChecked(db.showMinimap ~= false)
        zoneCB:SetChecked(db.wc3ZoneMix)
        victoryCB:SetChecked(db.playVictory)
        defeatCB:SetChecked(db.playDefeat)
        shortCB:SetChecked(db.shortFanfare)
        fadeCB:SetChecked(db.fadeOut ~= false)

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

-- Retail Addon Compartment callback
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
    btn:SetHighlightTexture(136477) -- UI-Minimap-ZoomButton-Highlight
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")

    local overlay = btn:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture(136430) -- MiniMap-TrackingBorder
    overlay:SetPoint("TOPLEFT")

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(22, 22)
    bg:SetTexture(136467) -- UI-Minimap-Background
    bg:SetPoint("CENTER")

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetTexture(133841) -- INV_Misc_Drum_01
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
        GameTooltip:AddLine("Left-Click: Open Settings", 1, 1, 1)
        GameTooltip:AddLine("Right-Click: Play / Skip Track", 1, 1, 1)
        GameTooltip:AddLine("Drag: Move Button", 0.7, 0.7, 0.7)
        if playMode and lastTrack then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Playing: " .. FormatTrackName(lastTrack), 0.4, 1, 0.4)
        end
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    UpdatePosition()
    if db.showMinimap == false then
        btn:Hide()
    end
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

frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        InitDB()
        CreateMinimapButton()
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
        if playedCombat and db and db.enabled and db.playVictory and not UnitIsDeadOrGhost("player") then
            PlayStinger("victory")
        elseif playedCombat then
            FadeOutAndStop(1.5)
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
