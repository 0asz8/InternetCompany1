
-- INTERNET COMPANY TOOLS - PRIVATE PVP SERVER
-- Players must type !ict on to participate.
-- Type !ict off to leave the test.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = Instance.new("RemoteEvent")
remote.Name = "ICT_PvP"
remote.Parent = ReplicatedStorage

local DAMAGE = 25
local HEADSHOT_DAMAGE = 50
local MAX_DISTANCE = 250
local FIRE_COOLDOWN = 0.18

local lastShot = {}

local function setupPlayer(player)
    player:SetAttribute("ICT_OptIn", false)
    player:SetAttribute("ICT_Kills", 0)
    player:SetAttribute("ICT_Deaths", 0)

    player.Chatted:Connect(function(message)
        message = string.lower(message)

        if message == "!ict on" then
            player:SetAttribute("ICT_OptIn", true)
            print("[ICT] " .. player.Name .. " opted in")
        elseif message == "!ict off" then
            player:SetAttribute("ICT_OptIn", false)
            print("[ICT] " .. player.Name .. " opted out")
        end
    end)
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
    lastShot[player] = nil
end)

remote.OnServerEvent:Connect(function(shooter, action, targetUserId)
    if action ~= "Fire" then return end
    if shooter:GetAttribute("ICT_OptIn") ~= true then return end
    if typeof(targetUserId) ~= "number" then return end

    local now = os.clock()
    if lastShot[shooter] and now - lastShot[shooter] < FIRE_COOLDOWN then
        return
    end
    lastShot[shooter] = now

    local target = Players:GetPlayerByUserId(targetUserId)

    if not target or target == shooter then return end
    if target:GetAttribute("ICT_OptIn") ~= true then return end

    local shooterCharacter = shooter.Character
    local targetCharacter = target.Character

    if not shooterCharacter or not targetCharacter then return end

    local shooterHumanoid = shooterCharacter:FindFirstChildOfClass("Humanoid")
    local targetHumanoid = targetCharacter:FindFirstChildOfClass("Humanoid")

    local shooterHead = shooterCharacter:FindFirstChild("Head")
    local targetHead = targetCharacter:FindFirstChild("Head")

    if not shooterHumanoid or not targetHumanoid then return end
    if not shooterHead or not targetHead then return end
    if shooterHumanoid.Health <= 0 or targetHumanoid.Health <= 0 then return end

    local direction = targetHead.Position - shooterHead.Position
    local distance = direction.Magnitude

    if distance > MAX_DISTANCE or distance <= 0 then return end

    -- Server-side line-of-sight check
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {shooterCharacter}

    local result = workspace:Raycast(
        shooterHead.Position,
        direction,
        params
    )

    if not result or not result.Instance:IsDescendantOf(targetCharacter) then
        return
    end

    -- Headshot if the server ray hits the head
    local damage = result.Instance.Name == "Head"
        and HEADSHOT_DAMAGE
        or DAMAGE

    local willDie = targetHumanoid.Health <= damage

    targetHumanoid:TakeDamage(damage)

    if willDie then
        shooter:SetAttribute(
            "ICT_Kills",
            (shooter:GetAttribute("ICT_Kills") or 0) + 1
        )

        target:SetAttribute(
            "ICT_Deaths",
            (target:GetAttribute("ICT_Deaths") or 0) + 1
        )

        print("[ICT] " .. shooter.Name .. " eliminated " .. target.Name)
    end
end)

-- INTERNET COMPANY TOOLS
-- Private opt-in PvP version
-- Press PERIOD to open/close.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local remote = ReplicatedStorage:WaitForChild("ICT_PvP")

local lockEnabled = false
local autoFire = false
local rageMode = false
local fov = 150
local smoothness = 35
local shotTimer = 0

local RED = Color3.fromRGB(225, 25, 35)
local DARK = Color3.fromRGB(15, 15, 18)
local WHITE = Color3.fromRGB(245, 245, 245)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "InternetCompanyTools"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(370, 400)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.BackgroundColor3 = DARK
menu.BorderSizePixel = 0
menu.Parent = gui

Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 12)

local outline = Instance.new("UIStroke")
outline.Color = RED
outline.Thickness = 2
outline.Parent = menu

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, 0, 0, 55)
header.BackgroundColor3 = Color3.fromRGB(40, 10, 15)
header.Text = "INTERNET COMPANY TOOLS"
header.TextColor3 = RED
header.Font = Enum.Font.GothamBold
header.TextSize = 19
header.Parent = menu

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local function makeButton(text, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -40, 0, 38)
    button.Position = UDim2.fromOffset(20, y)
    button.BackgroundColor3 = Color3.fromRGB(38, 38, 43)
    button.TextColor3 = WHITE
    button.Text = text
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = menu

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    local stroke = Instance.new("UIStroke")
    stroke.Color = RED
    stroke.Parent = button

    return button
end

local lockButton = makeButton("HEAD LOCK: OFF", 70)
local fireButton = makeButton("AUTO FIRE: OFF", 116)
local rageButton = makeButton("RAGE MODE: OFF", 162)

-- Slider helper
local function makeSlider(labelText, y, minValue, maxValue, initial)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -40, 0, 22)
    label.Position = UDim2.fromOffset(20, y)
    label.BackgroundTransparency = 1
    label.TextColor3 = WHITE
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = menu

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -40, 0, 12)
    bar.Position = UDim2.fromOffset(20, y + 26)
    bar.BackgroundColor3 = Color3.fromRGB(55, 55, 60)
    bar.Text = ""
    bar.Parent = menu

    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = RED
    fill.BorderSizePixel = 0
    fill.Parent = bar

    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local value = initial
    local dragging = false

    local function update(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )

        value = math.floor(minValue + percent * (maxValue - minValue))
        fill.Size = UDim2.fromScale(percent, 1)
        label.Text = labelText .. ": " .. value
    end

    update(
        bar.AbsolutePosition.X
        + bar.AbsoluteSize.X * ((initial - minValue) / (maxValue - minValue))
    )

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    return function()
        return value
    end
end

local getFov = makeSlider("FOV SIZE", 215, 50, 300, 150)
local getSmoothness = makeSlider("SMOOTHNESS", 275, 1, 100, 35)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -40, 0, 30)
status.Position = UDim2.fromOffset(20, 345)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(190, 190, 190)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = menu

-- FOV circle
local circle = Instance.new("Frame")
circle.Name = "FOVCircle"
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.Position = UDim2.fromScale(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.Parent = gui

Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

local circleStroke = Instance.new("UIStroke")
circleStroke.Thickness = 2
circleStroke.Parent = circle

-- Controls
lockButton.MouseButton1Click:Connect(function()
    lockEnabled = not lockEnabled
    lockButton.Text = "HEAD LOCK: " .. (lockEnabled and "ON" or "OFF")
end)

fireButton.MouseButton1Click:Connect(function()
    autoFire = not autoFire
    fireButton.Text = "AUTO FIRE: " .. (autoFire and "ON" or "OFF")
end)

rageButton.MouseButton1Click:Connect(function()
    rageMode = not rageMode

    if rageMode then
        lockEnabled = true
        autoFire = true
    end

    lockButton.Text = "HEAD LOCK: " .. (lockEnabled and "ON" or "OFF")
    fireButton.Text = "AUTO FIRE: " .. (autoFire and "ON" or "OFF")
    rageButton.Text = "RAGE MODE: " .. (rageMode and "ON" or "OFF")
end)

UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.Period then
        menu.Visible = not menu.Visible
    end
end)

-- Find nearest opted-in player inside the FOV
local function findTarget()
    local closest = nil
    local closestDistance = fov

    local center = Vector2.new(
        camera.ViewportSize.X / 2,
        camera.ViewportSize.Y / 2
    )

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target:GetAttribute("ICT_OptIn") == true then
            local character = target.Character

            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local head = character:FindFirstChild("Head")

                if humanoid and head and humanoid.Health > 0 then
                    local point, visible = camera:WorldToViewportPoint(head.Position)

                    if visible and point.Z > 0 then
                        local distance = (
                            Vector2.new(point.X, point.Y) - center
                        ).Magnitude

                        if distance < closestDistance then
                            closestDistance = distance
                            closest = target
                        end
                    end
                end
            end
        end
    end

    return closest
end

local rainbowTime = 0

RunService.RenderStepped:Connect(function(dt)
    fov = getFov()
    smoothness = getSmoothness()

    circle.Size = UDim2.fromOffset(fov * 2, fov * 2)

    rainbowTime += dt
    circleStroke.Color = Color3.fromHSV((rainbowTime * 0.3) % 1, 1, 1)

    local optedIn = player:GetAttribute("ICT_OptIn") == true

    status.Text = optedIn
        and ("PVP ENABLED | Kills: " .. tostring(player:GetAttribute("ICT_Kills") or 0))
        or "Type !ict on in chat to participate"

    if not optedIn then
        return
    end

    if not lockEnabled and not autoFire then
        return
    end

    local target = findTarget()
    if not target then return end

    local character = target.Character
    local head = character and character:FindFirstChild("Head")
    if not head then return end

    if lockEnabled then
        local alpha = math.clamp(smoothness / 100, 0.01, 1)
        local desired = CFrame.lookAt(camera.CFrame.Position, head.Position)
        camera.CFrame = camera.CFrame:Lerp(desired, alpha)
    end

    if autoFire then
        shotTimer += dt

        if shotTimer >= 0.2 then
            shotTimer = 0
            remote:FireServer("Fire", target.UserId)
        end
    end
end)
