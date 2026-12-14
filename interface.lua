--[[
    MS SCRIPTS | VOLLEYBALL LEGENDS
    Version: 1.0
    Theme: Dark Purple
    UI: Mobile Friendly
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Purple = Color3.fromRGB(145, 75, 255)
local Dark = Color3.fromRGB(13, 12, 19)
local Panel = Color3.fromRGB(23, 21, 32)
local White = Color3.fromRGB(245, 242, 255)

local Screen = Instance.new("ScreenGui")
Screen.Name = "MSScripts"
Screen.ResetOnSpawn = false

local Parent = (gethui and gethui()) or Player:WaitForChild("PlayerGui")
Screen.Parent = Parent

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(540, 350)
Main.Position = UDim2.new(0.5, -270, 0.5, -175)
Main.BackgroundColor3 = Dark
Main.BorderSizePixel = 0
Main.Parent = Screen

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Purple
Stroke.Thickness = 1.5

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Panel
Header.BorderSizePixel = 0
Header.Parent = Main

Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.7, 0, 1, 0)
Title.Position = UDim2.fromOffset(18, 0)
Title.BackgroundTransparency = 1
Title.Text = "MS SCRIPTS"
Title.TextColor3 = White
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Version = Instance.new("TextLabel")
Version.Position = UDim2.new(0, 150, 0, 20)
Version.Size = UDim2.fromOffset(55, 18)
Version.BackgroundTransparency = 1
Version.Text = "V1.0"
Version.TextColor3 = Purple
Version.Font = Enum.Font.GothamBold
Version.TextSize = 10
Version.Parent = Header

-- Drag
local dragging, dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Minimize
local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 30)
Minimize.Position = UDim2.new(1, -45, 0, 12)
Minimize.BackgroundColor3 = Purple
Minimize.Text = "—"
Minimize.TextColor3 = White
Minimize.Font = Enum.Font.GothamBold
Minimize.TextSize = 18
Minimize.Parent = Header
Instance.new("UICorner", Minimize).CornerRadius = UDim.new(0, 7)

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(0, 55)
Content.Size = UDim2.new(1, 0, 1, -55)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 145, 1, 0)
Sidebar.BackgroundColor3 = Panel
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Content

local Pages = Instance.new("Frame")
Pages.Position = UDim2.fromOffset(155, 10)
Pages.Size = UDim2.new(1, -165, 1, -20)
Pages.BackgroundTransparency = 1
Pages.Parent = Content

local PageNames = {
    {"◈", "ESP"},
    {"◎", "AIM"},
    {"✦", "MISC"},
    {"⚡", "FARM"},
    {"↻", "SPINS"},
    {"⚙", "CONFIG"}
}

local CurrentPage

local function CreatePage(name)
    local Page = Instance.new("ScrollingFrame")
    Page.Name = name
    Page.Size = UDim2.fromScale(1, 1)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 3
    Page.ScrollBarImageColor3 = Purple
    Page.CanvasSize = UDim2.fromOffset(0, 0)
    Page.Visible = false
    Page.Parent = Pages

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 9)
    Layout.Parent = Page

    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Page.CanvasSize = UDim2.fromOffset(0, Layout.AbsoluteContentSize.Y + 10)
    end)

    return Page
end

local function AddLabel(Page, text)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -8, 0, 35)
    Label.BackgroundColor3 = Panel
    Label.Text = "  " .. text
    Label.TextColor3 = White
    Label.TextSize = 13
    Label.Font = Enum.Font.GothamBold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Page
    Instance.new("UICorner", Label).CornerRadius = UDim.new(0, 7)
end

local function AddToggle(Page, text)
    local Enabled = false

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -8, 0, 43)
    Button.BackgroundColor3 = Panel
    Button.Text = ""
    Button.Parent = Page
    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Position = UDim2.fromOffset(12, 0)
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = White
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Button

    local Switch = Instance.new("Frame")
    Switch.Size = UDim2.fromOffset(35, 19)
    Switch.Position = UDim2.new(1, -47, 0.5, -9)
    Switch.BackgroundColor3 = Color3.fromRGB(55, 52, 65)
    Switch.Parent = Button
    Instance.new("UICorner", Switch).CornerRadius = UDim.new(1, 0)

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.fromOffset(13, 13)
    Dot.Position = UDim2.fromOffset(3, 3)
    Dot.BackgroundColor3 = White
    Dot.Parent = Switch
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    Button.MouseButton1Click:Connect(function()
        Enabled = not Enabled

        TweenService:Create(Switch, TweenInfo.new(0.2), {
            BackgroundColor3 = Enabled and Purple
                or Color3.fromRGB(55, 52, 65)
        }):Play()

        TweenService:Create(Dot, TweenInfo.new(0.2), {
            Position = Enabled
                and UDim2.fromOffset(19, 3)
                or UDim2.fromOffset(3, 3)
        }):Play()
    end)

    return Button
end

local TabButtons = {}

for i, item in ipairs(PageNames) do
    local Page = CreatePage(item[2])

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -14, 0, 40)
    Button.Position = UDim2.fromOffset(7, 8 + (i-1)*47)
    Button.BackgroundColor3 = Panel
    Button.Text = item[1] .. "   " .. item[2]
    Button.TextColor3 = White
    Button.TextSize = 12
    Button.Font = Enum.Font.GothamBold
    Button.Parent = Sidebar
    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 7)

    TabButtons[item[2]] = {Button, Page}

    Button.MouseButton1Click:Connect(function()
        for _, data in pairs(TabButtons) do
            data[2].Visible = false
            data[1].BackgroundColor3 = Panel
        end

        Page.Visible = true
        Button.BackgroundColor3 = Purple
        CurrentPage = item[2]
    end)
end

-- ESP
local ESP = TabButtons.ESP[2]
AddLabel(ESP, "PLAYER VISUALS")
AddToggle(ESP, "Player information")
AddToggle(ESP, "Ball indicator")

-- AIM
local AIM = TabButtons.AIM[2]
AddLabel(AIM, "AIM SETTINGS")
AddToggle(AIM, "Visual aim indicator")
AddToggle(AIM, "Ball tracking display")

-- MISC
local MISC = TabButtons.MISC[2]
AddLabel(MISC, "REDEEM CENTER")
AddToggle(MISC, "Show public code information")
AddLabel(MISC, "ROLLBACK")
AddToggle(MISC, "Save configuration snapshots")
AddLabel(MISC, "SAFETY")
AddToggle(MISC, "Runtime error monitoring")
AddToggle(MISC, "Duplicate execution protection")

-- FARM
local FARM = TabButtons.FARM[2]
AddLabel(FARM, "FARM CENTER")
AddToggle(FARM, "Task progress tracker")
AddToggle(FARM, "Session statistics")

-- SPINS
local SPINS = TabButtons.SPINS[2]
AddLabel(SPINS, "SPIN MANAGER")
AddToggle(SPINS, "Spin history")
AddToggle(SPINS, "Rollback configuration")

-- CONFIG
local CONFIG = TabButtons.CONFIG[2]
AddLabel(CONFIG, "INTERFACE")
AddToggle(CONFIG, "Purple theme")
AddToggle(CONFIG, "Animations")
AddToggle(CONFIG, "Mobile layout")

TabButtons.ESP[1]:Activate()

Minimize.MouseButton1Click:Connect(function()
    Content.Visible = not Content.Visible
    Main.Size = Content.Visible
        and UDim2.fromOffset(540, 350)
        or UDim2.fromOffset(540, 55)
end)

print("[MS SCRIPTS] Interface loaded successfully.")
