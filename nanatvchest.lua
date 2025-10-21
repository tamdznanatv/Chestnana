local p = game.Players.LocalPlayer
while task.wait(15) do
    if p.Character then
        p.Character:BreakJoints()
    end
end
local MaxSpeed = 300
local LocalPlayer = game:GetService("Players").LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local Locations = workspace._WorldOrigin.Locations
task.spawn(function()
    while true do
        pcall(function()
            rs.Remotes.CommF_:InvokeServer("SetTeam", "Marines")
        end)
        task.wait()
    end
end)
local function getCharacter()
    if not LocalPlayer.Character then
        LocalPlayer.CharacterAdded:Wait()
    end
    LocalPlayer.Character:WaitForChild("HumanoidRootPart")
    return LocalPlayer.Character
end
local function DistanceFromPlrSort(ObjectList: table)
    local RootPart = getCharacter().LowerTorso
    table.sort(ObjectList, function(ChestA, ChestB)
        local RootPos = RootPart.Position
        local DistanceA = (RootPos - ChestA.Position).Magnitude
        local DistanceB = (RootPos - ChestB.Position).Magnitude
        return DistanceA < DistanceB
    end)
end
local UncheckedChests = {}
local FirstRun = true
local function getChestsSorted()
    if FirstRun then
        FirstRun = false
        for _, Object in pairs(game:GetDescendants()) do
            if Object.Name:find("Chest") and Object.ClassName == "Part" then
                table.insert(UncheckedChests, Object)
            end
        end
    end
    local Chests = {}
    for _, Chest in pairs(UncheckedChests) do
        if Chest:FindFirstChild("TouchInterest") then
            table.insert(Chests, Chest)
        end
    end
    DistanceFromPlrSort(Chests)
    return Chests
end
local function Teleport(Goal: CFrame)
    local RootPart = getCharacter().HumanoidRootPart
    RootPart.CFrame = Goal
end
local function runChestLoop()
    task.spawn(function()
        while LocalPlayer.Character and LocalPlayer.Character.Parent do
            local Chests = getChestsSorted()
            if #Chests > 0 then
                Teleport(Chests[1].CFrame)
            else
            end
            task.wait()
        end
    end)
end
runChestLoop()
LocalPlayer.CharacterAdded:Connect(function()
    getCharacter()
    runChestLoop()
end)
repeat task.wait(2) until game:IsLoaded()
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlaceID = game.PlaceId
local AllIDs = {}
local foundAnything = ""
local actualHour = os.date("!*t").hour
local success = pcall(function()
    AllIDs = HttpService:JSONDecode(readfile("NotSameServers.json"))
end)
if not success then
    table.insert(AllIDs, actualHour)
    writefile("NotSameServers.json", HttpService:JSONEncode(AllIDs))
end
local function ShowBlackScreen()
    local gui = Instance.new("ScreenGui")
    gui.Name = "NaNa_tv_Hub_HopUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = game:GetService("CoreGui")
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1,0,1,0)
    bg.BackgroundColor3 = Color3.new(0,0,0)
    bg.BorderSizePixel = 0
    bg.BackgroundTransparency = 0
    bg.Parent = gui
    local text1 = Instance.new("TextLabel")
    text1.Size = UDim2.new(1,0,0.2,0)
    text1.Position = UDim2.new(0,0,0.35,0)
    text1.BackgroundTransparency = 1
    text1.Text = ""
    text1.TextColor3 = Color3.new(1,1,1)
    text1.Font = Enum.Font.SourceSansBold
    text1.TextScaled = true
    text1.Parent = bg
    local text2 = Instance.new("TextLabel")
    text2.Size = UDim2.new(1,0,0.2,0)
    text2.Position = UDim2.new(0,0,0.5,0)
    text2.BackgroundTransparency = 1
    text2.Text = ""
    text2.TextColor3 = Color3.fromRGB(255, 170, 0)
    text2.Font = Enum.Font.SourceSansBold
    text2.TextScaled = true
    text2.Parent = bg
end
function TPReturner()
    local Site
    if foundAnything == "" then
        Site = HttpService:JSONDecode(game:HttpGet(
            'https://games.roblox.com/v1/games/' .. PlaceID .. '/servers/Public?sortOrder=Asc&limit=100'
        ))
    else
        Site = HttpService:JSONDecode(game:HttpGet(
            'https://games.roblox.com/v1/games/' .. PlaceID .. '/servers/Public?sortOrder=Asc&limit=100&cursor=' .. foundAnything
        ))
    end
    if Site.nextPageCursor and Site.nextPageCursor ~= "null" then
        foundAnything = Site.nextPageCursor
    end
    local num = 0
    for _, v in pairs(Site.data) do
        local ID = tostring(v.id)
        local Possible = true
        if tonumber(v.playing) < tonumber(v.maxPlayers) then
            for _, Existing in pairs(AllIDs) do
                if num ~= 0 then
                    if ID == tostring(Existing) then
                        Possible = false
                    end
                else
                    if tonumber(actualHour) ~= tonumber(Existing) then
                        local delFile = pcall(function()
                            delfile("NotSameServers.json")
                            AllIDs = {}
                            table.insert(AllIDs, actualHour)
                        end)
                    end
                end
                num = num + 1
            end
            if Possible then
                table.insert(AllIDs, ID)
                pcall(function()
                    writefile("NotSameServers.json", HttpService:JSONEncode(AllIDs))
                    ShowBlackScreen()
                    task.wait(3)
                    TeleportService:TeleportToPlaceInstance(PlaceID, ID, LocalPlayer)
                end)
                task.wait(4)
            end
        end
    end
end
function TeleportLoop()
    while task.wait() do
        pcall(function()
            TPReturner()
            if foundAnything ~= "" then
                TPReturner()
            end
        end)
    end
end
task.delay(80, function()
    TeleportLoop()
end)