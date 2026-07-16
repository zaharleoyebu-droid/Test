-- FPS FLICK Script (ESP + Aimbot + Currency)
-- Используй с умом. Не для публичных серверов.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Настройки (можно менять)
local Settings = {
    ESP = true,
    ESPBox = true,
    ESPName = true,
    ESPDistance = true,
    Aimbot = true,
    AimbotKey = Enum.KeyCode.RightControl, -- зажми для наведения
    AimbotFOV = 25, -- градусы
    AimbotSmooth = 0.3,
    AutoFarmCurrency = true, -- фарм валюты (клик по монетам/кристаллам)
    CurrencyParts = {"Coin", "Crystal", "Money", "Gem"} -- названия частей валюты
}

-- Создаём папку для ESP
local ESPFolder = Instance.new("Folder", LocalPlayer)
ESPFolder.Name = "ESP_Objects"

-- Функция создания ESP
local function CreateESP(plr)
    if plr == LocalPlayer then return end
    local char = plr.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local esp = Instance.new("BillboardGui")
    esp.Name = plr.Name
    esp.Parent = ESPFolder
    esp.AlwaysOnTop = true
    esp.Size = UDim2.new(0, 200, 0, 50)
    esp.StudsOffset = Vector3.new(0, 2.5, 0)
    
    local frame = Instance.new("Frame", esp)
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    frame.BackgroundTransparency = 0.6
    frame.BorderSizePixel = 0
    
    local nameLabel = Instance.new("TextLabel", esp)
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.Position = UDim2.new(0, 0, -0.3, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = plr.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    
    local distLabel = Instance.new("TextLabel", esp)
    distLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = ""
    distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    distLabel.TextScaled = true
    distLabel.Font = Enum.Font.Gotham
    
    return esp
end

-- Обновление ESP
local function UpdateESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local esp = ESPFolder:FindFirstChild(plr.Name)
            if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                if not esp then
                    esp = CreateESP(plr)
                end
                if esp then
                    local dist = (plr.Character.HumanoidRootPart.Position - Camera.CFrame.Position).Magnitude
                    local distLabel = esp:FindFirstChildOfClass("TextLabel")
                    if distLabel and Settings.ESPDistance then
                        distLabel.Text = string.format("%.1f m", dist/3.048) -- футы в метры
                    end
                    esp.Enabled = Settings.ESP
                    local frame = esp:FindFirstChildOfClass("Frame")
                    if frame then
                        frame.Visible = Settings.ESPBox
                    end
                    local nameLabel = esp:FindFirstChildWhichIsA("TextLabel")
                    if nameLabel and nameLabel.Text ~= plr.Name then
                        nameLabel.Visible = Settings.ESPName
                    end
                end
            elseif esp then
                esp:Destroy()
            end
        end
    end
end

-- Аимбот
local function GetClosestPlayer()
    local closest, shortest = nil, math.huge
    local mousePos = UserInputService:GetMouseLocation()
    local center = Vector2.new(mousePos.X, mousePos.Y)
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onScreen = Camera:WorldToViewportPoint(plr.Character.HumanoidRootPart.Position)
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                if dist < Settings.AimbotFOV * 2 and dist < shortest then
                    shortest = dist
                    closest = plr
                end
            end
        end
    end
    return closest
end

-- Фарм валюты (авто-клик по частям)
local function FarmCurrency()
    for _, partName in pairs(Settings.CurrencyParts) do
        for _, part in pairs(workspace:GetDescendants()) do
            if part:IsA("BasePart") and part.Name:find(partName) and part:IsVisible() then
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    -- Имитация клика
                    local args = {
                        [1] = pos.X,
                        [2] = pos.Y
                    }
                    game:GetService("ReplicatedStorage"):FindFirstChild("Click") and 
                    game:GetService("ReplicatedStorage").Click:FireServer(unpack(args))
                    task.wait(0.05)
                end
            end
        end
    end
end

-- Основной цикл
RunService.RenderStepped:Connect(function()
    UpdateESP()
    
    if Settings.AutoFarmCurrency then
        FarmCurrency()
    end
    
    if Settings.Aimbot and UserInputService:IsKeyDown(Settings.AimbotKey) then
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local targetPos = target.Character.HumanoidRootPart.Position + Vector3.new(0, 1.5, 0)
            local lookAt = CFrame.lookAt(Camera.CFrame.Position, targetPos)
            Camera.CFrame = Camera.CFrame:Lerp(lookAt, Settings.AimbotSmooth)
        end
    end
end)

-- Чистка при отключении
game:GetService("Players").PlayerRemoving:Connect(function(plr)
    local esp = ESPFolder:FindFirstChild(plr.Name)
    if esp then esp:Destroy() end
end)

-- Включение/отключение по F1 (для удобства)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.F1 then
        Settings.ESP = not Settings.ESP
    elseif input.KeyCode == Enum.KeyCode.F2 then
        Settings.Aimbot = not Settings.Aimbot
    elseif input.KeyCode == Enum.KeyCode.F3 then
        Settings.AutoFarmCurrency = not Settings.AutoFarmCurrency
    end
end)

print("✅ Скрипт загружен! F1 - ESP | F2 - Aimbot | F3 - Фарм валюты")
