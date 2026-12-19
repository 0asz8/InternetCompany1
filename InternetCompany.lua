-- Script (LocalScript)
-- Put it in: StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- RemoteEvents
local remoteFolder = ReplicatedStorage:FindFirstChild("RagdollBeastAdmin") or Instance.new("Folder")
remoteFolder.Name = "RagdollBeastAdmin"
remoteFolder.Parent = ReplicatedStorage

local ReachEvent = remoteFolder:FindFirstChild("Reach") or Instance.new("RemoteEvent")
ReachEvent.Name = "Reach"
ReachEvent.Parent = remoteFolder

local GodModeEvent = remoteFolder:FindFirstChild("GodMode") or Instance.new("RemoteEvent")
GodModeEvent.Name = "GodMode"
GodModeEvent.Parent = remoteFolder

local HitboxEvent = remoteFolder:FindFirstChild("Hitbox") or Instance.new("RemoteEvent")
HitboxEvent.Name = "Hitbox"
HitboxEvent.Parent = remoteFolder

local SpeedBoostEvent = remoteFolder:FindFirstChild("SpeedBoost") or Instance.new("RemoteEvent")
SpeedBoostEvent.Name = "SpeedBoost"
SpeedBoostEvent.Parent = remoteFolder

-- Settings
local settings = {
    AimAssist = false,
    Highlights = false,
    Reach = 10,
    GodMode = false,
    Hitbox = 1,
    SpeedBoost = 1
}

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdminConsole"
screenGui.ResetOnSpawn = false
screenGui.Parent = localPlayer:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 200, 0, 200)
panel.Position = UDim2.new(0, 10, 0, 10)
panel.BackgroundColor3 = Color3.fromRGB(30,30,30)
panel.BackgroundTransparency = 0.5
panel.Parent = screenGui

local function createButton(name, y, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Position = UDim2.new(0, 5, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(70,70,70)
    btn.Text = name
    btn.Parent = panel
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local aimBtn = createButton("Aim Assist: OFF", 5, function()
    settings.AimAssist = not settings.AimAssist
    aimBtn.Text = "Aim Assist: "..(settings.AimAssist and "ON" or "OFF")
end)

local highlightBtn = createButton("Highlights: OFF", 45, function()
    settings.Highlights = not settings.Highlights
    highlightBtn.Text = "Highlights: "..(settings.Highlights and "ON" or "OFF")
end)

local reachSlider = Instance.new("TextBox")
reachSlider.Size = UDim2.new(1, -10, 0, 30)
reachSlider.Position = UDim2.new(0, 5, 0, 85)
reachSlider.BackgroundColor3 = Color3.fromRGB(70,70,70)
reachSlider.Text = tostring(settings.Reach)
reachSlider.Parent = panel
reachSlider.FocusLost:Connect(function(enterPressed)
    local val = tonumber(reachSlider.Text)
    if val and val > 0 then
        settings.Reach = val
        ReachEvent:FireServer(val)
    else
        reachSlider.Text = tostring(settings.Reach)
    end
end)

local godBtn = createButton("God Mode: OFF", 125, function()
    settings.GodMode = not settings.GodMode
    godBtn.Text = "God Mode: "..(settings.GodMode and "ON" or "OFF")
    GodModeEvent:FireServer(settings.GodMode)
end)

local hitboxSlider = Instance.new("TextBox")
hitboxSlider.Size = UDim2.new(1, -10, 0, 30)
hitboxSlider.Position = UDim2.new(0, 5, 0, 165)
hitboxSlider.BackgroundColor3 = Color3.fromRGB(70,70,70)
hitboxSlider.Text = tostring(settings.Hitbox)
hitboxSlider.Parent = panel
hitboxSlider.FocusLost:Connect(function(enterPressed)
    local val = tonumber(hitboxSlider.Text)
    if val and val > 0 then
        settings.Hitbox = val
        HitboxEvent:FireServer(val)
    else
        hitboxSlider.Text = tostring(settings.Hitbox)
    end
end)

local speedSlider = Instance.new("TextBox")
speedSlider.Size = UDim2.new(1, -10, 0, 30)
speedSlider.Position = UDim2.new(0, 5, 0, 205)
speedSlider.BackgroundColor3 = Color3.fromRGB(70,70,70)
speedSlider.Text = tostring(settings.SpeedBoost)
speedSlider.Parent = panel
speedSlider.FocusLost:Connect(function(enterPressed)
    local val = tonumber(speedSlider.Text)
    if val and val > 0 then
        settings.SpeedBoost = val
        SpeedBoostEvent:FireServer(val)
    else
        speedSlider.Text = tostring(settings.SpeedBoost)
    end
end)

-- Aim Assist
local function getNearestTarget()
    local nearest = nil
    local nearestDist = math.huge
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local head = player.Character:FindFirstChild("Head")
            if head then
                local dist = (head.Position - localPlayer.Character.HumanoidRootPart.Position).Magnitude
                if dist < nearestDist then
                    local ray = Ray.new(localPlayer.Character.HumanoidRootPart.Position, (head.Position - localPlayer.Character.HumanoidRootPart.Position).Unit * dist)
                    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {localPlayer.Character})
                    if hit and hit:IsDescendantOf(player.Character) then
                        nearest = head
                        nearestDist = dist
                    end
                end
            end
        end
    end
    return nearest
end

RunService.RenderStepped:Connect(function(dt)
    if settings.AimAssist then
        local target = getNearestTarget()
        if target then
            local currentCFrame = camera.CFrame
            local desiredCFrame = CFrame.lookAt(camera.CFrame.Position, target.Position)
            camera.CFrame = currentCFrame:Lerp(desiredCFrame, 0.1)
        end
    end
end)

-- Highlights
local highlightFolder = Instance.new("Folder")
highlightFolder.Name = "Highlights"
highlightFolder.Parent = workspace

local function createHighlight(part)
    local hl = Instance.new("Highlight")
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = part
    hl.Parent = highlightFolder
    return hl
end

local function createBillboardGui(part, name, health)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.new(0, 100, 0, 50)
    gui.StudsOffset = Vector3.new(0, 2, 0)
    gui.AlwaysOnTop = true
    gui.Parent = part

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1,0,1,0)
    frame.BackgroundTransparency = 1
    frame.Parent = gui

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1,0,1,0)
    txt.BackgroundTransparency = 1
    txt.Text = name .. "\nHP: "..tostring(health)
    txt.TextColor3 = Color3.new(1,1,1)
    txt.TextStrokeTransparency = 0
    txt.Parent = frame
    return gui
end

local function updateHighlight(part, name, health)
    local gui = part:FindFirstChildWhichIsA("BillboardGui")
    if gui then
        local txt = gui:FindFirstChildWhichIsA("TextLabel")
        if txt then
            txt.Text = name .. "\nHP: "..tostring(health)
        end
    end
end

local function removeHighlight(part)
    local hl = part:FindFirstChildWhichIsA("Highlight")
    if hl then hl:Destroy() end
    local gui = part:FindFirstChildWhichIsA("BillboardGui")
    if gui then gui:Destroy() end
end

local function onCharacterAdded(character)
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.HealthChanged:Connect(function()
        if settings.Highlights then
            local head = character:FindFirstChild("Head")
            if head then
                updateHighlight(head, character.Parent.Name, humanoid.Health)
            end
        end
    end)
    humanoid.Died:Connect(function()
        if settings.Highlights then
            local head = character:FindFirstChild("Head")
            if head then
                removeHighlight(head)
            end
        end
    end)
    if settings.Highlights then
        local head = character:FindFirstChild("Head")
        if head then
            createHighlight(head)
            createBillboardGui(head, character.Parent.Name, humanoid.Health)
        end
    end
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(onCharacterAdded)
end)

for _, plr in pairs(Players:GetPlayers()) do
    if plr.Character then
        onCharacterAdded(plr.Character)
    end
    plr.CharacterAdded:Connect(onCharacterAdded)
end

-- Keybinds
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Q then
        settings.AimAssist = not settings.AimAssist
        aimBtn.Text = "Aim Assist: "..(settings.AimAssist and "ON" or "OFF")
    elseif input.KeyCode == Enum.KeyCode.E then
        settings.Highlights = not settings.Highlights
        highlightBtn.Text = "Highlights: "..(settings.Highlights and "ON" or "OFF")
        if settings.Highlights then
            for _, plr in pairs(Players:GetPlayers()) do
                if plr.Character then
                    local head = plr.Character:FindFirstChild("Head")
                    if head then
                        createHighlight(head)
                        createBillboardGui(head, plr.Name, plr.Character:FindFirstChild("Humanoid").Health)
                    end
                end
            end
        else
            for _, hl in pairs(highlightFolder:GetChildren()) do
                hl:Destroy()
            end
        end
    end
end)

-- Remote handling for server adjustments (reach, godmode, hitbox, speed)
ReachEvent.OnClientEvent:Connect(function(val)
    settings.Reach = val
    reachSlider.Text = tostring(val)
end)

GodModeEvent.OnClientEvent:Connect(function(val)
    settings.GodMode = val
    godBtn.Text = "God Mode: "..(val and "ON" or "OFF")
end)

HitboxEvent.OnClientEvent:Connect(function(val)
    settings.Hitbox = val
    hitboxSlider.Text = tostring(val)
end)

SpeedBoostEvent.OnClientEvent:Connect(function(val)
    settings.SpeedBoost = val
    speedSlider.Text = tostring(val)
end)
