
-- INTERNETCOMPANY SOFTAIM
-- Private Roblox Studio testing

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- SETTINGS
local AIM_ENABLED = true
local FOV = 150
local SMOOTHNESS = 0.16
local TEAM_CHECK = true

local aiming = false
local hue = 0

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "InternetCompany"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- MAIN PANEL
local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 125)
frame.Position = UDim2.fromOffset(20, 100)
frame.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
frame.BorderSizePixel = 0
frame.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = frame

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "INTERNETCOMPANY"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = frame

-- SOFTAIM BUTTON
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0.9, 0, 0, 45)
toggle.Position = UDim2.new(0.05, 0, 0, 55)
toggle.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
toggle.Text = "SOFTAIM: ON"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.TextSize = 19
toggle.Font = Enum.Font.GothamBold
toggle.Parent = frame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = toggle

local border = Instance.new("UIStroke")
border.Thickness = 2
border.Parent = toggle

toggle.MouseButton1Click:Connect(function()
    AIM_ENABLED = not AIM_ENABLED

    toggle.Text = AIM_ENABLED
        and "SOFTAIM: ON"
        or "SOFTAIM: OFF"
end)

-- FOV CIRCLE
local circle = Instance.new("Frame")
circle.Name = "FOVCircle"
circle.Size = UDim2.fromOffset(FOV * 2, FOV * 2)
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.Parent = gui

local circleCorner = Instance.new("UICorner")
circleCorner.CornerRadius = UDim.new(1, 0)
circleCorner.Parent = circle

local circleStroke = Instance.new("UIStroke")
circleStroke.Color = Color3.fromRGB(0, 255, 100)
circleStroke.Thickness = 2
circleStroke.Parent = circle

-- CURSOR POSITION
local function getCursorPosition()
    return UIS:GetMouseLocation() - GuiService:GetGuiInset()
end

-- CLOSEST HEAD TO CURSOR
local function getClosestTarget()
    local closest = nil
    local shortestDistance = FOV
    local cursor = getCursorPosition()

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local character = target.Character
            local humanoid = character and
                character:FindFirstChildOfClass("Humanoid")
            local head = character and
                character:FindFirstChild("Head")

            if humanoid and humanoid.Health > 0 and head then
                if not TEAM_CHECK or target.Team ~= player.Team then

                    local screenPos, visible =
                        camera:WorldToViewportPoint(head.Position)

                    if visible then
                        local distance = (
                            Vector2.new(screenPos.X, screenPos.Y) - cursor
                        ).Magnitude

                        if distance < shortestDistance then
                            shortestDistance = distance
                            closest = head
                        end
                    end
                end
            end
        end
    end

    return closest
end

-- RIGHT CLICK ACTIVATION
UIS.InputBegan:Connect(function(input, processed)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
    end
end)

-- MAIN LOOP
RunService.RenderStepped:Connect(function(dt)

    -- RAINBOW ANIMATION
    hue = (hue + dt * 0.5) % 1
    local rainbow = Color3.fromHSV(hue, 1, 1)

    toggle.TextColor3 = rainbow
    border.Color = rainbow

    -- CURSOR FOV
    local cursor = getCursorPosition()

    circle.Position = UDim2.fromOffset(
        cursor.X,
        cursor.Y
    )

    circle.Visible = AIM_ENABLED

    -- SMOOTH HEAD AIM
    if AIM_ENABLED and aiming then
        local target = getClosestTarget()

        if target and target.Parent then
            local goal = CFrame.lookAt(
                camera.CFrame.Position,
                target.Position
            )

            local alpha = 1 - math.exp(
                -SMOOTHNESS * 60 * dt
            )

            camera.CFrame = camera.CFrame:Lerp(
                goal,
                alpha
            )
        end
    end
end)
