local Games = {
    {
        Name = "Greenville",
        Status = "Active",
        GameIds = { 371263894 },
        PlaceIds = { 891852901 },
        Loader = "https://api.luarmor.net/files/v4/loaders/bf1604de39a901274ded86cedd598b84.lua",
    },
    {
        Name = "Roanoke",
        Status = "Active",
        GameIds = { 850110028 },
        PlaceIds = { 2418863943 },
        Loader = "https://api.luarmor.net/files/v4/loaders/be0b86ee35d307c2ed23e3ec96aecfdb.lua",
    },
    {
        Name = "Mojave Valley",
        Status = "Active",
        GameIds = { 8618660961 },
        PlaceIds = { 94539932414164 },
        Loader = "https://api.luarmor.net/files/v4/loaders/e4316f4ab1a2fc27e7c4c07ae950bc72.lua",
    },
    {
        Name = "Midnight Chasers",
        Status = "Coming Soon",
        GameIds = {},
        PlaceIds = {},
        Loader = "",
    },
}

local KeyUrl = "https://ads.luarmor.net/get_key?for=-nIXRzeCGRuov"
local GlobalEnv = getgenv and getgenv() or _G
local MessageBox = messagebox or messageboxasync
local IconError = 0x10
local IconInfo = 0x40

local function Notify(Text, Flags)
    warn("[Nexus Free] " .. Text)
    if type(MessageBox) == "function" then
        task.spawn(function()
            pcall(MessageBox, Text, "Nexus Free", Flags or IconInfo)
        end)
        return
    end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Nexus Free",
            Text = Text,
            Duration = 12,
        })
    end)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Entry
for _, Supported in ipairs(Games) do
    if table.find(Supported.GameIds, game.GameId) or table.find(Supported.PlaceIds, game.PlaceId) then
        Entry = Supported
        break
    end
end

if not Entry then
    local Names = {}
    for Index, Supported in ipairs(Games) do
        Names[Index] = Supported.Name .. " - " .. Supported.Status
    end
    Notify("This game is not supported yet.\n" .. table.concat(Names, "\n"), IconInfo)
    return
end

if Entry.Status ~= "Active" or Entry.Loader == "" then
    Notify(Entry.Name .. " is coming soon to Nexus Free.", IconInfo)
    return
end

local Key = script_key
if Key == nil then
    Key = GlobalEnv.script_key
end
if type(Key) == "string" then
    Key = string.match(Key, "^%s*(.-)%s*$")
end

if type(Key) ~= "string" or Key == "" or Key == "YOUR_KEY_HERE" then
    local Copy = setclipboard or toclipboard
    local Copied = type(Copy) == "function" and pcall(Copy, KeyUrl)
    local Text = "Get a free key at:\n" .. KeyUrl .. '\nThen set script_key = "YOUR_KEY_HERE" and run the loader again.'
    if Copied then
        Text = Text .. "\nThe key link was copied to your clipboard."
    end
    Notify(Text, IconInfo)
    return
end

if type(loadstring) ~= "function" then
    Notify("This environment does not support loading the Nexus Free script.", IconError)
    return
end

GlobalEnv.script_key = Key
script_key = Key

local Downloaded, Source = pcall(game.HttpGet, game, Entry.Loader)
if not Downloaded or type(Source) ~= "string" or Source == "" then
    Notify("Could not reach the " .. Entry.Name .. " free loader. Try again.", IconError)
    return
end

local Compiled, Chunk = pcall(loadstring, Source)
if not Compiled or type(Chunk) ~= "function" then
    Notify("The " .. Entry.Name .. " free loader could not be loaded. Try again later.", IconError)
    return
end

local Started = pcall(Chunk)
if not Started then
    Notify("The " .. Entry.Name .. " free loader stopped. Check your key and try again.", IconError)
end
