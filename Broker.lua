-- SPF's files can finish initializing after its TOC dependency has loaded.
-- Acquire the public API only when it has actually been published.
local api
local icon = "Interface\\AddOns\\ShortestPathForever\\media\\Icon"
local addonLabel = "Shortest Path Forever"

local function Destination(journey)
    local title = journey.goal.title
    return title and title ~= "" and title or "Unnamed destination"
end

local function ShortDestination(journey)
    local title = Destination(journey):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    local characterCount, lastCharacter = 0, 1
    -- A UTF-8 character starts at every byte outside the continuation range.
    for byteIndex in title:gmatch("()[^\128-\191]") do
        characterCount = characterCount + 1
        if characterCount > 22 then
            return title:sub(1, lastCharacter - 1):gsub("%s+$", "") .. "…"
        end
        lastCharacter = byteIndex
    end
    return title
end

local function Owner(journey)
    if UnitIsGhost("player") then return "Corpse run" end
    return journey.owner or "Player waypoint"
end

local function Status(reason)
    return reason == "loading" and "Planning route…" or "No active journey"
end

local function OpenMap(journey)
    local mapID = journey and journey.goal.map
    if ForeverCore.OpenMap(mapID) then return end
    local info = mapID and C_Map.GetMapInfo(mapID)
    print(info and ("SPF: Open the world map to %s."):format(info.name) or "SPF: Open the world map.")
end

local function BindingHandler(name)
    local button = _G["ShortestPathForever" .. name .. "Button"]
    return button and button:GetScript("OnClick")
end

local function SameDestination(first, second)
    return first.owner == second.owner and first.goal.map == second.goal.map
        and first.goal.x == second.goal.x and first.goal.y == second.goal.y
end

local function ActiveGuide()
    local guide = _G.RXP
    local profile = guide and guide.settings and guide.settings.profile
    if guide and guide.currentGuide and profile and profile.showEnabled ~= false then return guide end
end

local function CurrentWaypoint(guide)
    local element = guide and guide.arrowFrame and guide.arrowFrame.element
    if not element or not element.arrow or not element.step or not element.step.active then return end
    if element.skip or element.hidden or (element.generated and element.generated ~= 0)
        or (element.text and element.completed)
        or (element.parent and (element.parent.completed or element.parent.skip)) then return end
    local map, x, y = element.zone, element.x, element.y
    if not (type(map) == "number" and map > 0 and map % 1 == 0
        and type(x) == "number" and x >= 0 and x <= 100
        and type(y) == "number" and y >= 0 and y <= 100) then return end
    -- RXP's arrow can retain an element after the guide removes its waypoint.
    for _, waypoint in ipairs(guide.activeWaypoints or {}) do
        if waypoint == element then return element end
    end
end

local function RouteToGuideStep()
    local element = CurrentWaypoint(ActiveGuide())
    if not element then
        print("SPF: The current RestedXP step has no active waypoint.")
        return
    end
    if InCombatLockdown() or UnitIsDeadOrGhost("player") then
        print("SPF: Route to the guide step when alive and out of combat.")
        return
    end
    local title = element.title or element.step.arrowtext or element.step.title or "RestedXP step"
    if not api.Navigate("Shortest Path Forever Broker", element.zone, element.x / 100, element.y / 100, title) then
        print("SPF: Could not start a route to the current RestedXP step.")
    end
end

local function ShowMenu(frame)
    local journey, reason = api.Journey()
    ForeverCore.ContextMenu(frame, function(_, menu)
        menu:CreateTitle(journey and (Destination(journey) .. " · " .. Owner(journey)) or Status(reason))
        menu:CreateButton("Show on world map", function() OpenMap(api.Journey()) end)

        local routeToPin = BindingHandler("TravelToPin")
        local routeToQuest = BindingHandler("TravelToTrackedQuest")
        if routeToPin then menu:CreateButton("Route to my map pin", routeToPin) end
        if routeToQuest then menu:CreateButton("Route to my tracked quest", routeToQuest) end
        if ActiveGuide() and type(api.Navigate) == "function" then
            menu:CreateButton("Route to current RXP step", RouteToGuideStep)
        end

        local command = SlashCmdList.SHORTESTPATHFOREVER
        if command then
            menu:CreateButton("Journey stops…", function() command("stops") end)
        end

        local clear = BindingHandler("ClearJourney")
        if clear and journey and not UnitIsGhost("player") then
            menu:CreateDivider()
            menu:CreateButton("Clear journey", function()
                local current = api.Journey()
                if current and not UnitIsGhost("player") and SameDestination(journey, current) then
                    clear()
                else
                    print("SPF: The journey changed. Open the broker menu again to clear the current route.")
                end
            end)
        end
    end)
end

local function ShowTooltip(tooltip)
    tooltip:AddLine(addonLabel)
    local journey, reason = api.Journey()
    if journey then
        tooltip:AddDoubleLine("Destination", Destination(journey), 1, 1, 1, 1, 1, 1)
        tooltip:AddDoubleLine("Owner", Owner(journey), 1, 1, 1, 1, 1, 1)
        if journey.secondsLeft and journey.secondsLeft > 0 then
            local seconds = math.ceil(journey.secondsLeft)
            tooltip:AddDoubleLine("ETA", ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60), 1, 1, 1, 1, 1, 1)
        end
    else
        tooltip:AddLine(Status(reason), 0.7, 0.7, 0.7)
    end
    tooltip:AddLine(" ")
    tooltip:AddLine("Left-click: World map   Right-click: Journey menu", 0.75, 0.75, 0.75)
end

local function RegisterBroker()
    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    if not ldb then return end

    local broker = ldb:NewDataObject(addonLabel, {
        type = "data source",
        label = addonLabel,
        text = "",
        icon = icon,
        OnTooltipShow = ShowTooltip,
        OnClick = function(frame, button)
            if button == "LeftButton" then
                OpenMap(api.Journey())
            elseif button == "RightButton" then
                ShowMenu(frame)
            end
        end,
    })

    local function Refresh()
        local journey, reason = api.Journey()
        local text = journey and ShortDestination(journey) or (reason == "loading" and "Routing…" or "")
        if broker.text ~= text then broker.text = text end
    end

    api.Subscribe(function(changes)
        if changes.active or changes.started or changes.changed or changes.ended or changes.stop or changes.replan then
            Refresh()
        end
    end)
    Refresh()
    return true
end

local loader = CreateFrame("Frame")
local registered, readyHooked, queued = false, false, false

local function TryRegister()
    if registered then return true end
    local spf = _G.ShortestPathForever
    local candidate = type(spf) == "table" and spf.API
    if type(candidate) ~= "table" or type(candidate.Journey) ~= "function"
        or type(candidate.Subscribe) ~= "function" or type(ForeverCore) ~= "table" then
        return false
    end
    api = candidate
    if not RegisterBroker() then return false end
    registered = true
    loader:UnregisterAllEvents()
    return true
end

local function QueueTry()
    if registered or queued then return end
    queued = true
    -- ForeverCore runs host initialization callbacks in registration order.
    -- Try on the following frame so SPF's publication can finish first.
    C_Timer.After(0, function()
        queued = false
        TryRegister()
    end)
end

local function WatchCoreReady()
    if registered or readyHooked then return end
    local coreLoader = _G.ForeverCoreLoader
    if type(coreLoader) == "table" and type(coreLoader.OnReady) == "function" then
        readyHooked = true
        coreLoader.OnReady(QueueTry)
    end
end

loader:SetScript("OnEvent", function()
    WatchCoreReady()
    if not TryRegister() then QueueTry() end
end)
for _, event in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
    loader:RegisterEvent(event)
end
WatchCoreReady()
TryRegister()
