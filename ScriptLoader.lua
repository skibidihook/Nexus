local FreeForAll = false

local Games = {
    {
        Name = "Greenville",
        GameIds = { 371263894 },
        PlaceIds = { 891852901 },
        Premium = "0b96c0de7e8100d6b4e9eba9ba431e05",
        Free = "bf1604de39a901274ded86cedd598b84",
    },
    {
        Name = "Rensselaer County",
        GameIds = { 1525626450 },
        PlaceIds = { 4637668954 },
        Premium = "4001d0f7e1e434b1190cfd6788b4026d",
    },
    {
        Name = "Bloxburg",
        GameIds = { 88070565 },
        PlaceIds = { 185655149 },
        Premium = "c566b8c472b316c866854f878de42c07",
    },
    {
        Name = "Roanoke",
        GameIds = { 850110028 },
        PlaceIds = { 2418863943 },
        Free = "bf1604de39a901274ded86cedd598b84",
    },
    {
        Name = "Mojave Valley",
        GameIds = { 8618660961 },
        PlaceIds = { 94539932414164 },
        Free = "bf1604de39a901274ded86cedd598b84",
    },
    {
        Name = "Unstable SMP",
        GameIds = { 10793323858 },
        PlaceIds = { 75603789744443 },
        Premium = "1ee066081faaa01d5856010b61547622",
        Detected = true,
    },
    {
        Name = "Sovereign",
        GameIds = { 10784618296 },
        PlaceIds = { 97777940899593 },
        Premium = "6828f2b8da6f7dd1d1fb131584be463e",
    },
}

local FreeKeyUrl = "https://ads.luarmor.net/get_key?for=-nIXRzeCGRuov"
local StoreUrl = "https://store.xnexus.cc/"
local KeyLibraryUrl = "https://sdkapi-public.luarmor.net/library.lua"
local IconError, IconInfo = 0x10, 0x40

local GlobalEnv = getgenv and getgenv() or _G
local MessageBox = messagebox or messageboxasync

local function Notify(Text, Flags)
    warn("[Nexus] " .. Text)
    if type(MessageBox) == "function" then task.spawn(pcall, MessageBox, Text, "Nexus", Flags or IconInfo) end
end

local function NotifyLink(Text, Url)
    local Copy = setclipboard or toclipboard
    local Copied = type(Copy) == "function" and pcall(Copy, Url)
    Notify(Text .. (Copied and "\n\nThe link was copied to your clipboard." or ""), IconInfo)
end

if not game:IsLoaded() then game.Loaded:Wait() end

local Entry
for _, Supported in ipairs(Games) do
    if table.find(Supported.GameIds, game.GameId) or table.find(Supported.PlaceIds, game.PlaceId) then
        Entry = Supported
        break
    end
end

if not Entry then
    local Names = {}
    for Index, Supported in ipairs(Games) do Names[Index] = Supported.Name .. (Supported.Free and "" or " (premium)") end
    Notify("This game is not supported.\nSupported games: " .. table.concat(Names, ", "), IconError)
    return
end

if Entry.Detected then
    Notify(Entry.Name .. " is detected right now, so it's turned off to keep your account safe.\nWe'll post in the Discord when it's back.", IconError)
    return
end

local Key = script_key
if Key == nil then Key = GlobalEnv.script_key end
Key = type(Key) == "string" and string.match(Key, "^%s*(.-)%s*$") or ""
if Key == "" or Key == "YOUR_KEY_HERE" then Key = nil end

local function Load(ScriptId, UseKey)
    GlobalEnv.script_key = UseKey
    script_key = UseKey
    local Downloaded, Source = pcall(function() return game:HttpGet("https://api.luarmor.net/files/v4/loaders/" .. ScriptId .. ".lua") end)
    if not Downloaded or type(Source) ~= "string" or Source == "" then
        Notify("Could not reach the " .. Entry.Name .. " loader, try again.", IconError)
        return
    end
    local Chunk, CompileError = loadstring(Source)
    if not Chunk then
        warn(CompileError)
        Notify("The " .. Entry.Name .. " loader failed to load, try again.", IconError)
        return
    end
    if table.find(Entry.PlaceIds, game.PlaceId) then Notify("Loading " .. Entry.Name .. "...", IconInfo) end
    Chunk()
end

local KeyLibrary

local function CheckKey(ScriptId)
    for Attempt = 1, 2 do
        local Ok, Status = pcall(function()
            KeyLibrary = KeyLibrary or loadstring(game:HttpGet(KeyLibraryUrl))()
            KeyLibrary.script_id = ScriptId
            return KeyLibrary.check_key(Key)
        end)
        local Code = Ok and type(Status) == "table" and Status.code
        if type(Code) == "string" and string.find(Code, "^KEY_") then return Code end
        task.wait(0.5)
    end
    return "UNAVAILABLE"
end

local PremiumCode, FreeCode
if Key and Entry.Premium then
    PremiumCode = CheckKey(Entry.Premium)
    if PremiumCode == "KEY_VALID" then return Load(Entry.Premium, Key) end
end

if FreeForAll and Entry.Premium then return Load(Entry.Premium) end

if Key and Entry.Free then
    FreeCode = CheckKey(Entry.Free)
    if FreeCode == "KEY_VALID" then return Load(Entry.Free, Key) end
end

if FreeForAll then return Load(Entry.Free) end

if not Key then
    if Entry.Free then
        NotifyLink("Get a free key for " .. Entry.Name .. " at:\n" .. FreeKeyUrl .. '\n\nPut script_key = "YOUR_KEY_HERE" above the loader and run it again.' .. (Entry.Premium and "\n\nPremium: " .. StoreUrl or ""), FreeKeyUrl)
    else
        NotifyLink(Entry.Name .. " is a premium script.\nGet a key at: " .. StoreUrl .. '\n\nPut script_key = "YOUR_KEY_HERE" above the loader and run it again.', StoreUrl)
    end
    return
end

local Codes = { PremiumCode or "", FreeCode or "" }
if table.find(Codes, "KEY_HWID_LOCKED") then
    Notify("This key is locked to another device.\nPress Reset HWID on the panel in our Discord, then run the loader again.", IconError)
elseif table.find(Codes, "KEY_BANNED") then
    Notify("This key is blacklisted. Open a ticket in our Discord if you think this is wrong.", IconError)
elseif table.find(Codes, "KEY_EXPIRED") then
    local Url = FreeCode == "KEY_EXPIRED" and FreeKeyUrl or StoreUrl
    NotifyLink("This key has expired. Get a new one at:\n" .. Url, Url)
elseif table.find(Codes, "UNAVAILABLE") then
    Load(PremiumCode == "UNAVAILABLE" and Entry.Premium or Entry.Free, Key)
elseif Entry.Free then
    NotifyLink("This key does not work for " .. Entry.Name .. ".\nGet a free key at:\n" .. FreeKeyUrl, FreeKeyUrl)
else
    NotifyLink("This key does not work for " .. Entry.Name .. ", it needs a premium key.\nGet one at: " .. StoreUrl, StoreUrl)
end
