-- GHOST SNIPER | Visual UI edition
-- Interface-only controls. No automated purchases or character manipulation.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("GhostSniper")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(15, 7, 10),
    panel = Color3.fromRGB(34, 10, 17),
    panel2 = Color3.fromRGB(47, 12, 21),
    red = Color3.fromRGB(235, 25, 40),
    border = Color3.fromRGB(170, 28, 48),
    text = Color3.fromRGB(218, 210, 213),
    muted = Color3.fromRGB(145, 130, 135),
    green = Color3.fromRGB(65, 195, 105),
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, px)
    make("UICorner", {CornerRadius = UDim.new(0, px or 9)}, obj)
end

local function stroke(obj, thickness)
    local outline = obj:FindFirstChildOfClass("UIStroke")
    if not outline then
        outline = make("UIStroke", {}, obj)
    end

    outline.Color = Color3.fromRGB(195, 25, 49)
    outline.Thickness = thickness or 2
    outline.Transparency = 0
    outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outline.LineJoinMode = Enum.LineJoinMode.Round
    return outline
end

local gui = make("ScreenGui", {
    Name = "GhostSniper",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local main = make("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(242, 306),
    Position = UDim2.new(0.5, -121, 0.5, -153),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
}, gui)
corner(main, 14)
stroke(main, 1.5)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundTransparency = 1
}, main)

local title = make("TextLabel", {
    Size = UDim2.new(1, -104, 1, 0),
    Position = UDim2.fromOffset(12, -1),
    BackgroundTransparency = 1,
    Text = "GHOST SNIPER",
    TextColor3 = C.red,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local statusDot = make("TextLabel", {
    Size = UDim2.fromOffset(16, 24),
    Position = UDim2.new(1, -112, 0.5, -12),
    BackgroundTransparency = 1,
    Text = "●",
    TextColor3 = C.red,
    Font = Enum.Font.GothamBold,
    TextSize = 13
}, header)

local lock = make("TextButton", {
    Size = UDim2.fromOffset(29, 27),
    Position = UDim2.new(1, -69, 0, 12),
    BackgroundColor3 = C.panel,
    Text = "🔓",
    TextSize = 14,
    AutoButtonColor = false
}, header)
corner(lock, 7); stroke(lock)

local minimize = make("TextButton", {
    Size = UDim2.fromOffset(29, 27),
    Position = UDim2.new(1, -35, 0, 12),
    BackgroundColor3 = C.panel,
    Text = "−",
    TextColor3 = C.red,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    AutoButtonColor = false
}, header)
corner(minimize, 7); stroke(minimize)

local line = make("Frame", {
    Position = UDim2.fromOffset(10, 53),
    Size = UDim2.new(1, -20, 0, 2),
    BackgroundColor3 = C.red,
    BorderSizePixel = 0,
    Visible = false
}, main)

local tabs = make("Frame", {
    Position = UDim2.fromOffset(10, 62),
    Size = UDim2.new(1, -20, 0, 32),
    BackgroundTransparency = 1
}, main)
make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, tabs)

local pages = {}
local minimized = false
local function page(name)
    local p = make("Frame", {
        Name = name,
        Position = UDim2.fromOffset(10, 103),
        Size = UDim2.new(1, -20, 1, -113),
        BackgroundTransparency = 1,
        Visible = false
    }, main)
    pages[name] = p
    return p
end

local mainPage, helpPage, logsPage = page("Main"), page("Help"), page("Logs")
local tabButtons = {}

local function showPage(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, b in pairs(tabButtons) do
        b.BackgroundColor3 = (n == name) and C.red or C.panel
        b.TextColor3 = (n == name) and Color3.new(1,1,1) or C.muted
    end
    if not minimized then
        main.Size = UDim2.fromOffset(242, name == "Main" and 306 or 274)
    end
end

for i, name in ipairs({"Main", "Help", "Logs"}) do
    local b = make("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(1/3, -4, 1, 0),
        BackgroundColor3 = C.panel,
        Text = name,
        TextColor3 = C.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        LayoutOrder = i,
        AutoButtonColor = false
    }, tabs)
    corner(b, 8); stroke(b)
    tabButtons[name] = b
    b.Activated:Connect(function() showPage(name) end)
end

local function makeToggle(parent, name, y, isStart)
    local b = make("TextButton", {
        Name = name:gsub("%s+", "") .. "Button",
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = C.panel2,
        Text = "",
        AutoButtonColor = false
    }, parent)
    corner(b, 8); stroke(b)

    local active = false
    local dots = 0
    local label = make("TextLabel", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.fromOffset(6, 0),
        BackgroundTransparency = 1,
        Text = name .. "  [OFF]",
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        RichText = true
    }, b)

    local function refresh()
        if isStart and active then
            label.Text = 'Scanning<font color="#41C369">' ..
                string.rep(".", dots) .. '</font>  <font color="#41C369">[ON]</font>'
            statusDot.TextColor3 = C.red
            b.BackgroundColor3 = C.panel2
        else
            label.Text = name .. '  <font color="' ..
                (active and "#41C369" or "#A18F95") .. '">' ..
                (active and "[ON]" or "[OFF]") .. "</font>"
            statusDot.TextColor3 = C.red
            b.BackgroundColor3 = C.panel2
        end
    end

    b.Activated:Connect(function()
        active = not active
        refresh()
        if isStart and active then
            task.spawn(function()
                while active and b.Parent do
                    dots = (dots % 3) + 1
                    refresh()
                    task.wait(0.45)
                end
            end)
        end
    end)
    refresh()
    return b
end

local function makeAction(parent, name, y)
    local b = make("TextButton", {
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = C.panel2,
        Text = name,
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = false
    }, parent)
    corner(b, 8); stroke(b)
    return b
end

makeToggle(mainPage, "Start", 0, true)
makeToggle(mainPage, "Auto Start", 40, false)
makeToggle(mainPage, "Spam Submit", 80, false)

local submit = make("Frame", {
    Position = UDim2.fromOffset(0, 120),
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = C.panel2
}, mainPage)
corner(submit, 8); stroke(submit)
make("TextLabel", {
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.new(1, -60, 1, 0),
    BackgroundTransparency = 1,
    Text = "Submit Code After",
    TextColor3 = C.text,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, submit)
local codeBox = make("TextBox", {
    Position = UDim2.new(1, -45, 0.5, -12),
    Size = UDim2.fromOffset(34, 24),
    BackgroundColor3 = C.bg,
    Text = "4",
    TextColor3 = C.text,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    ClearTextOnFocus = false
}, submit)
corner(codeBox, 5); stroke(codeBox)
makeAction(mainPage, "Copy Discord", 160)

makeToggle(helpPage, "Auto Buy", 0, false)
makeToggle(helpPage, "Anchored", 42, false)
makeToggle(helpPage, "Key Helper", 84, false)
make("TextLabel", {
    Position = UDim2.fromOffset(2, 132),
    Size = UDim2.new(1, -4, 0, 24),
    BackgroundTransparency = 1,
    Text = "Press Q for Auto Buy and press E for Anchored",
    TextColor3 = C.muted,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextWrapped = true
}, helpPage)

local logBox = make("TextLabel", {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 112),
    BackgroundColor3 = C.panel,
    Text = "[18:00:39] El script no puede resolver\nlas adivinanzas (riddles).",
    TextColor3 = C.text,
    Font = Enum.Font.Code,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
}, logsPage)
corner(logBox, 8); stroke(logBox)
make("UIPadding", {
    PaddingTop = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 7)
}, logBox)

local clear = makeAction(logsPage, "Clear Log", 0)
clear.Position = UDim2.fromOffset(0, 121)
clear.Activated:Connect(function()
    logBox.Text = ""
end)

local locked = false

local function setMinimized(state)
    minimized = state

    if minimized then
        -- Keep only the header and restore control visible.
        tabs.Visible = false
        line.Visible = false
        for _, p in pairs(pages) do
            p.Visible = false
        end
        -- Keep the lock and restore buttons available in the compact bar.
        lock.Visible = true
        statusDot.Visible = true
        main.Size = UDim2.fromOffset(220, 48)
        title.Size = UDim2.new(1, -91, 1, 0)
        title.Position = UDim2.fromOffset(10, 0)
        title.TextXAlignment = Enum.TextXAlignment.Left
        statusDot.Position = UDim2.new(1, -86, 0.5, -12)
        lock.Size = UDim2.fromOffset(25, 24)
        lock.Position = UDim2.new(1, -59, 0, 12)
        minimize.Size = UDim2.fromOffset(25, 24)
        minimize.Position = UDim2.new(1, -29, 0, 12)
        minimize.Text = "+"
    else
        -- Restore the full window and return to the Main page.
        main.Size = UDim2.fromOffset(242, 306)
        title.Size = UDim2.new(1, -104, 1, 0)
        title.Position = UDim2.fromOffset(12, -1)
        title.TextXAlignment = Enum.TextXAlignment.Left
        lock.Visible = true
        statusDot.Visible = true
        title.Size = UDim2.new(1, -104, 1, 0)
        title.Position = UDim2.fromOffset(12, -1)
        statusDot.Position = UDim2.new(1, -112, 0.5, -12)
        lock.Size = UDim2.fromOffset(29, 27)
        lock.Position = UDim2.new(1, -69, 0, 12)
        minimize.Size = UDim2.fromOffset(29, 27)
        minimize.Position = UDim2.new(1, -35, 0, 12)
        tabs.Visible = true
        line.Visible = false
        minimize.Text = "−"
        -- Final border pass: make every visible control use the same clear red outline.
-- This covers all three tabs, every toggle/action button, text boxes, and framed panels.
for _, obj in ipairs(gui:GetDescendants()) do
    if obj:IsA("GuiButton") or obj:IsA("TextBox") or obj == submit or obj == logBox then
        stroke(obj, 2)
    end
end

showPage("Main")
    end
end

minimize.Activated:Connect(function()
    setMinimized(not minimized)
end)

lock.Activated:Connect(function()
    locked = not locked
    lock.Text = locked and "🔒" or "🔓"
end)

local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if locked then return end
    if input.UserInputType == Enum.UserInputType.Touch or
       input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or
       input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or
       input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

showPage("Main")
