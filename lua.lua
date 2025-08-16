local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local ESPEnabled = true
local AimbotEnabled = false
local ESPKey = Enum.KeyCode.Q
local AimbotKey = Enum.UserInputCode.MouseButton2
local FOV = 300 -- Field of view for aimbot (distance in studs)

-- Function to create or update ESP for a player
local function createESP(player)
    if player == LocalPlayer or not player.Character then
        return
    end

    local highlight = player.Character:FindFirstChild(player.Name .. "_ESP")
    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = player.Name .. "_ESP"
        highlight.Parent = player.Character
    end

    highlight.Adornee = player.Character
    highlight.FillTransparency = 1 -- No fill, only outline
    highlight.OutlineTransparency = 0 -- Fully visible outline
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- Visible through walls
    highlight.OutlineColor = player.Team and player.Team.TeamColor.Color or Color3.fromRGB(255, 80, 10)
end

-- Function to toggle ESP visibility
local function toggleESP()
    ESPEnabled = not ESPEnabled
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local highlight = player.Character:FindFirstChild(player.Name .. "_ESP")
            if highlight then
                highlight.Enabled = ESPEnabled
            elseif ESPEnabled then
                createESP(player)
            end
        end
    end
end

-- Apply ESP to existing players
local function addESP()
    for _, player in pairs(Players:GetPlayers()) do
        if ESPEnabled then
            createESP(player)
        end
    end
end

-- Function to get the closest enemy player within FOV
local function getClosestPlayer()
    local closestPlayer = nil
    local closestDistance = FOV
    local mousePos = UserInputService:GetMouseLocation()

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            if not player.Team or player.Team ~= LocalPlayer.Team then
                local head = player.Character.Head
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if distance < closestDistance then
                        closestDistance = distance
                        closestPlayer = player
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- Aimbot logic
local function aimbotUpdate()
    if AimbotEnabled then
        local target = getClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local headPos = target.Character.Head.Position
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, headPos)
        end
    end
end

-- Handle ESP for new players
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        if ESPEnabled then
            createESP(player)
        end
    end)
end)

-- Clean up ESP when a player leaves
Players.PlayerRemoving:Connect(function(player)
    if player.Character then
        local highlight = player.Character:FindFirstChild(player.Name .. "_ESP")
        if highlight then
            highlight:Destroy()
        end
    end
end)

-- Toggle ESP with key press
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed then
        if input.KeyCode == ESPKey then
            toggleESP()
        elseif input.UserInputType == AimbotKey then
            AimbotEnabled = true
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if not gameProcessed and input.UserInputType == AimbotKey then
        AimbotEnabled = false
    end
end)

-- Connect aimbot to RenderStepped for smooth updates
RunService.RenderStepped:Connect(aimbotUpdate)

-- Initial ESP setup
addESP()
