local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/refs/heads/main/dist/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Characters = workspace:WaitForChild("Characters")

local Config = {
    Enabled = false,
    ShowName = true,
    ShowHealth = true,
    ShowDistance = true,
    IgnoreInvisible = true,
    MaxDistance = 500,
    FillColor = Color3.fromRGB(255, 50, 50),
    OutlineColor = Color3.fromRGB(255, 255, 255),
    FillTransparency = 0.65,
}

local Cache = {}

local Window = WindUI:CreateWindow({
    Title = "azura totalmente",
    Icon = "swords",
    Author = "azurawishes",
    Folder = "MeuHubESP",
    Size = UDim2.fromOffset(580, 460),
    Transparent = true,
    Theme = "Dark",
})

local Visuals = Window:Tab({
    Title = "Visuals",
    Icon = "eye",
})

local function Remove(Character)
    local Data = Cache[Character]

    if not Data then return end

    Data.Highlight:Destroy()
    Data.Billboard:Destroy()

    Cache[Character] = nil
end

local function Clear()
    for Character in pairs(Cache) do
        Remove(Character)
    end
end

local function Register(Character)
    if not RunService:IsStudio() then return end
    if Cache[Character] then return end
    if Character == Player.Character then return end

    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    local Head = Character:FindFirstChild("Head")

    if not Humanoid or not Head then return end

    local Highlight = Instance.new("Highlight")
    Highlight.Name = "AzuraHighlight"
    Highlight.Adornee = Character
    Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    Highlight.Parent = Character

    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "AzuraBillboard"
    Billboard.Adornee = Head
    Billboard.Size = UDim2.fromOffset(220, 55)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.AlwaysOnTop = false
    Billboard.Parent = Player:WaitForChild("PlayerGui")

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.fromScale(1, 1)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.TextStrokeTransparency = 0.3
    Label.TextSize = 13
    Label.Font = Enum.Font.GothamMedium
    Label.Parent = Billboard

    Cache[Character] = {
        Highlight = Highlight,
        Billboard = Billboard,
        Label = Label,
        Humanoid = Humanoid,
        Head = Head,
    }
end

local function Update()
    if not Config.Enabled then return end

    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")

    if not Root then return end

    for Target, Data in pairs(Cache) do
        if not Target.Parent or not Data.Head.Parent then
            Remove(Target)
            continue
        end

        local Distance = (Root.Position - Data.Head.Position).Magnitude

        local Visible = Data.Humanoid.Health > 0
            and Distance <= Config.MaxDistance
            and not (
                Config.IgnoreInvisible
                and Target:GetAttribute("Invisible")
            )

        Data.Highlight.Enabled = Visible
        Data.Billboard.Enabled = Visible

        Data.Highlight.FillColor = Config.FillColor
        Data.Highlight.OutlineColor = Config.OutlineColor
        Data.Highlight.FillTransparency = Config.FillTransparency

        local Information = {}

        if Config.ShowName then
            table.insert(Information, Target.Name)
        end

        if Config.ShowHealth then
            table.insert(Information, string.format(
                "%d / %d HP",
                Data.Humanoid.Health,
                Data.Humanoid.MaxHealth
            ))
        end

        if Config.ShowDistance then
            table.insert(Information, string.format(
                "%d studs",
                Distance
            ))
        end

        Data.Label.Text = table.concat(Information, "\n")
    end
end

local Connections = {}
local Elapsed = 0

local function SetEnabled(Value)
    Config.Enabled = Value

    for _, Connection in pairs(Connections) do
        Connection:Disconnect()
    end

    table.clear(Connections)
    Clear()

    if not Value then return end

    for _, Character in ipairs(Characters:GetChildren()) do
        Register(Character)
    end

    Connections.Added = Characters.ChildAdded:Connect(function(Character)
        task.wait(0.2)

        if Config.Enabled then
            Register(Character)
        end
    end)

    Connections.Removed = Characters.ChildRemoved:Connect(Remove)

    Connections.Update = RunService.Heartbeat:Connect(function(Delta)
        Elapsed += Delta

        if Elapsed < 0.1 then return end

        Elapsed = 0
        Update()
    end)
end

Visuals:Toggle({
    Title = "ESP - Characters",
    Default = false,
    Callback = SetEnabled,
})

Visuals:Toggle({
    Title = "Show Names",
    Default = true,
    Callback = function(Value)
        Config.ShowName = Value
    end,
})

Visuals:Toggle({
    Title = "Show Health",
    Default = true,
    Callback = function(Value)
        Config.ShowHealth = Value
    end,
})

Visuals:Toggle({
    Title = "Show Distance",
    Default = true,
    Callback = function(Value)
        Config.ShowDistance = Value
    end,
})

Visuals:Toggle({
    Title = "Ignore Invisible",
    Default = true,
    Callback = function(Value)
        Config.IgnoreInvisible = Value
    end,
})

Visuals:Slider({
    Title = "Max Distance",
    Step = 10,
    Value = {
        Min = 50,
        Max = 2000,
        Default = 500,
    },
    Callback = function(Value)
        Config.MaxDistance = Value
    end,
})

Visuals:Slider({
    Title = "Transparency",
    Step = 0.05,
    Value = {
        Min = 0,
        Max = 1,
        Default = 0.65,
    },
    Callback = function(Value)
        Config.FillTransparency = Value
    end,
})

Visuals:Colorpicker({
    Title = "Fill Color",
    Default = Config.FillColor,
    Callback = function(Value)
        Config.FillColor = Value
    end,
})

Visuals:Colorpicker({
    Title = "Outline Color",
    Default = Config.OutlineColor,
    Callback = function(Value)
        Config.OutlineColor = Value
    end,
})

Visuals:Button({
    Title = "Clear ESP",
    Callback = function()
        SetEnabled(false)
    end,
})

Visuals:Select()
