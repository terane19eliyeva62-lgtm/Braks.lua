--[[
    Tactical: SWAT Simulator
    Creator: We Have Motives
    GUI: Pişik temalı (Cat Shape) | Mobile-Friendly | Draggable
    Features: Aim Assist, Aimlock, ESP, Skeleton, Aim Distance, Outfit Changer
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

------------------------------------------------------------
-- STATE
------------------------------------------------------------
local State = {
    AimAssist = false,
    Aimlock = false,
    ESP = false,
    Skeleton = false,
    AimDistance = false,
    OutfitChanger = false,
    AimAssistRange = 200,
    AimlockRange = 500,
    FOVSize = 120,
    ESPColor = Color3.fromRGB(0, 255, 170),
}

------------------------------------------------------------
-- CLEANUP
------------------------------------------------------------
local function safeDisconnect(conn)
    if conn then pcall(function() conn:Disconnect() end) end
end

------------------------------------------------------------
-- NPC FINDER
------------------------------------------------------------
local function getNPCs()
    local list = {}
    for _, model in ipairs(Workspace:GetDescendants()) do
        if model:IsA("Model") then
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Parent and hum.Health > 0 then
                local root = model:FindFirstChild("HumanoidRootPart")
                if root then
                    table.insert(list, { model = model, hum = hum, root = root })
                end
            end
        end
    end
    return list
end

------------------------------------------------------------
-- MAIN GUI (Cat)
------------------------------------------------------------
local function createCatMenu()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SwatCatGui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local Main = Instance.new("Frame")
    Main.Name = "Main"
    Main.Size = UDim2.new(0, 260, 0, 420)
    Main.Position = UDim2.new(0.5, -130, 0.5, -210)
    Main.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
    Main.BorderSizePixel = 0
    Main.Active = true
    Main.Parent = ScreenGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 18)
    Corner.Parent = Main

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(255, 170, 200)
    Stroke.Thickness = 2
    Stroke.Parent = Main

    --------------------------------------------------------
    -- CAT HEAD (top bar)
    --------------------------------------------------------
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 46)
    Title.BackgroundTransparency = 1
    Title.Text = "  🐱 SWAT CAT"
    Title.TextColor3 = Color3.fromRGB(255, 210, 230)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 18
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = Main

    -- Cat ears
    local function ear(px)
        local e = Instance.new("Frame")
        e.Size = UDim2.new(0, 16, 0, 16)
        e.Position = UDim2.new(0, px, 0, -4)
        e.BackgroundColor3 = Color3.fromRGB(255, 170, 200)
        e.BorderSizePixel = 0
        e.Rotation = 45
        e.Parent = Main
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 4)
        c.Parent = e
    end
    ear(20); ear(190)

    --------------------------------------------------------
    -- CLOSE / MINIMIZE
    --------------------------------------------------------
    local MinBtn = Instance.new("TextButton")
    MinBtn.Size = UDim2.new(0, 28, 0, 28)
    MinBtn.Position = UDim2.new(1, -64, 0, 8)
    MinBtn.BackgroundColor3 = Color3.fromRGB(60, 62, 74)
    MinBtn.Text = "–"
    MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.TextSize = 18
    MinBtn.AutoButtonColor = true
    MinBtn.Parent = Main
    local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 8); mc.Parent = MinBtn

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 28, 0, 28)
    CloseBtn.Position = UDim2.new(1, -32, 0, 8)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 70, 80)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 14
    CloseBtn.Parent = Main
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 8); cc.Parent = CloseBtn

    --------------------------------------------------------
    -- SCROLL (features)
    --------------------------------------------------------
    local List = Instance.new("ScrollingFrame")
    List.Size = UDim2.new(1, -16, 1, -60)
    List.Position = UDim2.new(0, 8, 0, 52)
    List.BackgroundTransparency = 1
    List.BorderSizePixel = 0
    List.ScrollBarThickness = 4
    List.ScrollBarImageColor3 = Color3.fromRGB(255, 170, 200)
    List.CanvasSize = UDim2.new(0, 0, 0, 0)
    List.AutomaticCanvasSize = Enum.AutomaticSize.Y
    List.Parent = Main

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 8)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = List

    --------------------------------------------------------
    -- BUTTON BUILDER
    --------------------------------------------------------
    local function addButton(text, order, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -8, 0, 40)
        btn.BackgroundColor3 = Color3.fromRGB(42, 44, 54)
        btn.Text = "  " .. text .. "  [OFF]"
        btn.TextColor3 = Color3.fromRGB(220, 220, 230)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 14
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.LayoutOrder = order
        btn.AutoButtonColor = true
        btn.Parent = List
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn

        local on = false
        btn.MouseButton1Click:Connect(function()
            on = not on
            btn.Text = "  " .. text .. (on and "  [ON]" or "  [OFF]")
            btn.BackgroundColor3 = on and Color3.fromRGB(255, 140, 180) or Color3.fromRGB(42, 44, 54)
            btn.TextColor3 = on and Color3.fromRGB(20, 20, 25) or Color3.fromRGB(220, 220, 230)
            if callback then callback(on) end
        end)
        return btn
    end

    --------------------------------------------------------
    -- FEATURE BUTTONS
    --------------------------------------------------------
    addButton("Aim Assist (NPC)", 1, function(on) State.AimAssist = on end)
    addButton("Aimlock (NPC)", 2, function(on) State.Aimlock = on end)
    addButton("ESP (Dev)", 3, function(on) State.ESP = on end)
    addButton("Skeleton View", 4, function(on) State.Skeleton = on end)
    addButton("Aim Distance", 5, function(on) State.AimDistance = on end)
    addButton("Outfit Changer", 6, function(on) State.OutfitChanger = on end)

    --------------------------------------------------------
    -- OUTFIT PANEL (simple)
    --------------------------------------------------------
    local OutfitFrame = Instance.new("Frame")
    OutfitFrame.Size = UDim2.new(1, -16, 0, 90)
    OutfitFrame.BackgroundColor3 = Color3.fromRGB(36, 38, 48)
    OutfitFrame.BorderSizePixel = 0
    OutfitFrame.LayoutOrder = 7
    OutfitFrame.Parent = List
    local oc = Instance.new("UICorner"); oc.CornerRadius = UDim.new(0, 10); oc.Parent = OutfitFrame

    local outfitLabel = Instance.new("TextLabel")
    outfitLabel.Size = UDim2.new(1, -16, 0, 24)
    outfitLabel.Position = UDim2.new(0, 8, 0, 6)
    outfitLabel.BackgroundTransparency = 1
    outfitLabel.Text = "OUTFIT"
    outfitLabel.TextColor3 = Color3.fromRGB(255, 180, 210)
    outfitLabel.Font = Enum.Font.GothamBold
    outfitLabel.TextSize = 13
    outfitLabel.TextXAlignment = Enum.TextXAlignment.Left
    outfitLabel.Parent = OutfitFrame

    local outfits = {
        { name = "SWAT", color = Color3.fromRGB(30, 30, 35) },
        { name = "Tactical", color = Color3.fromRGB(60, 80, 60) },
        { name = "Black Ops", color = Color3.fromRGB(15, 15, 20) },
        { name = "Ranger", color = Color3.fromRGB(90, 70, 50) },
    }

    local function applyOutfit(color)
        local char = LocalPlayer.Character
        if not char then return end
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("Shirt") or obj:IsA("Pants") then
                obj:Destroy()
            elseif obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
                obj.Color = color
            end
        end
    end

    for i, o in ipairs(outfits) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.5, -12, 0, 26)
        b.Position = UDim2.new((i - 1) % 2 * 0.5, 8, 0, 32 + math.floor((i - 1) / 2) * 30)
        b.BackgroundColor3 = o.color
        b.Text = o.name
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.Gotham
        b.TextSize = 12
        b.Parent = OutfitFrame
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = b
        b.MouseButton1Click:Connect(function()
            if State.OutfitChanger then applyOutfit(o.color) end
        end)
    end

    --------------------------------------------------------
    -- DRAG BEHAVIOR (works on mobile)
    --------------------------------------------------------
    local dragging, dragStart, startPos
    Main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    --------------------------------------------------------
    -- MINIMIZE / CLOSE
    --------------------------------------------------------
    local minimized = false
    MinBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        List.Visible = not minimized
        Main.Size = minimized and UDim2.new(0, 260, 0, 50) or UDim2.new(0, 260, 0, 420)
        MinBtn.Text = minimized and "+" or "–"
    end)
    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    return ScreenGui
end

local Gui = createCatMenu()

------------------------------------------------------------
-- AIM ASSIST / AIMLOCK
------------------------------------------------------------
local function getClosestNPC(range)
    local best, bestDist = nil, math.huge
    local camPos = Camera.CFrame.Position
    for _, npc in ipairs(getNPCs()) do
        local dist = (npc.root.Position - camPos).Magnitude
        if dist <= range and dist < bestDist then
            bestDist = dist
            best = npc
        end
    end
    return best
end

RunService.RenderStepped:Connect(function(dt)
    if State.Aimlock then
        local target = getClosestNPC(State.AimlockRange)
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.root.Position)
        end
    elseif State.AimAssist then
        local target = getClosestNPC(State.AimAssistRange)
        if target then
            local current = Camera.CFrame.LookVector
            local dir = (target.root.Position - Camera.CFrame.Position).Unit
            local lerp = current:Lerp(dir, math.clamp(dt * 8, 0, 1))
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + lerp)
        end
    end
end)

------------------------------------------------------------
-- ESP + DISTANCE + SKELETON (BillboardGui)
------------------------------------------------------------
local function makeBillboard(npc)
    local bb = Instance.new("BillboardGui")
    bb.Name = "SwatFX"
    bb.Size = UDim2.new(0, 60, 0, 30)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = npc.root
    bb.Parent = npc.root

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.TextColor3 = State.ESPColor
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.Text = ""
    l.Parent = bb
    return bb, l
end

local function removeBillboards()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == "SwatFX" and obj:IsA("BillboardGui") then
            obj:Destroy()
        end
    end
end

local function drawSkeleton(npc, color)
    local parts = {}
    for _, p in ipairs(npc.model:GetChildren()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
            table.insert(parts, p)
        end
    end
    for i = 1, #parts - 1 do
        local a, b = parts[i], parts[i + 1]
        local dist = (a.Position - b.Position).Magnitude
        local mid = (a.Position + b.Position) / 2
        local line = Instance.new("Part")
        line.Name = "SwatSkelLine"
        line.Anchored = true
        line.CanCollide = false
        line.Material = Enum.Material.Neon
        line.Color = color
        line.Size = Vector3.new(0.08, 0.08, dist)
        line.CFrame = CFrame.new(mid, b.Position)
        line.Parent = Workspace
        task.delay(0.05, function() if line then line:Destroy() end end)
    end
end

RunService.Heartbeat:Connect(function()
    if not (State.ESP or State.Skeleton or State.AimDistance) then return end
    local camPos = Camera.CFrame.Position
    for _, npc in ipairs(getNPCs()) do
        if not npc.root:FindFirstChild("SwatFX") then
            makeBillboard(npc)
        end
        local fx = npc.root:FindFirstChild("SwatFX")
        if fx then
            local label = fx:FindFirstChildOfClass("TextLabel")
            if label then
                local dist = (npc.root.Position - camPos).Magnitude
                local text = ""
                if State.ESP then text = text .. "NPC" end
                if State.AimDistance then
                    text = (text ~= "" and text .. " | " or "") .. string.format("%d m", dist)
                end
                label.Text = text
            end
        end
        if State.Skeleton then
            drawSkeleton(npc, State.ESPColor)
        end
    end
end)

-- Clear ESP once all toggles off
local sweepConn = RunService.Heartbeat:Connect(function()
    if not (State.ESP or State.AimDistance) then
        removeBillboards()
    end
end)
