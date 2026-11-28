
--==================================================
--       INTERNET COMPANY TOOLS
--       Roblox Studio LocalScript
--       StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local AIM_ENABLED = false
local MENU_OPEN = true
local SKELETON_ESP = false
local SMOOTHNESS = 50

--==================================================
-- GUI SETUP
--==================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InternetCompanyTools"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(450, 400)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(200, 0, 0)
MainStroke.Thickness = 2
MainStroke.Parent = Main

--==================================================
-- TITLE
--==================================================

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 60)
Title.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
Title.Text = "INTERNET COMPANY TOOLS"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 21
Title.Parent = Main

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = Title

--==================================================
-- SOFTAIM TOGGLE
--==================================================

local AimButton = Instance.new("TextButton")
AimButton.Size = UDim2.fromOffset(380, 45)
AimButton.Position = UDim2.fromOffset(35, 80)
AimButton.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
AimButton.Text = "SOFTAIM: OFF"
AimButton.TextColor3 = Color3.new(1, 1, 1)
AimButton.Font = Enum.Font.GothamBold
AimButton.TextSize = 17
AimButton.Parent = Main

local AimCorner = Instance.new("UICorner")
AimCorner.CornerRadius = UDim.new(0, 8)
AimCorner.Parent = AimButton

AimButton.MouseButton1Click:Connect(function()
    AIM_ENABLED = not AIM_ENABLED

    AimButton.Text = AIM_ENABLED and "SOFTAIM: ON" or "SOFTAIM: OFF"
    AimButton.BackgroundColor3 = AIM_ENABLED
        and Color3.fromRGB(230, 0, 0)
        or Color3.fromRGB(180, 0, 0)
end)

--==================================================
-- SMOOTHNESS LABEL
--==================================================

local SmoothLabel = Instance.new("TextLabel")
SmoothLabel.Size = UDim2.new(1, -40, 0, 30)
SmoothLabel.Position = UDim2.fromOffset(35, 140)
SmoothLabel.BackgroundTransparency = 1
SmoothLabel.Text = "Smoothness: 50%"
SmoothLabel.TextColor3 = Color3.new(1, 1, 1)
SmoothLabel.Font = Enum.Font.GothamBold
SmoothLabel.TextSize = 16
SmoothLabel.TextXAlignment = Enum.TextXAlignment.Left
SmoothLabel.Parent = Main

--==================================================
-- SMOOTHNESS SLIDER
--==================================================

local SliderBack = Instance.new("Frame")
SliderBack.Size = UDim2.fromOffset(380, 10)
SliderBack.Position = UDim2.fromOffset(35, 180)
SliderBack.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
SliderBack.BorderSizePixel = 0
SliderBack.Parent = Main

local SliderFill = Instance.new("Frame")
SliderFill.Size = UDim2.new(0.5, 0, 1, 0)
SliderFill.BackgroundColor3 = Color3.fromRGB(220, 0, 0)
SliderFill.BorderSizePixel = 0
SliderFill.Parent = SliderBack

local SliderButton = Instance.new("TextButton")
SliderButton.Size = UDim2.fromOffset(22, 22)
SliderButton.AnchorPoint = Vector2.new(0.5, 0.5)
SliderButton.Position = UDim2.new(0.5, 0, 0.5, 0)
SliderButton.BackgroundColor3 = Color3.new(1, 1, 1)
SliderButton.Text = ""
SliderButton.Parent = SliderBack

local SliderCorner = Instance.new("UICorner")
SliderCorner.CornerRadius = UDim.new(1, 0)
SliderCorner.Parent = SliderButton

local dragging = false

local function updateSlider(input)
    local position = math.clamp(
        (input.Position.X - SliderBack.AbsolutePosition.X)
        / SliderBack.AbsoluteSize.X,
        0,
        1
    )

    SMOOTHNESS = math.clamp(math.floor(position * 99 + 1), 1, 100)

    SmoothLabel.Text = "Smoothness: " .. SMOOTHNESS .. "%"
    SliderFill.Size = UDim2.new(position, 0, 1, 0)
    SliderButton.Position = UDim2.new(position, 0, 0.5, 0)
end

SliderButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        updateSlider(input)
    end
end)

SliderBack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        updateSlider(input)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        updateSlider(input)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

--==================================================
-- PLAYER VISUALIZER TOGGLE
--==================================================

local SkeletonButton = Instance.new("TextButton")
SkeletonButton.Size = UDim2.fromOffset(380, 45)
SkeletonButton.Position = UDim2.fromOffset(35, 225)
SkeletonButton.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
SkeletonButton.Text = "PLAYER HIGHLIGHT: OFF"
SkeletonButton.TextColor3 = Color3.new(1, 1, 1)
SkeletonButton.Font = Enum.Font.GothamBold
SkeletonButton.TextSize = 17
SkeletonButton.Parent = Main

local SkeletonCorner = Instance.new("UICorner")
SkeletonCorner.CornerRadius = UDim.new(0, 8)
SkeletonCorner.Parent = SkeletonButton

--==================================================
-- RED PLAYER HIGHLIGHTS
--==================================================

local highlights = {}

local function removeHighlight(player)
    if highlights[player] then
        highlights[player]:Destroy()
        highlights[player] = nil
    end
end

local function addHighlight(player)
    if player == LocalPlayer then
        return
    end

    local character = player.Character
    if not character then
        return
    end

    removeHighlight(player)

    local highlight = Instance.new("Highlight")
    highlight.Name = "ICT_RedPlayerHighlight"
    highlight.Adornee = character
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 80, 80)
    highlight.FillTransparency = 0.8
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character

    highlights[player] = highlight
end

local function refreshHighlights()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if SKELETON_ESP then
                addHighlight(player)
            else
                removeHighlight(player)
            end
        end
    end
end

SkeletonButton.MouseButton1Click:Connect(function()
    SKELETON_ESP = not SKELETON_ESP

    SkeletonButton.Text = SKELETON_ESP
        and "PLAYER HIGHLIGHT: ON"
        or "PLAYER HIGHLIGHT: OFF"

    SkeletonButton.BackgroundColor3 = SKELETON_ESP
        and Color3.fromRGB(230, 0, 0)
        or Color3.fromRGB(180, 0, 0)

    refreshHighlights()
end)

--==================================================
-- PLAYER JOIN / LEAVE / RESPAWN
--==================================================

local function setupPlayer(player)
    if player == LocalPlayer then
        return
    end

    player.CharacterAdded:Connect(function()
        task.wait(0.5)

        if SKELETON_ESP then
            addHighlight(player)
        end
    end)

    player.CharacterRemoving:Connect(function()
        removeHighlight(player)
    end)

    if SKELETON_ESP then
        addHighlight(player)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(function(player)
    removeHighlight(player)
end)

--==================================================
-- MENU OPEN / CLOSE WITH PERIOD
--==================================================

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end

    if input.KeyCode == Enum.KeyCode.Period then
        MENU_OPEN = not MENU_OPEN
        Main.Visible = MENU_OPEN
    end
end)

print("INTERNET COMPANY TOOLS loaded successfully")
