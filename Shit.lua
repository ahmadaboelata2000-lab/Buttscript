-- Delta-Compatible Strict Backdoor Checker UI
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

local TargetGui = LocalPlayer:WaitForChild("PlayerGui")

-- Clean up any previous instances to avoid layout overlapping
if TargetGui:FindFirstChild("DeltaBackdoorCheckerGui") then
    TargetGui.DeltaBackdoorCheckerGui:Destroy()
end

local isScanning = false

-- Strict filter tailored only for backdoor remotes and structural entry points
local BACKDOOR_KEYWORDS = {"backdoor", "remote", "execute", "run", "server", "main", "control", "admin", "core"}
local TARGET_CLASSES = {["RemoteEvent"] = true, ["RemoteFunction"] = true}

-- ==========================================
-- 1. BUILD UPGRADED, BIGGER INTERFACE
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaBackdoorCheckerGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = TargetGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 320)
MainFrame.Position = UDim2.new(0.5, -210, 0.3, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Selectable = true
MainFrame.Parent = ScreenGui

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -120, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Backdoor Remote Finder"
Title.TextColor3 = Color3.fromRGB(240, 240, 240)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.Parent = TopBar

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 90, 0, 28)
ToggleBtn.Position = UDim2.new(1, -100, 0, 6)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 75)
ToggleBtn.Text = "START SCAN"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.SourceSansBold
ToggleBtn.TextSize = 13
ToggleBtn.Parent = TopBar

local Board = Instance.new("ScrollingFrame")
Board.Size = UDim2.new(1, -20, 1, -55)
Board.Position = UDim2.new(0, 10, 0, 48)
Board.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
Board.BorderSizePixel = 0
Board.ScrollBarThickness = 6
Board.CanvasSize = UDim2.new(0, 0, 0, 0)
Board.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = Board
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 2)

-- ==========================================
-- 2. UNIVERSAL TOUCH/MOUSE DRAG LOGIC
-- ==========================================
local dragToggle = nil
local dragStart = nil
local startPos = nil

local function updateInput(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragToggle = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragToggle = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragToggle and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateInput(input)
    end
end)

-- ==========================================
-- 3. BOARD OUTPUT UTILITY
-- ==========================================
local function writeToBoard(txt, statusType)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 22)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Code
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = " " .. txt
    
    if statusType == "warning" then
        label.TextColor3 = Color3.fromRGB(255, 100, 100) -- Red for backdoor vulnerabilities
    elseif statusType == "success" then
        label.TextColor3 = Color3.fromRGB(120, 255, 120) -- Green OK
    else
        label.TextColor3 = Color3.fromRGB(200, 200, 200) -- Default grey info
    end
    
    label.Parent = Board
    Board.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 25)
    Board.CanvasPosition = Vector2.new(0, Board.CanvasSize.Y.Offset)
end

-- ==========================================
-- 4. STRICT BACKDOOR SCAN ENGINE
-- ==========================================
local function runDiagnostic()
    writeToBoard("Starting targeted backdoor scanning sequence...", "info")
    local backdoorsFound = 0
    
    -- Network objects are typically exposed in these three shared environments
    local targetContainers = {workspace, game:GetService("ReplicatedStorage"), game:GetService("Players")}
    
    for _, container in ipairs(targetContainers) do
        if not isScanning then break end
        
        local descendants = container:GetDescendants()
        writeToBoard("Searching " .. container.Name .. "...", "info")
        
        for i, obj in ipairs(descendants) do
            -- Keep Delta frame rate stable during big checks
            if i % 150 == 0 then task.wait() end 
            if not isScanning then break end
            
            -- Filter out everything except networking objects
            if TARGET_CLASSES[obj.ClassName] then
                local objNameLower = string.lower(obj.Name)
                local isSuspicious = false
                
                -- Check object name against known backdoor network terminology
                for _, word in ipairs(BACKDOOR_KEYWORDS) do
                    if string.find(objNameLower, word) then
                        isSuspicious = true
                        break
                    end
                end
                
                if isSuspicious then
                    backdoorsFound = backdoorsFound + 1
                    writeToBoard("[!] BACKDOOR RISK: " .. obj:GetFullName(), "warning")
                end
            end
        end
    end
    
    -- Final scan results report
    if isScanning then
        writeToBoard("-----------------------------------------", "info")
        if backdoorsFound > 0 then
            writeToBoard("Scan complete. Found " .. backdoorsFound .. " exposed remote backdoor vectors.", "warning")
        else
            writeToBoard("Scan complete. No obvious remote backdoors detected.", "success")
        end
        
        isScanning = false
        ToggleBtn.Text = "START SCAN"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 75)
    end
end

ToggleBtn.MouseButton1Click:Connect(function()
    if isScanning then
        isScanning = false
        ToggleBtn.Text = "START SCAN"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 75)
        writeToBoard("Scan halted by user.", "warning")
    else
        isScanning = true
        ToggleBtn.Text = "STOP"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
        task.spawn(runDiagnostic)
    end
end)

writeToBoard("Backdoor Finder initialized.", "success")
writeToBoard("Press 'START SCAN' to locate open remote vectors.", "info")
