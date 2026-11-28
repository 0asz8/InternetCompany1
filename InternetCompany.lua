
-- Smooth Aim Assist
-- Roblox Studio - Private Testing

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- SETTINGS
local AIM_ENABLED = true
local AIM_KEY = Enum.UserInputType.MouseButton2
local AIM_PART = "Head"
local FOV = 150
local SMOOTHNESS = 0.16
local TEAM_CHECK = true

local aiming = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AimAssistGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(220, 100)
frame.Position = UDim2.new(0, 20, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "SMOOTH AIM ASSIST"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0.9, 0, 0, 35)
toggle.Position = UDim2.new(0.05, 0, 0, 40)
toggle.Text = "AIM: ON"
toggle.Parent = frame

toggle.MouseButton1Click:Connect(function()
    AIM_ENABLED = not AIM_ENABLED
    toggle.Text = AIM_ENABLED and "AIM: ON" or "AIM: OFF"
end)

-- FOV CIRCLE
local circle = Instance.new("Frame")
circle.Size = UDim2.fromOffset(FOV * 2, FOV * 2)
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.Position = UDim2.fromScale(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = circle

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 255, 150)
stroke.Thickness = 2
stroke.Parent = circle

-- TARGET SEARCH
local function getClosestTarget()
    local closest = nil
    local shortestDistance = FOV

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local character = target.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local part = character and character:FindFirstChild(AIM_PART)

            if humanoid and humanoid.Health > 0 and part then
                if not TEAM_CHECK or target.Team ~= player.Team then
                    local screenPos, visible =
                        camera:WorldToViewportPoint(part.Position)

                    if visible then
                        local center = camera.ViewportSize / 2
                        local distance =
                            (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude

                        if distance < shortestDistance then
                            closest = part
                            shortestDistance = distance
                        end
                    end
                end
            end
        end
    end

    return closest
end

-- RIGHT CLICK
UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.UserInputType == AIM_KEY then
        aiming = true
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == AIM_KEY then
        aiming = false
    end
end)

-- SMOOTH AIM
RunService.RenderStepped:Connect(function()
    circle.Visible = AIM_ENABLED

    if AIM_ENABLED and aiming then
        local target = getClosestTarget()

        if target then
            local goal = CFrame.lookAt(
                camera.CFrame.Position,
                target.Position
            )

            camera.CFrame = camera.CFrame:Lerp(
                goal,
                SMOOTHNESS
            )
        end
    end
end)
