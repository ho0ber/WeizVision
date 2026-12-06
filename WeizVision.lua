local SPELL = "Mind Vision"

local buttons = {}
local pending

local function sync(button)
    if InCombatLockdown() then
        pending = true
        return
    end
    local name = (button:GetAttribute("macrotext1") or ""):match("^/target (.+)$")
    button:SetAttribute("shift-type1", "macro")
    -- /cleartarget first, so a /target that finds nobody can't send the cast to the old target.
    button:SetAttribute("shift-macrotext1",
        name and ("/cleartarget\n/target " .. name .. "\n/cast [exists] " .. SPELL) or "")
end

local function onSetAttribute(button, key)
    if key == "macrotext1" then sync(button) end
end

-- WeizForever (and WorldPVP, same frame names) builds its bars lazily and can add more later, so keep looking for new ones.
local function scan()
    local bar = _G["WorldPVP_PlayerBar" .. (#buttons + 1)]
    while bar and bar.Button do
        buttons[#buttons + 1] = bar.Button
        hooksecurefunc(bar.Button, "SetAttribute", onSetAttribute)
        sync(bar.Button)
        bar = _G["WorldPVP_PlayerBar" .. (#buttons + 1)]
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        scan()
        C_Timer.NewTicker(1, scan)
    elseif pending then
        pending = nil
        for _, button in ipairs(buttons) do sync(button) end
    end
end)
