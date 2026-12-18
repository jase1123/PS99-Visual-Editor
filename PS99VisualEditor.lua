
--[[
    PS99 VISUAL EDITOR
    Version: 1.0
    Client-side visual simulator
    Does not modify real PS99 inventory or trades.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Remove previous interface
local Old = PlayerGui:FindFirstChild("PS99VisualEditor")
if Old then Old:Destroy() end

local Purple = Color3.fromRGB(145, 75, 255)
local Background = Color3.fromRGB(17, 17, 23)
local Panel = Color3.fromRGB(27, 27, 37)
local White = Color3.fromRGB(240, 240, 245)
local Gray = Color3.fromRGB(155, 155, 170)

local Inventory = {}
local SavedPresets = {}

local gui = Instance.new("ScreenGui")
gui.Name = "PS99VisualEditor"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

-- Main window
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(680, 460)
main.Position = UDim2.new(0.5, -340, 0.5, -230)
main.BackgroundColor3 = Background
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Purple
stroke.Thickness = 1.5
stroke.Parent = main

-- Dragging
local dragging, dragStart, startPos

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Title bar
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 48)
title.Position = UDim2.fromOffset(18, 0)
title.BackgroundTransparency = 1
title.Text = "PS99  /  VISUAL EDITOR"
title.TextColor3 = White
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -45, 0, 7)
close.BackgroundColor3 = Color3.fromRGB(90, 35, 45)
close.Text = "X"
close.TextColor3 = White
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.Parent = main

Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 155, 1, -60)
sidebar.Position = UDim2.fromOffset(12, 52)
sidebar.BackgroundColor3 = Panel
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 9)

local pages = {}
local currentPage

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -185, 1, -65)
content.Position = UDim2.fromOffset(175, 55)
content.BackgroundColor3 = Panel
content.Parent = main
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 9)

local function clearPage()
    for _, child in ipairs(content:GetChildren()) do
        child:Destroy()
    end
end

local function label(parent, text, position, size, fontSize)
    local obj = Instance.new("TextLabel")
    obj.BackgroundTransparency = 1
    obj.Position = position
    obj.Size = size
    obj.Text = text
    obj.TextColor3 = White
    obj.TextSize = fontSize or 15
    obj.Font = Enum.Font.GothamMedium
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.Parent = parent
    return obj
end

local function button(parent, text, position, size, callback)
    local obj = Instance.new("TextButton")
    obj.Position = position
    obj.Size = size
    obj.BackgroundColor3 = Purple
    obj.Text = text
    obj.TextColor3 = White
    obj.TextSize = 13
    obj.Font = Enum.Font.GothamBold
    obj.Parent = parent

    Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 7)

    obj.MouseButton1Click:Connect(callback)
    return obj
end

local function textbox(parent, placeholder, position, size)
    local obj = Instance.new("TextBox")
    obj.Position = position
    obj.Size = size
    obj.BackgroundColor3 = Background
    obj.PlaceholderText = placeholder
    obj.Text = ""
    obj.TextColor3 = White
    obj.PlaceholderColor3 = Gray
    obj.TextSize = 13
    obj.Font = Enum.Font.Gotham
    obj.ClearTextOnFocus = false
    obj.Parent = parent

    Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 7)

    return obj
end

-- Scrollable list
local function createList()
    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -25, 1, -110)
    list.Position = UDim2.fromOffset(12, 100)
    list.BackgroundColor3 = Background
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.ScrollBarImageColor3 = Purple
    list.CanvasSize = UDim2.new()
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = list

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 7)
    padding.PaddingLeft = UDim.new(0, 7)
    padding.PaddingRight = UDim.new(0, 7)
    padding.Parent = list

    return list
end

-- Inventory renderer
local function renderInventory(search)
    clearPage()

    label(content, "VISUAL INVENTORY", UDim2.fromOffset(15, 12),
        UDim2.fromOffset(400, 30), 19)

    label(content, "These items exist only in this simulator.",
        UDim2.fromOffset(15, 43), UDim2.fromOffset(400, 20), 11)

    local list = createList()

    for index, item in ipairs(Inventory) do
        if not search or search == "" or
            string.find(string.lower(item.name), string.lower(search), 1, true) then

            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -5, 0, 55)
            row.BackgroundColor3 = Panel
            row.Parent = list
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

            label(row, item.name, UDim2.fromOffset(12, 5),
                UDim2.new(1, -100, 0, 22), 14)

            label(row, item.kind .. " | " .. item.rarity,
                UDim2.fromOffset(12, 29),
                UDim2.new(1, -100, 0, 17), 10)

            button(row, "REMOVE", UDim2.new(1, -80, 0, 12),
                UDim2.fromOffset(70, 30), function()
                    table.remove(Inventory, index)
                    renderInventory(search)
                end)
        end
    end
end

-- Catalog
local Catalog = {
    {name = "Huge Cat", kind = "Pet", rarity = "Exclusive"},
    {name = "Huge Dog", kind = "Pet", rarity = "Exclusive"},
    {name = "Huge Dragon", kind = "Pet", rarity = "Exclusive"},
    {name = "Titanic Cat", kind = "Pet", rarity = "Titanic"},
    {name = "Titanic Dragon", kind = "Pet", rarity = "Titanic"},
    {name = "Rainbow Cat", kind = "Pet", rarity = "Rare"},
    {name = "Golden Dog", kind = "Pet", rarity = "Rare"},
    {name = "Rainbow Potion", kind = "Potion", rarity = "Legendary"},
    {name = "Lucky Potion", kind = "Potion", rarity = "Rare"},
    {name = "Coins Potion", kind = "Potion", rarity = "Rare"},
    {name = "Damage Enchant", kind = "Enchant", rarity = "Epic"},
    {name = "Lucky Enchant", kind = "Enchant", rarity = "Epic"},
    {name = "Gems", kind = "Currency", rarity = "Legendary"},
    {name = "Exclusive Egg", kind = "Egg", rarity = "Exclusive"},
}

local function openEditor()
    clearPage()

    label(content, "ITEM EDITOR", UDim2.fromOffset(15, 12),
        UDim2.fromOffset(400, 30), 19)

    label(content, "Search the visual item catalog",
        UDim2.fromOffset(15, 45), UDim2.fromOffset(400, 20), 11)

    local search = textbox(content, "Search pets and items...",
        UDim2.fromOffset(15, 70), UDim2.new(1, -30, 0, 32))

    local list = createList()

    local function update()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end

        for _, item in ipairs(Catalog) do
            if string.find(string.lower(item.name),
                string.lower(search.Text), 1, true) then

                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, -5, 0, 48)
                row.BackgroundColor3 = Panel
                row.Parent = list
                Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

                label(row, item.name, UDim2.fromOffset(10, 3),
                    UDim2.new(1, -100, 0, 20), 13)

                label(row, item.kind .. " | " .. item.rarity,
                    UDim2.fromOffset(10, 25),
                    UDim2.new(1, -100, 0, 16), 10)

                button(row, "ADD", UDim2.new(1, -75, 0, 9),
                    UDim2.fromOffset(65, 29), function()
                        table.insert(Inventory, {
                            name = item.name,
                            kind = item.kind,
                            rarity = item.rarity
                        })
                    end)
            end
        end
    end

    search:GetPropertyChangedSignal("Text"):Connect(update)
    update()
end

-- Trade simulator
local function tradePage()
    clearPage()

    label(content, "TRADE SIMULATOR",
        UDim2.fromOffset(15, 12), UDim2.fromOffset(400, 30), 19)

    label(content, "Create a pretend trade using your visual items.",
        UDim2.fromOffset(15, 43), UDim2.fromOffset(450, 20), 11)

    local list = createList()

    local selected = {}

    for index, item in ipairs(Inventory) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -5, 0, 45)
        row.BackgroundColor3 = Panel
        row.Parent = list
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

        label(row, item.name, UDim2.fromOffset(10, 10),
            UDim2.new(1, -120, 0, 25), 13)

        button(row, "SELECT", UDim2.new(1, -90, 0, 7),
            UDim2.fromOffset(80, 30), function()
                table.insert(selected, item.name)
            end)
    end

    button(content, "SIMULATE TRADE",
        UDim2.new(0, 15, 1, -47),
        UDim2.new(1, -30, 0, 34), function()
            local message = "SIMULATED TRADE\n\nYour selected items:\n"
            message = message .. table.concat(selected, "\n")
            message = message .. "\n\nNo real items were transferred."
            clearPage()
            label(content, message, UDim2.fromOffset(15, 15),
                UDim2.new(1, -30, 1, -30), 15)
        end)
end

-- Gift simulator
local function giftPage()
    clearPage()

    label(content, "GIFT SIMULATOR",
        UDim2.fromOffset(15, 12), UDim2.fromOffset(400, 30), 19)

    label(content, "Preview a pretend gift.",
        UDim2.fromOffset(15, 43), UDim2.fromOffset(400, 20), 11)

    local recipient = textbox(content, "Recipient display name...",
        UDim2.fromOffset(15, 85), UDim2.new(1, -30, 0, 38))

    local gift = textbox(content, "Gift item name...",
        UDim2.fromOffset(15, 135), UDim2.new(1, -30, 0, 38))

    local status = label(content, "Waiting for simulation...",
        UDim2.fromOffset(15, 190), UDim2.new(1, -30, 0, 70), 13)

    button(content, "PREVIEW GIFT",
        UDim2.fromOffset(15, 245),
        UDim2.new(1, -30, 0, 38), function()

            if recipient.Text == "" or gift.Text == "" then
                status.Text = "Enter a recipient and gift first."
                return
            end

            status.Text = "GIFT SIMULATION\n\nItem: " .. gift.Text ..
                "\nRecipient: " .. recipient.Text ..
                "\n\nVisual preview only. No gift was sent."
        end)
end

-- Settings
local function settingsPage()
    clearPage()

    label(content, "SETTINGS",
        UDim2.fromOffset(15, 12), UDim2.fromOffset(400, 30), 19)

    button(content, "SAVE VISUAL PRESET",
        UDim2.fromOffset(15, 65), UDim2.new(1, -30, 0, 38), function()
            SavedPresets.Default = table.clone(Inventory)
        end)

    button(content, "LOAD VISUAL PRESET",
        UDim2.fromOffset(15, 115), UDim2.new(1, -30, 0, 38), function()
            if SavedPresets.Default then
                Inventory = table.clone(SavedPresets.Default)
            end
        end)

    button(content, "RESET INVENTORY",
        UDim2.fromOffset(15, 165), UDim2.new(1, -30, 0, 38), function()
            Inventory = {}
        end)

    label(content, "Presets are stored in memory only.",
        UDim2.fromOffset(15, 220), UDim2.new(1, -30, 0, 30), 11)
end

-- Navigation
local tabs = {
    {"Dashboard", function()
        clearPage()
        label(content, "WELCOME TO PS99 VISUAL EDITOR",
            UDim2.fromOffset(15, 20),
            UDim2.new(1, -30, 0, 35), 18)

        label(content,
            "Manage your simulated inventory and preview trades.",
            UDim2.fromOffset(15, 65),
            UDim2.new(1, -30, 0, 30), 12)

        label(content, "Visual inventory items: " .. #Inventory,
            UDim2.fromOffset(15, 120),
            UDim2.new(1, -30, 0, 35), 16)

        button(content, "OPEN ITEM EDITOR",
            UDim2.fromOffset(15, 175),
            UDim2.new(1, -30, 0, 38), openEditor)
    end},

    {"Inventory", function() renderInventory() end},
    {"Item Editor", openEditor},
    {"Trade Simulator", tradePage},
    {"Gift Simulator", giftPage},
    {"Settings", settingsPage},
}

for index, tab in ipairs(tabs) do
    button(sidebar, tab[1],
        UDim2.fromOffset(8, 12 + (index - 1) * 48),
        UDim2.new(1, -16, 0, 38), tab[2])
end

tabs[1][2]()

-- Keyboard toggle: RightShift
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    end
end)

print("PS99 Visual Editor loaded!")
