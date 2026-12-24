-- DeviceLayout: one Edit Mode layout per device.
-- The setting is in account-wide SavedVariables. Each WoW install (PC, Steam Deck)
-- keeps its own WTF folder, so the setting is per device, not per character.
-- The layout is stored by name, because layout numbers change when layouts are added.

local ADDON = ...
local f = CreateFrame("Frame")
local ready = false      -- true after the first apply at login
local applying = false   -- true while we wait for our own layout change
local pending = false    -- apply after combat

local function Print(msg)
    print("|cff66ccffDeviceLayout|r: " .. msg)
end

local function DB()
    DeviceLayoutDB = DeviceLayoutDB or {}
    return DeviceLayoutDB
end

-- Full list as Blizzard numbers it: preset layouts first, then saved layouts.
local function AllLayouts()
    local info = C_EditMode.GetLayouts()
    if not info then return nil end
    local list = {}
    local presets = EditModePresetLayoutManager and EditModePresetLayoutManager.GetCopyOfPresetLayouts
        and EditModePresetLayoutManager:GetCopyOfPresetLayouts() or {}
    for _, l in ipairs(presets) do list[#list + 1] = l.layoutName end
    -- If preset names are missing, keep the numbers right anyway.
    if #list == 0 then
        local numPresets = Enum.EditModePresetLayoutsMeta and Enum.EditModePresetLayoutsMeta.NumValues or 0
        for i = 1, numPresets do list[i] = "Preset " .. i end
    end
    for _, l in ipairs(info.layouts or {}) do list[#list + 1] = l.layoutName end
    return list, info.activeLayout
end

local function FindLayout(name)
    local list = AllLayouts()
    if not list or not name then return nil end
    local want = name:lower()
    for i, n in ipairs(list) do
        if n and n:lower() == want then return i, n end
    end
end

local function ActiveName()
    local list, active = AllLayouts()
    return list and active and list[active]
end

local function Apply(quiet)
    local name = DB().layout
    if not name then return end
    if InCombatLockdown() then pending = true return end
    local index = FindLayout(name)
    if not index then
        if not quiet then Print("Layout \"" .. name .. "\" not found. Type /devicelayout to see the list.") end
        return
    end
    local _, active = AllLayouts()
    if active == index then return end
    applying = true
    C_EditMode.SetActiveLayout(index)
    C_Timer.After(1, function() applying = false end)
    if not quiet then Print("Layout set to \"" .. name .. "\".") end
end

f:RegisterEvent("EDIT_MODE_LAYOUTS_UPDATED")
f:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if pending then pending = false Apply(true) end
    elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
        if ready then C_Timer.After(0.5, function() Apply(true) end) end
    elseif event == "EDIT_MODE_LAYOUTS_UPDATED" then
        if not ready then
            ready = true
            C_Timer.After(0.5, function() Apply(true) end)
        elseif not applying and EditModeManagerFrame and EditModeManagerFrame:IsShown() then
            -- The user picked a layout in Edit Mode: remember it for this device.
            local name = ActiveName()
            if name and name ~= DB().layout then
                DB().layout = name
                Print("This device now uses \"" .. name .. "\".")
            end
        end
    end
end)

SLASH_DEVICELAYOUT1 = "/devicelayout"
SlashCmdList.DEVICELAYOUT = function(msg)
    msg = strtrim(msg or "")
    local cmd = msg:lower()
    if cmd == "" then
        Print("This device: " .. (DB().layout and ("\"" .. DB().layout .. "\"") or "not set") .. ".")
        local list, active = AllLayouts()
        for i, n in ipairs(list or {}) do
            print(("  %d. %s%s"):format(i, n, i == active and "  (active)" or ""))
        end
        Print("Pick a layout in Edit Mode, or type /devicelayout <name or number>. /devicelayout off clears it.")
    elseif cmd == "off" then
        DB().layout = nil
        Print("Cleared. This device will not change layouts.")
    elseif cmd == "save" then
        DB().layout = ActiveName()
        Print("This device now uses \"" .. tostring(DB().layout) .. "\".")
    else
        local list = AllLayouts() or {}
        local n = tonumber(cmd)
        local name = n and list[n] or select(2, FindLayout(msg))
        if not name then Print("No layout \"" .. msg .. "\".") return end
        DB().layout = name
        Print("This device now uses \"" .. name .. "\".")
        Apply(true)
    end
end
