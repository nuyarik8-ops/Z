--[[
    Touch Fling — рабочий скрипт для Roblox экзекутора
    При касании другого игрока вашей ауры его подбрасывает с огромной скоростью.
    Запускайте при уже загруженном персонаже.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")

-- Настройки
local FLING_FORCE = Vector3.new(0, 8000, 0)   -- Сила и направление флинга (чисто вверх)
local AURA_SIZE = 12                           -- Радиус срабатывания
local COOLDOWN = 0.3                           -- Задержка между флингами одного игрока (сек)

-- Создаём часть‑ауру
local aura = Instance.new("Part")
aura.Size = Vector3.new(AURA_SIZE, AURA_SIZE, AURA_SIZE)
aura.Transparency = 1        -- Полностью невидимая
aura.CanCollide = true
aura.Anchored = true
aura.CanTouch = true
aura.Parent = workspace

-- Привязываем ауру к HumanoidRootPart персонажа
local weld = Instance.new("WeldConstraint")
weld.Part0 = aura
weld.Part1 = root
weld.Parent = aura

-- Таблица для отслеживания кулдаунов
local cooldowns = {}

-- Основная функция флинга
local function flingPlayer(targetPart)
    local targetChar = targetPart.Parent
    if not targetChar then return end

    local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    if not (humanoid and targetRoot) then return end
    if humanoid.Health <= 0 then return end

    -- Проверяем кулдаун
    local now = tick()
    if cooldowns[targetChar] and now - cooldowns[targetChar] < COOLDOWN then
        return
    end
    cooldowns[targetChar] = now

    -- Метод 1: BodyVelocity (работает в большинстве игр)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = FLING_FORCE
    bv.Parent = targetRoot
    Debris:AddItem(bv, 0.2) -- удаляем через 0.2 секунды

    -- Метод 2 (резерв): принудительное перемещение через сетевое владение
    -- Полезно в строгих FE-играх, где BodyVelocity блокируется.
    spawn(function()
        if targetRoot:GetNetworkOwner() ~= nil then
            targetRoot:SetNetworkOwner(nil) -- отключаем владельца
        end
        for _ = 1, 5 do
            targetRoot.CFrame = targetRoot.CFrame + Vector3.new(0, 5, 0)
            RunService.Heartbeat:Wait()
        end
    end)
end

-- Подключаем событие касания
aura.Touched:Connect(function(hit)
    -- Игнорируем детали своего персонажа
    if hit:IsDescendantOf(character) then return end
    flingPlayer(hit)
end)

-- Автоматически пересоздаём ауру при респавне персонажа
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    root = character:WaitForChild("HumanoidRootPart")
    weld.Part1 = root
end)

print("Touch Fling активирован! Аура радиусом " .. AURA_SIZE .. " прикреплена к вашему персонажу.")
