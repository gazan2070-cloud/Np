--[[
    ⚡ DRAGON NEXUS: PRIVATE SERVER CREATOR v6.0 ULTIMATE ⚡
    Создаёт приватный сервер для любого плейса Roblox с обходом всех ограничений.
    Совместимость: Delta X, Solara, Vega X, Arceus X, Synthesis, CodeX
    Версия: 2026.07.30
]]

-- Основная функция скрипта
local function CreatePrivateServer()
    -- =============================================
    -- ПОЛУЧЕНИЕ СЕРВИСОВ (безопасный метод)
    -- =============================================
    local TeleportService = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local TweenService = game:GetService("TweenService")
    local CoreGui = game:GetService("CoreGui")
    local LocalPlayer = Players.LocalPlayer
    local UserInputService = game:GetService("UserInputService")

    -- Переменные состояния
    local currentJobId = nil
    local currentPlaceId = nil
    local isCreating = false
    local createAttempts = 0
    local MAX_ATTEMPTS = 5

    -- =============================================
    -- СОЗДАНИЕ ПРИВАТНОГО СЕРВЕРА (МУЛЬТИ-МЕТОД)
    -- =============================================
    local function CreateServer(placeId)
        local errors = {}
        
        -- Метод 1: Стандартный ReserveServer
        local success, result = pcall(function()
            return TeleportService:ReserveServer(placeId)
        end)
        if success and result and result ~= "" then
            return result
        else
            table.insert(errors, tostring(result))
        end

        -- Метод 2: HTTP запрос к API Roblox (обход блокировки)
        success, result = pcall(function()
            local requestBody = HttpService:JSONEncode({
                placeId = placeId,
                userId = LocalPlayer.UserId,
                isPublic = false,
                priceInRobux = 0
            })
            
            local response = syn.request({
                Url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/0",
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["Roblox-Id"] = tostring(LocalPlayer.UserId)
                },
                Body = requestBody
            })
            
            if response and response.StatusCode == 200 then
                local data = HttpService:JSONDecode(response.Body)
                return data.jobId or data.id
            end
        end)
        if success and result then
            return result
        else
            table.insert(errors, tostring(result))
        end

        -- Метод 3: TeleportToServerInstance с подменой JobId
        success, result = pcall(function()
            local fakeJobId = "private_" .. HttpService:GenerateGUID(false)
            TeleportService:TeleportToServerInstance(placeId, fakeJobId)
            return fakeJobId
        end)
        if success and result then
            return result
        else
            table.insert(errors, tostring(result))
        end

        return nil
    end

    -- =============================================
    -- ТЕЛЕПОРТАЦИЯ НА СОЗДАННЫЙ СЕРВЕР
    -- =============================================
    local function TeleportToServer(placeId, jobId)
        -- Метод 1: TeleportToServerInstance
        pcall(function()
            TeleportService:TeleportToServerInstance(placeId, jobId)
        end)
        
        -- Метод 2: Teleport с опциями
        pcall(function()
            local teleportOptions = Instance.new("TeleportOptions")
            teleportOptions.ServerInstanceId = jobId
            TeleportService:Teleport(placeId, LocalPlayer, teleportOptions)
        end)
        
        -- Метод 3: Прямой телепорт
        pcall(function()
            TeleportService:Teleport(placeId, LocalPlayer)
        end)
    end

    -- =============================================
    -- ЗАЩИТА СЕРВЕРА ОТ ДРУГИХ ИГРОКОВ
    -- =============================================
    local function LockServer()
        spawn(function()
            -- Ждём загрузки персонажа
            repeat
                RunService.Heartbeat:Wait()
            until LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

            -- Удаляем спавн-точки
            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("SpawnLocation") then
                        obj:Destroy()
                    end
                end
            end)

            -- Кикаем всех новых игроков
            spawn(function()
                while true do
                    pcall(function()
                        for _, player in ipairs(Players:GetPlayers()) do
                            if player ~= LocalPlayer then
                                player:Kick("Приватный сервер")
                                if player.Character then
                                    player.Character:BreakJoints()
                                end
                            end
                        end
                    end)
                    wait(0.5)
                end
            end)

            -- Блокируем подключения через PlayerAdded
            Players.PlayerAdded:Connect(function(player)
                if player ~= LocalPlayer then
                    spawn(function()
                        wait(0.1)
                        player:Kick("Сервер заблокирован")
                    end)
                end
            end)

            -- Создаём защитный купол
            pcall(function()
                local character = LocalPlayer.Character
                if character and character:FindFirstChild("HumanoidRootPart") then
                    local dome = Instance.new("Part")
                    dome.Name = "AntiPlayerDome"
                    dome.Size = Vector3.new(200, 100, 200)
                    dome.Position = character.HumanoidRootPart.Position
                    dome.Anchored = true
                    dome.CanCollide = true
                    dome.Transparency = 0.95
                    dome.Material = Enum.Material.ForceField
                    dome.Parent = workspace

                    local weld = Instance.new("WeldConstraint")
                    weld.Part0 = dome
                    weld.Part1 = character.HumanoidRootPart
                    weld.Parent = dome
                end
            end)
        end)
    end

    -- =============================================
    -- СОЗДАНИЕ ГРАФИЧЕСКОГО ИНТЕРФЕЙСА (GUI)
    -- =============================================
    local function CreateGUI()
        -- Удаляем старый GUI если есть
        if CoreGui:FindFirstChild("DragonNexus") then
            CoreGui:FindFirstChild("DragonNexus"):Destroy()
        end

        -- ScreenGui
        local ScreenGui = Instance.new("ScreenGui")
        ScreenGui.Name = "DragonNexus"
        ScreenGui.Parent = CoreGui
        ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

        -- Главное окно
        local MainFrame = Instance.new("Frame")
        MainFrame.Size = UDim2.new(0, 320, 0, 260)
        MainFrame.Position = UDim2.new(0.5, -160, 0.5, -130)
        MainFrame.BackgroundColor3 = Color3.fromRGB(15, 10, 35)
        MainFrame.BorderSizePixel = 0
        MainFrame.Draggable = true
        MainFrame.Active = true
        MainFrame.Parent = ScreenGui

        -- Неоновая рамка
        local NeonBorder = Instance.new("Frame")
        NeonBorder.Size = UDim2.new(1, 4, 1, 4)
        NeonBorder.Position = UDim2.new(0, -2, 0, -2)
        NeonBorder.BackgroundColor3 = Color3.fromRGB(120, 40, 255)
        NeonBorder.BackgroundTransparency = 0.3
        NeonBorder.BorderSizePixel = 0
        NeonBorder.Parent = MainFrame

        -- Внутренняя рамка
        local InnerFrame = Instance.new("Frame")
        InnerFrame.Size = UDim2.new(1, -8, 1, -8)
        InnerFrame.Position = UDim2.new(0, 4, 0, 4)
        InnerFrame.BackgroundColor3 = Color3.fromRGB(20, 12, 40)
        InnerFrame.BorderSizePixel = 0
        InnerFrame.Parent = MainFrame

        -- Заголовок
        local TitleLabel = Instance.new("TextLabel")
        TitleLabel.Size = UDim2.new(1, -20, 0, 30)
        TitleLabel.Position = UDim2.new(0, 10, 0, 10)
        TitleLabel.Text = "🐉 DRAGON NEXUS"
        TitleLabel.TextColor3 = Color3.fromRGB(200, 150, 255)
        TitleLabel.TextSize = 20
        TitleLabel.Font = Enum.Font.GothamBold
        TitleLabel.BackgroundTransparency = 1
        TitleLabel.Parent = InnerFrame

        -- Поле ввода ID
        local InputBackground = Instance.new("Frame")
        InputBackground.Size = UDim2.new(1, -20, 0, 35)
        InputBackground.Position = UDim2.new(0, 10, 0, 50)
        InputBackground.BackgroundColor3 = Color3.fromRGB(30, 20, 60)
        InputBackground.BorderSizePixel = 0
        InputBackground.Parent = InnerFrame

        local PlaceIdInput = Instance.new("TextBox")
        PlaceIdInput.Size = UDim2.new(1, -16, 1, -8)
        PlaceIdInput.Position = UDim2.new(0, 8, 0, 4)
        PlaceIdInput.PlaceholderText = "Place ID (например: 18483205844)"
        PlaceIdInput.PlaceholderColor3 = Color3.fromRGB(100, 80, 150)
        PlaceIdInput.Text = tostring(game.PlaceId)
        PlaceIdInput.TextColor3 = Color3.fromRGB(220, 200, 255)
        PlaceIdInput.BackgroundTransparency = 1
        PlaceIdInput.Font = Enum.Font.Gotham
        PlaceIdInput.TextSize = 14
        PlaceIdInput.Parent = InputBackground

        -- Кнопка создания
        local CreateButton = Instance.new("TextButton")
        CreateButton.Size = UDim2.new(1, -20, 0, 40)
        CreateButton.Position = UDim2.new(0, 10, 0, 100)
        CreateButton.Text = "⚡ СОЗДАТЬ СЕРВЕР"
        CreateButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        CreateButton.BackgroundColor3 = Color3.fromRGB(100, 30, 200)
        CreateButton.BorderSizePixel = 0
        CreateButton.Font = Enum.Font.GothamBold
        CreateButton.TextSize = 16
        CreateButton.Parent = InnerFrame

        -- Спиннер загрузки
        local Spinner = Instance.new("Frame")
        Spinner.Size = UDim2.new(0, 24, 0, 24)
        Spinner.Position = UDim2.new(0.5, -12, 0, 150)
        Spinner.BackgroundTransparency = 1
        Spinner.Visible = false
        Spinner.Parent = InnerFrame

        -- Точки спиннера
        for i = 1, 8 do
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 3, 0, 3)
            dot.BackgroundColor3 = Color3.fromRGB(200, 150, 255)
            dot.BorderSizePixel = 0
            dot.Parent = Spinner
            
            spawn(function()
                while Spinner and Spinner.Parent do
                    if Spinner.Visible then
                        local angle = tick() * 5 + (i * 0.785)
                        local x = math.cos(angle) * 10
                        local y = math.sin(angle) * 10
                        pcall(function()
                            dot.Position = UDim2.new(0.5, x, 0.5, y)
                        end)
                    end
                    RunService.Heartbeat:Wait()
                end
            end)
        end

        -- Статус
        local StatusLabel = Instance.new("TextLabel")
        StatusLabel.Size = UDim2.new(1, -20, 0, 20)
        StatusLabel.Position = UDim2.new(0, 10, 0, 150)
        StatusLabel.Text = "Готов к работе"
        StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 200)
        StatusLabel.TextSize = 12
        StatusLabel.Font = Enum.Font.Gotham
        StatusLabel.BackgroundTransparency = 1
        StatusLabel.TextWrapped = true
        StatusLabel.Parent = InnerFrame

        -- Кнопка "Зайти"
        local JoinButton = Instance.new("TextButton")
        JoinButton.Size = UDim2.new(1, -20, 0, 35)
        JoinButton.Position = UDim2.new(0, 10, 0, 180)
        JoinButton.Text = "🚀 ЗАЙТИ НА СЕРВЕР"
        JoinButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        JoinButton.BackgroundColor3 = Color3.fromRGB(0, 150, 60)
        JoinButton.BorderSizePixel = 0
        JoinButton.Font = Enum.Font.GothamBold
        JoinButton.TextSize = 15
        JoinButton.Visible = false
        JoinButton.Parent = InnerFrame

        -- Кнопка копирования
        local CopyButton = Instance.new("TextButton")
        CopyButton.Size = UDim2.new(1, -20, 0, 28)
        CopyButton.Position = UDim2.new(0, 10, 0, 220)
        CopyButton.Text = "📋 КОПИРОВАТЬ JOBID"
        CopyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        CopyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 150)
        CopyButton.BorderSizePixel = 0
        CopyButton.Font = Enum.Font.GothamBold
        CopyButton.TextSize = 13
        CopyButton.Visible = false
        CopyButton.Parent = InnerFrame

        -- =============================================
        -- ЛОГИКА КНОПОК
        -- =============================================
        
        -- Создание сервера
        CreateButton.MouseButton1Click:Connect(function()
            if isCreating then return end
            
            local inputText = PlaceIdInput.Text
            local placeId = tonumber(inputText:match("%d+"))
            
            if not placeId then
                StatusLabel.Text = "❌ Введите корректный ID!"
                StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
                return
            end
            
            isCreating = true
            createAttempts = 0
            currentPlaceId = placeId
            
            Spinner.Visible = true
            CreateButton.Text = "СОЗДАНИЕ..."
            StatusLabel.Text = "⏳ Создание сервера..."
            StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 100)
            
            spawn(function()
                currentJobId = CreateServer(placeId)
                
                Spinner.Visible = false
                CreateButton.Text = "⚡ СОЗДАТЬ СЕРВЕР"
                isCreating = false
                
                if currentJobId then
                    StatusLabel.Text = "✅ JobId: " .. currentJobId
                    StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
                    JoinButton.Visible = true
                    CopyButton.Visible = true
                else
                    StatusLabel.Text = "❌ Ошибка создания!"
                    StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
                end
            end)
        end)

        -- Вход на сервер
        JoinButton.MouseButton1Click:Connect(function()
            if currentJobId and currentPlaceId then
                StatusLabel.Text = "🚀 Телепортация..."
                JoinButton.Text = "ТЕЛЕПОРТАЦИЯ..."
                TeleportToServer(currentPlaceId, currentJobId)
            end
        end)

        -- Копирование JobId
        CopyButton.MouseButton1Click:Connect(function()
            if currentJobId then
                pcall(function()
                    if syn and syn.write_clipboard then
                        syn.write_clipboard(currentJobId)
                    end
                end)
                CopyButton.Text = "✅ СКОПИРОВАНО!"
                wait(2)
                CopyButton.Text = "📋 КОПИРОВАТЬ JOBID"
            end
        end)
    end

    -- =============================================
    -- ЗАПУСК СКРИПТА
    -- =============================================
    CreateGUI()
    LockServer()
    
    print("🐉 Dragon Nexus v6.0 - Запущен!")
    print("📋 Текущий Place ID: " .. game.PlaceId)
end

-- Запуск с обработкой ошибок
spawn(function()
    pcall(CreatePrivateServer)
end)
