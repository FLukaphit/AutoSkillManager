
--========================================
-- AUTO SKILL MANAGER v1.0
-- Game: Digimon
-- Executor: REAL
--========================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer

-- CONFIG
local E_KEY = 0x45
local F_KEY = 0x46

local E_INTERVAL = 5
local F_INTERVAL = 5
local PRESS_TIME = 0.10

-- CLEAN OLD GUI
pcall(function()
    CoreGui:FindFirstChild("AutoSkillManager"):Destroy()
end)

-- GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "AutoSkillManager"
GUI.ResetOnSpawn = false

local Parent = (gethui and gethui()) or CoreGui
GUI.Parent = Parent

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 270, 0, 255)
Frame.Position = UDim2.new(0, 20, 0.35, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 27, 35)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = GUI

local function createLabel(text, y, color, size)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -20, 0, 25)
    L.Position = UDim2.new(0, 10, 0, y)
    L.BackgroundTransparency = 1
    L.Text = text
    L.TextColor3 = color or Color3.new(1,1,1)
    L.Font = Enum.Font.GothamBold
    L.TextSize = size or 13
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.Parent = Frame
    return L
end

local function createButton(text, x, y, w, color)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(0, w, 0, 30)
    B.Position = UDim2.new(0, x, 0, y)
    B.BackgroundColor3 = color
    B.TextColor3 = Color3.new(1,1,1)
    B.Text = text
    B.Font = Enum.Font.GothamBold
    B.TextSize = 12
    B.Parent = Frame
    return B
end

createLabel("AUTO SKILL MANAGER", 8,
    Color3.fromRGB(0,255,180), 16)

local status = createLabel("STATUS: READY", 38,
    Color3.fromRGB(255,255,255))

local eEnabled = false
local fEnabled = false
local running = true

local eButton = createButton(
    "E : OFF", 10, 75, 115,
    Color3.fromRGB(120,50,50)
)

local fButton = createButton(
    "F : OFF", 145, 75, 115,
    Color3.fromRGB(120,50,50)
)

createLabel("E COOLDOWN (SECONDS)", 112)
local eBox = Instance.new("TextBox")
eBox.Size = UDim2.new(0, 75, 0, 28)
eBox.Position = UDim2.new(0, 175, 0, 108)
eBox.Text = "5"
eBox.BackgroundColor3 = Color3.fromRGB(50,50,60)
eBox.TextColor3 = Color3.new(1,1,1)
eBox.Parent = Frame

createLabel("F COOLDOWN (SECONDS)", 145)
local fBox = Instance.new("TextBox")
fBox.Size = UDim2.new(0, 75, 0, 28)
fBox.Position = UDim2.new(0, 175, 0, 141)
fBox.Text = "5"
fBox.BackgroundColor3 = Color3.fromRGB(50,50,60)
fBox.TextColor3 = Color3.new(1,1,1)
fBox.Parent = Frame

local stopButton = createButton(
    "STOP ALL", 10, 185, 250,
    Color3.fromRGB(180,45,45)
)

createLabel("E = STUN  |  F = BURN", 220,
    Color3.fromRGB(170,180,200), 11)

-- KEY PRESS
local function pressKey(key)
    if not running then return end

    if not keypress or not keyrelease then
        status.Text = "ERROR: INPUT API MISSING"
        return
    end

    local ok, err = pcall(function()
        keypress(key)
        task.wait(PRESS_TIME)
        keyrelease(key)
    end)

    if not ok then
        warn("[AUTO SKILL]", err)
        status.Text = "INPUT ERROR"
    end
end

-- TOGGLE E
eButton.MouseButton1Click:Connect(function()
    eEnabled = not eEnabled

    eButton.Text = eEnabled and "E : ON" or "E : OFF"
    eButton.BackgroundColor3 = eEnabled
        and Color3.fromRGB(30,150,90)
        or Color3.fromRGB(120,50,50)
end)

-- TOGGLE F
fButton.MouseButton1Click:Connect(function()
    fEnabled = not fEnabled

    fButton.Text = fEnabled and "F : ON" or "F : OFF"
    fButton.BackgroundColor3 = fEnabled
        and Color3.fromRGB(30,150,90)
        or Color3.fromRGB(120,50,50)
end)

-- AUTO E LOOP
task.spawn(function()
    while running do
        if eEnabled then
            local interval = math.clamp(
                tonumber(eBox.Text) or 5, 1, 300
            )

            status.Text = "STATUS: USING E - STUN"
            pressKey(E_KEY)

            task.wait(interval)
        else
            task.wait(0.2)
        end
    end
end)

-- AUTO F LOOP
task.spawn(function()
    while running do
        if fEnabled then
            local interval = math.clamp(
                tonumber(fBox.Text) or 5, 1, 300
            )

            status.Text = "STATUS: USING F - BURN"
            pressKey(F_KEY)

            task.wait(interval)
        else
            task.wait(0.2)
        end
    end
end)

-- STOP ALL
stopButton.MouseButton1Click:Connect(function()
    eEnabled = false
    fEnabled = false
    running = false

    eButton.Text = "E : OFF"
    fButton.Text = "F : OFF"

    status.Text = "STATUS: STOPPED"

    task.wait(0.2)
    GUI:Destroy()
end)

print("[AUTO SKILL] Loaded successfully")
print("[AUTO SKILL] E / F Ready")
