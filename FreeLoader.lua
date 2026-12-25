local EventPlaces = { 73151268593133, 87749927380334, 108186152496662 }
local Invite = "https://discord.gg/nexusx"
local MessageBox = messagebox or messageboxasync
local Copy = setclipboard or toclipboard

if not table.find(EventPlaces, game.PlaceId) then
    local Text = "Nexus has one new loader for every game, free and premium.\nGet it in the script loader channel: " .. Invite
    if type(Copy) == "function" and pcall(Copy, Invite) then Text = Text .. "\n\nThe invite was copied to your clipboard." end
    warn("[Nexus] " .. Text)
    if type(MessageBox) == "function" then task.spawn(pcall, MessageBox, Text, "Nexus", 0x40) end
end

loadstring(game:HttpGet("https://raw.githubusercontent.com/skibidihook/Nexus/refs/heads/main/ScriptLoader.lua"))()
