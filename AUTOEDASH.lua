-- AUTO E-DASH | Evade
repeat task.wait() until game:IsLoaded()
local Players, Input, Run = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.EDASH_CLOSE then pcall(env.EDASH_CLOSE) end

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn, gui.DisplayOrder = false, 50
gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local connections = {}
local function on(signal, fn) table.insert(connections, signal:Connect(fn)) end
local rgb = Color3.fromRGB
local GRAY, EDGE, DARK, PANEL = rgb(116, 116, 116), rgb(84, 84, 84), rgb(64, 56, 56), rgb(68, 68, 68)
local WHITE, RED, GREEN = Color3.new(1, 1, 1), rgb(100, 36, 36), rgb(50, 140, 75)

local function make(class, parent, pos, size, color, text, radius)
    local o = Instance.new(class, parent)
    o.Position, o.Size, o.BorderSizePixel = pos, size, 0
    if color then o.BackgroundColor3 = color else o.BackgroundTransparency = 1 end
    if text then
        -- Architype Aubette tidak ada di Roblox, Arcade yang paling mirip
        o.Text, o.TextColor3, o.Font, o.TextScaled = text, WHITE, Enum.Font.Arcade, true
    end
    if radius then Instance.new("UICorner", o).CornerRadius = UDim.new(0, radius) end
    return o
end
local S, O, XY = UDim2.fromScale, UDim2.fromOffset, UDim2.new
local function press(t) return t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 end

-- sudut kiri bawah: ubah lebar dan tinggi secara bebas
local function resizable(frame, minW, minH)
    local grip = make("TextButton", frame, XY(0, 4, 1, -20), O(16, 16), nil, "L")
    grip.ZIndex = 5
    local from, size, position
    on(grip.InputBegan, function(i)
        if press(i.UserInputType) then
            from, size, position, frame.Draggable = i.Position, frame.AbsoluteSize, frame.Position, false
        end
    end)
    on(Input.InputChanged, function(i)
        if not from then return end
        if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local d = i.Position - from
        local w = math.clamp(size.X - d.X, minW, 600)
        local h = math.clamp(size.Y + d.Y, minH, 400)
        frame.Size = O(w, h)
        frame.Position = XY(position.X.Scale, position.X.Offset + size.X - w, position.Y.Scale, position.Y.Offset)
    end)
    on(Input.InputEnded, function(i)
        if press(i.UserInputType) then from, frame.Draggable = nil, true end
    end)
end

---------------- PANEL AWAL ----------------
local main = make("Frame", gui, XY(0.5, -130, 0, 30), O(260, 112), GRAY, nil, 12)
main.Active, main.Draggable = true, true
local stroke = Instance.new("UIStroke", main)
stroke.Color, stroke.Thickness = EDGE, 2
local close = make("TextButton", main, S(0.03, 0.04), S(0.07, 0.17), nil, "X")
local mini = make("TextButton", main, S(0.11, 0.04), S(0.07, 0.17), nil, "_")
close.TextColor3, mini.TextColor3 = DARK, DARK
local stats = make("TextLabel", main, S(0.21, 0.07), S(0.3, 0.11), nil, "FPS - MS -")
stats.TextColor3 = RED
make("TextLabel", main, S(0.07, 0.3), S(0.52, 0.18), nil, "AUTO E-DASH")
make("TextLabel", main, S(0.07, 0.68), S(0.52, 0.18), nil, "AUTO EMOTE")
local activeButton = make("TextButton", main, S(0.64, 0.23), S(0.31, 0.3), DARK, "ACTIVE", 10)
local selectButton = make("TextButton", main, S(0.64, 0.61), S(0.31, 0.3), DARK, "SELECT v", 10)
for _, b in ipairs({activeButton, selectButton}) do
    local limit = Instance.new("UITextSizeConstraint", b)
    limit.MaxTextSize = 16
end
resizable(main, 200, 90)

local slot = 1
local list = make("Frame", main, XY(0.64, 0, 0.93, 0), XY(0.31, 0, 0, 6 * 24 + 4), DARK, nil, 8)
list.Visible, list.ZIndex = false, 6
for i = 1, 6 do
    local b = make("TextButton", list, XY(0, 4, 0, 4 + (i - 1) * 24), XY(1, -8, 0, 20), EDGE, "SLOT " .. i, 6)
    b.ZIndex = 7
    on(b.MouseButton1Click, function()
        slot, list.Visible = i, false
        selectButton.Text = "SLOT " .. i .. " v"
    end)
end
on(selectButton.MouseButton1Click, function() list.Visible = not list.Visible end)

---------------- E-DASH ----------------
local running, token = false, 0
local manager
pcall(function() manager = game:GetService("VirtualInputManager") end)
local function key(code, down)
    pcall(function() manager:SendKeyEvent(down, code, false, game) end)
end
local function tap(code)
    key(code, true)
    task.wait(0.05)
    key(code, false)
end
local KEYS = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three,
    Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six}

local function grounded()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    return workspace:Raycast(root.Position, Vector3.new(0, -3.6, 0), params) ~= nil
        and root.AssemblyLinearVelocity.Y < 2
end
local function jump()
    tap(Enum.KeyCode.Space)
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.Jump = true end
end
local function loop(mine)
    local function alive() return running and token == mine end
    while alive() do
        jump()                              -- 1. lompat
        task.wait(1)                        -- 2. tunggu 1 detik
        if not alive() then break end
        key(Enum.KeyCode.C, true)           -- 3. jongkok
        tap(Enum.KeyCode.G)                 -- 4. emote sesuai slot
        task.wait(0.1)
        tap(KEYS[slot])
        local start = os.clock()
        while alive() and not grounded() and os.clock() - start < 3 do task.wait() end
        key(Enum.KeyCode.C, false)          -- 5. menyentuh lantai, ulangi
        task.wait(0.05)
    end
    key(Enum.KeyCode.C, false)
end

---------------- PANEL ON/OFF ----------------
local panel = make("Frame", gui, XY(0.5, 145, 0, 45), O(150, 75), PANEL)
panel.Visible, panel.Active, panel.Draggable = false, true, true
local power = make("TextButton", panel, S(0.25, 0.2), S(0.5, 0.6), PANEL, "OFF")
resizable(panel, 80, 45)
local function setRunning(value)
    running = value
    token += 1
    power.Text = value and "ON" or "OFF"
    power.BackgroundColor3 = value and GREEN or PANEL
    if value then task.spawn(loop, token) else key(Enum.KeyCode.C, false) end
end
on(power.MouseButton1Click, function() setRunning(not running) end)
on(activeButton.MouseButton1Click, function()
    panel.Visible = not panel.Visible
    activeButton.BackgroundColor3 = panel.Visible and GREEN or DARK
    if not panel.Visible then setRunning(false) end
end)

---------------- LOGO, KONFIRMASI, FPS ----------------
local logo = make("TextButton", gui, O(20, 90), O(52, 52), DARK, "SC", 26)
logo.Visible, logo.Draggable = false, true
on(mini.MouseButton1Click, function() main.Visible, logo.Visible, list.Visible = false, true, false end)
on(logo.MouseButton1Click, function() main.Visible, logo.Visible = true, false end)

local ask = make("Frame", gui, XY(0.5, -110, 0.5, -48), O(220, 96), PANEL, nil, 12)
ask.Visible, ask.ZIndex, ask.Active = false, 20, true
local question = make("TextLabel", ask, O(20, 10), O(180, 24), nil, "TUTUP SCRIPT?")
local cancel = make("TextButton", ask, O(12, 48), O(94, 34), EDGE, "CANCEL", 8)
local confirm = make("TextButton", ask, O(114, 48), O(94, 34), rgb(170, 50, 50), "CONFIRM", 8)
question.ZIndex, cancel.ZIndex, confirm.ZIndex = 21, 21, 21

local frames, last = 0, os.clock()
on(Run.RenderStepped, function()
    frames += 1
    local now = os.clock()
    if now - last < 0.5 then return end
    stats.Text = "FPS " .. math.floor(frames / (now - last) + 0.5)
        .. " MS " .. math.floor(player:GetNetworkPing() * 2000)
    frames, last = 0, now
end)

local function shutdown()
    setRunning(false)
    for _, c in ipairs(connections) do c:Disconnect() end
    gui:Destroy()
end
env.EDASH_CLOSE = shutdown
on(close.MouseButton1Click, function() ask.Visible = true end)
on(cancel.MouseButton1Click, function() ask.Visible = false end)
on(confirm.MouseButton1Click, shutdown)
