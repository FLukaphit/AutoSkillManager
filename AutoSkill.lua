
--========================================
-- AUTO SKILL MANAGER v2.0
-- Roblox / Real Executor
--========================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer

-- CONFIG
local E_KEY = 0x45
local F_KEY = 0x46
local PRESS_TIME = 0.10

-- CLEAN OLD GUI
pcall(function()
    local old = CoreGui:FindFirstChild("AutoSkillManager")
    if old then old:Destroy() end
end)

-- STATE
local running = true
local eEnabled = false
local fEnabled = false

local eCooldown = 5
local fCooldown = 5

local function sendKey(key)
    if not running then return end
    if UserInputService:GetFocusedTextBox() then return end

    if type(keypress) ~= "function"
    or type(keyrelease) ~= "function" then
        return
    end

    pcall(function()
        keypress(key)
        task.wait(PRESS_TIME)
        keyrelease(key)
    end)
end

-- GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "AutoSkillManager"
GUI.ResetOnSpawn = false

local parent = (gethui and gethui()) or CoreGui
GUI.Parent = parent

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 270, 0, 255)
Frame.Position = UDim2.new(0, 20, 0.35, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 27, 35)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = GUI

local function label(text, y, color)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1, -20, 0, 25)
    obj.Position = UDim2.new(0, 10, 0, y)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = color or Color3.new(1,1,1)
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = 13
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.Parent = Frame
    return obj
end

local function button(text, x, y, w, color)
    local obj = Instance.new("TextButton")
    obj.Size = UDim2.new(0, w, 0, 30)
    obj.Position = UDim2.new(0, x, 0, y)
    obj.BackgroundColor3 = color
    obj.TextColor3 = Color3.new(1,1,1)
    obj.Text = text
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = 12
    obj.Parent = Frame
    return obj
end

label("AUTO SKILL MANAGER v2.0", 8,
    Color3.fromRGB(0,255,180))

local status = label("STATUS: READY", 38)

local minimize = button("—", 230, 5, 30,
    Color3.fromRGB(60,65,80))

local eButton = button("E : OFF", 10, 75, 115,
    Color3.fromRGB(120,50,50))

local fButton = button("F : OFF", 145, 75, 115,
    Color3.fromRGB(120,50,50))

label("E COOLDOWN (SECONDS)", 112)

local eBox = Instance.new("TextBox")
eBox.Size = UDim2.new(0,75,0,28)
eBox.Position = UDim2.new(0,175,0,108)
eBox.Text = "5"
eBox.BackgroundColor3 = Color3.fromRGB(50,50,60)
eBox.TextColor3 = Color3.new(1,1,1)
eBox.Parent = Frame

label("F COOLDOWN (SECONDS)", 145)

local fBox = Instance.new("TextBox")
fBox.Size = UDim2.new(0,75,0,28)
fBox.Position = UDim2.new(0,175,0,141)
fBox.Text = "5"
fBox.BackgroundColor3 = Color3.fromRGB(50,50,60)
fBox.TextColor3 = Color3.new(1,1,1)
fBox.Parent = Frame

local stopButton = button("STOP ALL", 10, 185, 250,
    Color3.fromRGB(180,45,45))

label("E = STUN | F = BURN", 220,
    Color3.fromRGB(170,180,200))

-- MINIMIZE
local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    for _, obj in ipairs(Frame:GetChildren()) do
        if obj:IsA("GuiObject") and obj ~= minimize then
            obj.Visible = not minimized
        end
    end

    Frame.Size = minimized
        and UDim2.new(0,270,0,42)
        or UDim2.new(0,270,0,255)

    minimize.Text = minimized and "+" or "—"
end)

-- E TOGGLE
eButton.MouseButton1Click:Connect(function()
    eEnabled = not eEnabled
    eButton.Text = eEnabled and "E : ON" or "E : OFF"
    eButton.BackgroundColor3 = eEnabled
        and Color3.fromRGB(30,150,90)
        or Color3.fromRGB(120,50,50)
end)

-- F TOGGLE
fButton.MouseButton1Click:Connect(function()
    fEnabled = not fEnabled
    fButton.Text = fEnabled and "F : ON" or "F : OFF"
    fButton.BackgroundColor3 = fEnabled
        and Color3.fromRGB(30,150,90)
        or Color3.fromRGB(120,50,50)
end)

-- SINGLE AUTO SKILL SCHEDULER
task.spawn(function()

    local nextE = 0
    local nextF = 0

    while running do
        local now = os.clock()

        if UserInputService:GetFocusedTextBox() then
            status.Text = "PAUSED: TYPING"
            task.wait(0.2)
            continue
        end

        if eEnabled and now >= nextE then
            eCooldown = math.clamp(
                tonumber(eBox.Text) or 5, 1, 300
            )

            status.Text = "USING E - STUN"
            sendKey(E_KEY)
            nextE = os.clock() + eCooldown

        elseif fEnabled and now >= nextF then
            fCooldown = math.clamp(
                tonumber(fBox.Text) or 5, 1, 300
            )

            status.Text = "USING F - BURN"
            sendKey(F_KEY)
            nextF = os.clock() + fCooldown

        else
            status.Text = "STATUS: RUNNING"
            task.wait(0.05)
        end
    end
end)

-- STOP ALL
stopButton.MouseButton1Click:Connect(function()
    running = false
    eEnabled = false
    fEnabled = false

    status.Text = "STATUS: STOPPED"

    if type(keyrelease) == "function" then
        pcall(function()
            keyrelease(E_KEY)
            keyrelease(F_KEY)
        end)
    end

    GUI:Destroy()
end)

print("[AUTO SKILL] v2.0 Loaded")
print("[AUTO SKILL] Keyboard listeners: NONE")
