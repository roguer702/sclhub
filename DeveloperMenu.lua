-- Earth Developer Menu | StarterPlayer > StarterPlayerScripts
-- Admin UI. Automation actions are sent to the server; they require game-specific adapters.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local COLORS = {
    bg = Color3.fromRGB(15, 18, 26), panel = Color3.fromRGB(23, 28, 39), card = Color3.fromRGB(31, 38, 52),
    stroke = Color3.fromRGB(54, 66, 87), text = Color3.fromRGB(237, 242, 250), muted = Color3.fromRGB(145, 157, 178),
    accent = Color3.fromRGB(85, 156, 255), green = Color3.fromRGB(64, 205, 139), red = Color3.fromRGB(235, 93, 103)
}

local gui = Instance.new("ScreenGui")
gui.Name = "EarthDeveloperMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent, radius)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius or 9); c.Parent = parent
end
local function stroke(parent, color)
    local s = Instance.new("UIStroke"); s.Color = color or COLORS.stroke; s.Thickness = 1; s.Transparency = 0.15; s.Parent = parent
end
local function label(parent, text, size, color, font)
    local l = Instance.new("TextLabel"); l.BackgroundTransparency = 1; l.Text = text; l.TextSize = size or 14
    l.TextColor3 = color or COLORS.text; l.Font = font or Enum.Font.Gotham; l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent; return l
end
local function button(parent, text, size)
    local b = Instance.new("TextButton"); b.AutoButtonColor = true; b.Text = text; b.TextSize = 13
    b.Font = Enum.Font.GothamMedium; b.TextColor3 = COLORS.text; b.BackgroundColor3 = COLORS.card
    b.Size = size or UDim2.fromOffset(100, 32); b.Parent = parent; corner(b, 7); stroke(b); return b
end

local main = Instance.new("Frame"); main.Name = "Main"; main.Size = UDim2.fromOffset(690, 475)
main.Position = UDim2.new(0.5, -345, 0.5, -237); main.BackgroundColor3 = COLORS.bg; main.Parent = gui
corner(main, 13); stroke(main, Color3.fromRGB(75, 94, 124))

local top = Instance.new("Frame"); top.Size = UDim2.new(1, 0, 0, 58); top.BackgroundColor3 = COLORS.panel; top.Parent = main; corner(top, 13)
local title = label(top, "EARTH  /  DEVELOPER", 17, COLORS.text, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(20, 10); title.Size = UDim2.new(1, -120, 0, 22)
local subtitle = label(top, "ADMIN CONTROL CENTER  •  PRIVATE SESSION", 10, COLORS.muted, Enum.Font.GothamMedium)
subtitle.Position = UDim2.fromOffset(21, 33); subtitle.Size = UDim2.new(1, -120, 0, 14)
local close = button(top, "×", UDim2.fromOffset(34, 32)); close.Position = UDim2.new(1, -47, 0, 13); close.TextSize = 20
close.MouseButton1Click:Connect(function() main.Visible = false end)

local sidebar = Instance.new("Frame"); sidebar.Position = UDim2.fromOffset(12, 70); sidebar.Size = UDim2.fromOffset(150, 393)
sidebar.BackgroundColor3 = COLORS.panel; sidebar.Parent = main; corner(sidebar, 10)
local content = Instance.new("ScrollingFrame"); content.Position = UDim2.fromOffset(174, 70); content.Size = UDim2.new(1, -186, 1, -82)
content.BackgroundColor3 = COLORS.panel; content.BorderSizePixel = 0; content.ScrollBarThickness = 4; content.CanvasSize = UDim2.new(); content.Parent = main; corner(content, 10)
local contentPad = Instance.new("UIPadding"); contentPad.PaddingTop = UDim.new(0, 12); contentPad.PaddingBottom = UDim.new(0, 12); contentPad.PaddingLeft = UDim.new(0, 12); contentPad.PaddingRight = UDim.new(0, 12); contentPad.Parent = content
local contentLayout = Instance.new("UIListLayout"); contentLayout.Padding = UDim.new(0, 8); contentLayout.SortOrder = Enum.SortOrder.LayoutOrder; contentLayout.Parent = content
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() content.CanvasSize = UDim2.fromOffset(0, contentLayout.AbsoluteContentSize.Y + 24) end)

local status = label(main, "●  READY  |  F6: Toggle menu", 10, COLORS.green, Enum.Font.GothamMedium)
status.Position = UDim2.new(0, 18, 1, -17); status.Size = UDim2.fromOffset(350, 12)
local function setStatus(text, ok)
    status.Text = (ok == false and "●  " or "●  ") .. text
    status.TextColor3 = ok == false and COLORS.red or COLORS.green
end

local activeTab = "Automation"
local tabs = {"Automation", "Resources", "Equipment", "Movement", "Combat"}
local renderTab
for i, tabName in ipairs(tabs) do
    local b = button(sidebar, tabName, UDim2.new(1, -16, 0, 38)); b.Position = UDim2.fromOffset(8, 12 + (i-1)*46)
    b.MouseButton1Click:Connect(function() activeTab = tabName; renderTab() end)
end

local toggles = {}
local function makeSection(text)
    local h = label(content, string.upper(text), 11, COLORS.accent, Enum.Font.GothamBold); h.Size = UDim2.new(1, -4, 0, 20)
end
local function makeToggle(name, description, action)
    local card = Instance.new("Frame"); card.Size = UDim2.new(1, -4, 0, 57); card.BackgroundColor3 = COLORS.card; card.Parent = content; corner(card, 8)
    local nameLabel = label(card, name, 13, COLORS.text, Enum.Font.GothamSemibold); nameLabel.Position = UDim2.fromOffset(11, 8); nameLabel.Size = UDim2.new(1, -100, 0, 18)
    local desc = label(card, description or "", 10, COLORS.muted); desc.Position = UDim2.fromOffset(11, 29); desc.Size = UDim2.new(1, -100, 0, 16)
    local on = false; local b = button(card, "OFF", UDim2.fromOffset(62, 28)); b.Position = UDim2.new(1, -73, 0.5, -14)
    local function update(v)
        on = v; b.Text = on and "ON" or "OFF"; b.BackgroundColor3 = on and Color3.fromRGB(27, 93, 72) or COLORS.panel
        b.TextColor3 = on and COLORS.green or COLORS.muted
        action(on)
    end
    b.MouseButton1Click:Connect(function() update(not on) end)
    toggles[name] = {set = update, get = function() return on end}
end
local function makeAction(name, description, action)
    local card = Instance.new("Frame"); card.Size = UDim2.new(1, -4, 0, 57); card.BackgroundColor3 = COLORS.card; card.Parent = content; corner(card, 8)
    local n = label(card, name, 13, COLORS.text, Enum.Font.GothamSemibold); n.Position = UDim2.fromOffset(11, 8); n.Size = UDim2.new(1, -120, 0, 18)
    local d = label(card, description, 10, COLORS.muted); d.Position = UDim2.fromOffset(11, 29); d.Size = UDim2.new(1, -120, 0, 16)
    local b = button(card, "RUN", UDim2.fromOffset(62, 28)); b.Position = UDim2.new(1, -73, 0.5, -14); b.MouseButton1Click:Connect(action)
end

local selectedEnemy = ""
local function getEnemies()
    local result, seen = {}, {}
    local folder = workspace:FindFirstChild("Npc")
    if folder then
        for _, obj in ipairs(folder:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and not seen[obj.Name] then seen[obj.Name] = true; table.insert(result, obj.Name) end
        end
    end
    table.sort(result); return result
end
local function makeEnemyPicker()
    local card = Instance.new("Frame"); card.Size = UDim2.new(1, -4, 0, 64); card.BackgroundColor3 = COLORS.card; card.Parent = content; corner(card, 8)
    local n = label(card, "TARGET ENEMY", 11, COLORS.muted, Enum.Font.GothamBold); n.Position = UDim2.fromOffset(11, 7); n.Size = UDim2.new(1, -20, 0, 15)
    local b = button(card, "Select enemy  ▾", UDim2.new(1, -22, 0, 29)); b.Position = UDim2.fromOffset(11, 29)
    b.MouseButton1Click:Connect(function()
        local enemies = getEnemies(); if #enemies == 0 then setStatus("No NPC models found under Workspace.Npc", false); return end
        local idx = table.find(enemies, selectedEnemy) or 0; selectedEnemy = enemies[idx % #enemies + 1]; b.Text = selectedEnemy
    end)
end

-- Local movement helpers. Server-side character collision/anti-cheat may override these by design.
local flyEnabled, noclipEnabled, flySpeed = false, false, 55
local flyConnection, noclipConnection
local function setFly(enabled)
    flyEnabled = enabled
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    if not enabled then return end
    flyConnection = RunService.RenderStepped:Connect(function()
        local char = player.Character; local root = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local cam = workspace.CurrentCamera; local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        root.AssemblyLinearVelocity = dir.Magnitude > 0 and dir.Unit * flySpeed or Vector3.zero
        hum:ChangeState(Enum.HumanoidStateType.Physics)
    end)
end
local function setNoclip(enabled)
    noclipEnabled = enabled
    if noclipConnection then noclipConnection:Disconnect(); noclipConnection = nil end
    if enabled then
        noclipConnection = RunService.Stepped:Connect(function()
            local char = player.Character; if not char then return end
            for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
        end)
    else
        local char = player.Character
        if char then for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = true end end end
    end
end

local function askServer(feature, enabled, extra)
    remote:FireServer("SetAutomation", {feature = feature, enabled = enabled, settings = extra or {}})
    setStatus(feature .. (enabled and " enabled request sent" or " disabled request sent"), true)
end

renderTab = function()
    for _, child in ipairs(content:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
    toggles = {}
    if activeTab == "Automation" then
        makeSection("Core automation")
        for _, f in ipairs({"Auto Farm", "Auto Mining", "Auto Loot", "Auto Chest"}) do makeToggle(f, "Server adapter required", function(v) askServer(f, v) end) end
    elseif activeTab == "Resources" then
        makeSection("Processing & upgrades")
        for _, f in ipairs({"Auto Scrap / Cogs", "Auto Upgrade Drill", "Auto Furnace", "Auto Refine Gems", "Auto Sell"}) do makeToggle(f, "Server adapter required", function(v) askServer(f, v) end) end
    elseif activeTab == "Equipment" then
        makeSection("Loadout")
        makeAction("Equip Best Gear", "Prioritize King's Set and Excalibur", function() remote:FireServer("Action", {action = "EquipBestGear", preferredSet = "King's Set", preferredWeapon = "Excalibur"}); setStatus("Equip request sent", true) end)
        makeAction("Equip King's Set", "Request preferred armor set", function() remote:FireServer("Action", {action = "EquipSet", setName = "King's Set"}); setStatus("King's Set request sent", true) end)
        makeAction("Equip Excalibur", "Request preferred weapon", function() remote:FireServer("Action", {action = "EquipItem", itemName = "Excalibur"}); setStatus("Excalibur request sent", true) end)
    elseif activeTab == "Movement" then
        makeSection("Character movement")
        makeToggle("Fly", "WASD + Space / Left Ctrl", setFly)
        makeToggle("No Clip", "Disable character part collisions", setNoclip)
        local card = Instance.new("Frame"); card.Size = UDim2.new(1, -4, 0, 76); card.BackgroundColor3 = COLORS.card; card.Parent = content; corner(card, 8)
        local n = label(card, "WALK SPEED", 12, COLORS.text, Enum.Font.GothamSemibold); n.Position = UDim2.fromOffset(11, 8); n.Size = UDim2.new(1, -20, 0, 18)
        local val = label(card, "16", 11, COLORS.accent, Enum.Font.GothamBold); val.Position = UDim2.new(1, -45, 0, 8); val.Size = UDim2.fromOffset(30, 18)
        local box = Instance.new("TextBox"); box.Text = "16"; box.PlaceholderText = "16"; box.ClearTextOnFocus = false; box.TextSize = 12; box.Font = Enum.Font.Gotham
        box.TextColor3 = COLORS.text; box.BackgroundColor3 = COLORS.panel; box.Size = UDim2.new(1, -22, 0, 30); box.Position = UDim2.fromOffset(11, 36); box.Parent = card; corner(box, 6)
        box.FocusLost:Connect(function() local x = math.clamp(tonumber(box.Text) or 16, 0, 100); box.Text = tostring(x); val.Text = tostring(x); local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed = x end end)
    elseif activeTab == "Combat" then
        makeSection("Target combat")
        makeEnemyPicker()
        makeToggle("Auto Kill Selected Enemy", "Uses selected NPC name from Workspace.Npc", function(v) askServer("Auto Kill Selected Enemy", v, {enemyName = selectedEnemy}) end)
        makeAction("Attack Selected Enemy Once", "Server validates target and damage", function() if selectedEnemy == "" then setStatus("Select an enemy first", false) else remote:FireServer("Action", {action = "AttackEnemy", enemyName = selectedEnemy}); setStatus("Attack request sent", true) end end)
    end
end
renderTab()

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.F6 then main.Visible = not main.Visible end
end)
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if flyEnabled then setFly(true) end
    if noclipEnabled then setNoclip(true) end
end)
remote.OnClientEvent:Connect(function(kind, message)
    if kind == "Status" then setStatus(tostring(message), true) elseif kind == "Error" then setStatus(tostring(message), false) end
end)
