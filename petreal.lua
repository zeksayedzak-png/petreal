-- Grow a Garden Pet Helper v1.0
-- Legit-looking pet system for Grow a Garden
-- Mobile Friendly

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

-- Game-specific configuration
local GAME_CONFIG = {
    PlaceId = 5214705244,
    GameName = "Grow a Garden",
    PetRemotes = {
        "PurchaseEgg",
        "OpenEgg", 
        "HatchEgg",
        "GetPet",
        "AddPet",
        "EquipPet"
    },
    EggTypes = {
        "Common Egg",
        "Uncommon Egg",
        "Rare Egg",
        "Epic Egg",
        "Legendary Egg",
        "Mythical Egg"
    }
}

-- Check if we're in the right game
if game.PlaceId ~= GAME_CONFIG.PlaceId then
    warn("⚠️ This script is designed for " .. GAME_CONFIG.GameName)
    warn("📌 Current game placeId: " .. game.PlaceId)
    return
end

-- Safe execution wrapper
local function SafeRemoteCall(remoteName, ...)
    local remote = ReplicatedStorage:FindFirstChild(remoteName)
    if remote and remote:IsA("RemoteEvent") then
        local success, result = pcall(function()
            remote:FireServer(...)
            return true
        end)
        return success, result
    end
    return false, "Remote not found"
end

-- Main pet acquisition function
local function AcquirePetLegit(petType, rarity)
    print("\n🎮 Grow a Garden Pet Acquisition")
    print("================================")
    
    -- Step 1: Find purchase/gacha remotes
    for _, remoteName in ipairs(GAME_CONFIG.PetRemotes) do
        local success, result = SafeRemoteCall(remoteName, {
            EggType = petType or "Common Egg",
            Rarity = rarity or "Common",
            Timestamp = os.time(),
            Player = Players.LocalPlayer
        })
        
        if success then
            print("✅ Sent request via: " .. remoteName)
            return true
        end
    end
    
    -- Step 2: Try alternative methods
    print("🔍 Trying alternative methods...")
    
    -- Method A: Direct model creation (looks legit)
    local petModel = Instance.new("Model")
    petModel.Name = "Pet_" .. (petType or "Unknown")
    
    -- Add attributes that look legitimate
    petModel:SetAttribute("IsPet", true)
    petModel:SetAttribute("Owner", Players.LocalPlayer.Name)
    petModel:SetAttribute("Rarity", rarity or "Common")
    petModel:SetAttribute("Acquired", os.date("%Y-%m-%d %H:%M:%S"))
    
    -- Try to parent to workspace (may get filtered)
    petModel.Parent = workspace
    
    wait(0.5)
    
    if petModel.Parent then
        print("✅ Created pet model in workspace")
        -- Parent to player's backpack instead
        local backpack = Players.LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            petModel.Parent = backpack
            print("✅ Moved to player's backpack")
        end
        return true
    else
        print("❌ Pet model was filtered")
        return false
    end
end

-- Simple UI
local function CreateSimpleUI()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    
    -- Remove old UI
    local oldUI = playerGui:FindFirstChild("PetHelperUI")
    if oldUI then oldUI:Destroy() end
    
    -- Create minimal UI
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "PetHelperUI"
    screenGui.DisplayOrder = 100
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.25, 0, 0.3, 0)
    frame.Position = UDim2.new(0.02, 0, 0.35, 0)
    frame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.fromRGB(100, 150, 100)
    
    local title = Instance.new("TextLabel")
    title.Text = "🌱 Garden Helper"
    title.Size = UDim2.new(1, 0, 0.2, 0)
    title.BackgroundColor3 = Color3.fromRGB(70, 100, 70)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.Gotham
    title.Parent = frame
    
    -- Buttons
    local buttons = {
        {"🐣 Common Pet", function() AcquirePetLegit("Common Pet", "Common") end},
        {"🌟 Rare Pet", function() AcquirePetLegit("Rare Pet", "Rare") end},
        {"✨ Mythical Pet", function() AcquirePetLegit("Mythical Pet", "Mythical") end},
        {"📊 Debug Info", function()
            print("\n🔍 Game Info:")
            print("PlaceId: " .. game.PlaceId)
            print("Players: " .. #Players:GetPlayers())
            print("Remotes found:")
            for _, remote in ipairs(GAME_CONFIG.PetRemotes) do
                local found = ReplicatedStorage:FindFirstChild(remote)
                print("  " .. remote .. ": " .. (found and "✅" or "❌"))
            end
        end},
        {"✕ Close", function() screenGui:Destroy() end}
    }
    
    for i, btn in ipairs(buttons) do
        local button = Instance.new("TextButton")
        button.Text = btn[1]
        button.Size = UDim2.new(0.9, 0, 0.15, 0)
        button.Position = UDim2.new(0.05, 0, 0.22 + (i * 0.16), 0)
        button.BackgroundColor3 = Color3.fromRGB(60, 80, 100)
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextScaled = true
        
        button.MouseButton1Click:Connect(btn[2])
        button.Parent = frame
    end
    
    frame.Parent = screenGui
    screenGui.Parent = playerGui
    
    return screenGui
end

-- Initialize
print("\n" .. string.rep("🌻", 40))
print("Grow a Garden Pet Helper v1.0")
print("Mobile Compatible | Legit-Looking")
print(string.rep("🌻", 40))

wait(2)
CreateSimpleUI()

-- Quick functions
_G.GetPet = AcquirePetLegit
_G.Info = function()
    print("\n🌱 Grow a Garden Helper")
    print("Commands:")
    print("_G.GetPet('PetType', 'Rarity')")
    print("_G.Info() - This message")
end

return {
    Version = "1.0",
    Game = GAME_CONFIG.GameName,
    Help = _G.Info
}
