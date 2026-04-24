local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:wait()
local humanoid = char:WaitForChild("Humanoid")
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local ts = game:GetService("TweenService")
local ws = workspace
local cg = game:GetService("CoreGui")
local rep = game:GetService("ReplicatedStorage")
local cam = ws.CurrentCamera
local lighting = game:GetService("Lighting")

-- ============ متغيرات عامة ============
local speedToggled = false
local speed55 = false
local speedSteal = false
local spinbot = false
local autograb = false
local xrayon = false
local antirag = false
local floaton = false
local infjump = false
local dodgeon = false
local hardhiton = false
local autoBat = false
local playerESP = false
local lowgravity = false
local optimizer = false
local unwalk = false
local autoLeft = false
local autoRight = false
local autoPlayLeft = false
local autoPlayRight = false
local autoTpLeft = false
local autoTpRight = false
local lockUI = false
local mobileMode = false

-- متغيرات إضافية
local target = nil
local floatConn = nil
local dodgeConn = nil
local floatSpeed = 56.1
local vertSpeed = 35
local dodgeHeight = 7
local floatHeight = 8
local spinSpeed = 19
local gravityPercent = 70
local normalGrav = ws.Gravity
local lowGravConn = nil
local normalSpeed = 60
local carrySpeed = 30
local stealRadius = 7
local batRadius = 20
local hardHitRadius = 10
local hopPower = 35
local jumpPower = 50

-- متغيرات لـ X-Ray
local xrayOg = {}
local xrayConns = {}
local conns = {}

-- متغيرات لـ ESP
local espConns = {}
local espEnabled = false

-- متغيرات لـ Auto Steal
local AnimalsData = nil
pcall(function()
    AnimalsData = require(rep:WaitForChild("Datas"):WaitForChild("Animals"))
end)
local animalCache = {}
local promptMem = {}
local stealMem = {}
local lastUid = nil
local lastPos = nil
local radius = stealRadius
local stealing = false
local stealProg = 0
local curTarget = nil
local stealStart = 0
local stealConn = nil
local velConn = nil
local grabUI = nil
local progBar = nil
local dotsFolder = nil

-- متغيرات لـ Anti Ragdoll
local anti = {}
local antiMode = nil
local ragConns = {}
local charCache = {}
local lastVel = Vector3.new()

-- متغيرات لـ Bat
local batCD = false
local batRing = nil
local hhRing = nil

-- متغيرات لـ UI
local guiVisible = true
local mainFrame = nil
local speed55Btn, speedStealBtn, spinbotBtn, floatBtn, dodgeBtn, antiRagBtn, xrayBtn, grabBtn, infiniteJumpBtn, autoBatBtn, espBtn, lowGravBtn, optimizerBtn, unwalkBtn, autoLeftBtn, autoRightBtn, autoPlayLeftBtn, autoPlayRightBtn, autoTpLeftBtn, autoTpRightBtn, lockUIBtn, mobileModeBtn, hardHitBtn

-- متغيرات لـ Auto Move
local alEnabled, arEnabled = false, false
local alPhase, arPhase = 1, 1
local alConn, arConn = nil, nil
local aplConn, aprConn = nil, nil
local aplOn, aprOn = false, false
local aplPhase, aprPhase = 1, 1
local isTeleporting = false
local hasRecovered = true

-- إحداثيات التليفورت
local L1 = Vector3.new(-476.48, -6.28, 92.73)
local LEND = Vector3.new(-483.12, -4.95, 94.80)
local LFINAL = Vector3.new(-473.38, -8.40, 22.34)
local R1 = Vector3.new(-476.16, -6.52, 25.62)
local REND = Vector3.new(-483.04, -5.09, 23.14)
local RFINAL = Vector3.new(-476.17, -7.91, 97.91)
local FSPD, RSPD = 59, 30

local TP_A = Vector3.new(-472.60, -7.00, 57.52)
local TP_B1 = Vector3.new(-472.65, -7.00, 95.69)
local TP_B2 = Vector3.new(-471.76, -7.00, 26.22)
local TP_F1 = Vector3.new(-483.59, -5.04, 104.24)
local TP_F2 = Vector3.new(-483.51, -5.10, 18.89)

-- ============ دوال مساعدة ============
local function getHRP()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- ============ السرعة ============
local function updateSpeed()
    rs.Heartbeat:Connect(function()
        local c = player.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        local r = c and c:FindFirstChild("HumanoidRootPart")
        if not h or not r then return end
        
        local carry = false
        local a = h:FindFirstChildOfClass("Animator")
        if a then
            for _, t in pairs(a:GetPlayingAnimationTracks()) do
                if t.Animation and string.find(t.Animation.AnimationId, "71186871415348") then
                    carry = true
                    break
                end
            end
        end
        
        local spd = 0
        if speedToggled then
            spd = normalSpeed
        elseif speedSteal then
            spd = carrySpeed
        elseif speed55 then
            spd = 55
        end
        
        if h.MoveDirection.Magnitude > 0 and spd > 0 then
            r.AssemblyLinearVelocity = Vector3.new(h.MoveDirection.X * spd, r.AssemblyLinearVelocity.Y, h.MoveDirection.Z * spd)
        end
    end)
end

-- تبديل السرعة بـ Q
uis.InputBegan:Connect(function(inp, gameProcessed)
    if gameProcessed then return end
    if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == Enum.KeyCode.Q then
        speedToggled = not speedToggled
    end
end)

-- ============ القفز اللانهائي ============
uis.JumpRequest:Connect(function()
    if infjump and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = player.Character.HumanoidRootPart
        hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, jumpPower, hrp.AssemblyLinearVelocity.Z)
    end
end)

rs.Heartbeat:Connect(function()
    if not infjump then return end
    local hrp = getHRP()
    if hrp and hrp.AssemblyLinearVelocity.Y < -hopPower then
        hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -hopPower, hrp.AssemblyLinearVelocity.Z)
    end
end)

-- ============ SPINBOT ============
local spinBAV = nil
local function killSpin()
    if spinBAV then spinBAV:Destroy(); spinBAV = nil end
    local c = player.Character
    if c then
        local r = c:FindFirstChild("HumanoidRootPart")
        if r then
            for _, v in pairs(r:GetChildren()) do
                if v.Name == "EgoSpinBAV" then v:Destroy() end
            end
        end
    end
end

local function startSpin()
    killSpin()
    local c = player.Character
    if not c then return end
    local root = c:FindFirstChild("HumanoidRootPart")
    if not root then return end
    spinBAV = Instance.new("BodyAngularVelocity")
    spinBAV.Name = "EgoSpinBAV"
    spinBAV.MaxTorque = Vector3.new(0, math.huge, 0)
    spinBAV.AngularVelocity = Vector3.new(0, spinSpeed, 0)
    spinBAV.Parent = root
end

rs.Heartbeat:Connect(function()
    if spinbot and spinBAV and player.Character then
        spinBAV.AngularVelocity = Vector3.new(0, spinSpeed, 0)
    end
end)

-- ============ ANTI RAGDOLL ============
local blocked = {
    [Enum.HumanoidStateType.Ragdoll] = true,
    [Enum.HumanoidStateType.FallingDown] = true,
    [Enum.HumanoidStateType.Physics] = true,
    [Enum.HumanoidStateType.Dead] = true
}

local function cacheChar()
    local c = player.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if not h or not r then return false end
    charCache = {
        char = c,
        hum = h,
        root = r
    }
    return true
end

local function killConns()
    for _, c in pairs(ragConns) do
        pcall(function() c:Disconnect() end)
    end
    ragConns = {}
end

local function isRagdoll()
    if not charCache.hum then return false end
    local s = charCache.hum:GetState()
    if s == Enum.HumanoidStateType.Physics or s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.FallingDown then
        return true
    end
    local et = player:GetAttribute("RagdollEndTime")
    if et then
        local n = ws:GetServerTimeNow()
        if (et - n) > 0 then
            return true
        end
    end
    return false
end

local function removeCons()
    if not charCache.char then return end
    for _, d in pairs(charCache.char:GetDescendants()) do
        if d:IsA("BallSocketConstraint") or (d:IsA("Attachment") and string.find(d.Name, "RagdollAttachment")) then
            pcall(function() d:Destroy() end)
        end
    end
end

local function forceExit()
    if not charCache.hum or not charCache.root then return end
    pcall(function()
        player:SetAttribute("RagdollEndTime", ws:GetServerTimeNow())
    end)
    if charCache.hum.Health > 0 then
        charCache.hum:ChangeState(Enum.HumanoidStateType.Running)
    end
    charCache.root.Anchored = false
    charCache.root.AssemblyLinearVelocity = Vector3.zero
end

local function antiLoop()
    while antiMode == "v1" and charCache.hum do
        task.wait()
        if isRagdoll() then
            removeCons()
            forceExit()
        end
    end
end

local function setupCam()
    if not charCache.hum then return end
    table.insert(ragConns, rs.RenderStepped:Connect(function()
        if antiMode ~= "v1" then return end
        local c = ws.CurrentCamera
        if c and charCache.hum and c.CameraSubject ~= charCache.hum then
            c.CameraSubject = charCache.hum
        end
    end))
end

local function onChar(c)
    task.wait(0.5)
    if not antiMode then return end
    if cacheChar() then
        if antiMode == "v1" then
            setupCam()
            task.spawn(antiLoop)
        end
    end
end

function anti.Enable(m)
    if m ~= "v1" then return end
    if antiMode == m then return end
    anti.Disable()
    if not cacheChar() then return end
    antiMode = m
    table.insert(ragConns, player.CharacterAdded:Connect(onChar))
    setupCam()
    task.spawn(antiLoop)
end

function anti.Disable()
    if not antiMode then return end
    antiMode = nil
    killConns()
    charCache = {}
end

-- ============ FLOAT ============
local function startFloat()
    floaton = true
    if floatConn then floatConn:Disconnect() end
    floatConn = rs.Heartbeat:Connect(function()
        if not floaton then return end
        local c = player.Character
        if not c then return end
        local h = c:FindFirstChild("HumanoidRootPart")
        if not h then return end
        h.AssemblyLinearVelocity = Vector3.new(h.AssemblyLinearVelocity.X, 0, h.AssemblyLinearVelocity.Z)
        h.CFrame = CFrame.new(h.Position.X, h.Position.Y + (floatHeight - h.Position.Y) * 0.1, h.Position.Z)
    end)
end

local function stopFloat()
    floaton = false
    if floatConn then
        floatConn:Disconnect()
        floatConn = nil
    end
end

-- ============ DODGE ============
local function startDodge()
    dodgeon = true
    if dodgeConn then dodgeConn:Disconnect() end
    dodgeConn = rs.Heartbeat:Connect(function()
        if not dodgeon then return end
        local c = player.Character
        if not c then return end
        local h = c:FindFirstChild("HumanoidRootPart")
        if not h then return end
        h.AssemblyLinearVelocity = Vector3.new(h.AssemblyLinearVelocity.X, 0, h.AssemblyLinearVelocity.Z)
        h.CFrame = CFrame.new(h.Position.X, h.Position.Y + (dodgeHeight - h.Position.Y) * 0.1, h.Position.Z)
    end)
end

local function stopDodge()
    dodgeon = false
    if dodgeConn then
        dodgeConn:Disconnect()
        dodgeConn = nil
    end
end

-- ============ LOW GRAVITY ============
local function applyLowGrav()
    if not lowgravity then
        ws.Gravity = normalGrav
        if lowGravConn then lowGravConn:Disconnect(); lowGravConn = nil end
        return
    end
    ws.Gravity = normalGrav * (gravityPercent / 100)
    if lowGravConn then lowGravConn:Disconnect() end
    lowGravConn = rs.Heartbeat:Connect(function()
        if not lowgravity then
            ws.Gravity = normalGrav
            lowGravConn:Disconnect(); lowGravConn = nil; return
        end
        ws.Gravity = normalGrav * (gravityPercent / 100)
        local hrp = getHRP()
        if hrp and hrp.AssemblyLinearVelocity.Y < -hopPower then
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -hopPower, hrp.AssemblyLinearVelocity.Z)
        end
    end)
end

-- ============ UNWALK ============
local unwalkConn = nil
local function enableUnwalk()
    local c = player.Character
    if not c then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local anim = hum:FindFirstChildOfClass("Animator")
    if anim then
        for _, t in pairs(anim:GetPlayingAnimationTracks()) do
            t:Stop(0)
        end
    end
    if unwalkConn then unwalkConn:Disconnect() end
    unwalkConn = rs.Heartbeat:Connect(function()
        if not unwalk then
            unwalkConn:Disconnect(); unwalkConn = nil; return end
        local c = player.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if not h then return end
        local a = h:FindFirstChildOfClass("Animator")
        if a then
            for _, t in pairs(a:GetPlayingAnimationTracks()) do
                t:Stop(0)
            end
        end
    end)
end

local function disableUnwalk()
    if unwalkConn then unwalkConn:Disconnect(); unwalkConn = nil end
end

-- ============ AUTO MOVE LEFT/RIGHT ============
local function stopAutoLeft()
    if alConn then alConn:Disconnect(); alConn = nil end
    alPhase = 1; alEnabled = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end

local function stopAutoRight()
    if arConn then arConn:Disconnect(); arConn = nil end
    arPhase = 1; arEnabled = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end

local function startAutoLeft()
    if alConn then alConn:Disconnect() end; alPhase = 1
    alConn = rs.Heartbeat:Connect(function()
        if not alEnabled then return end
        local h, hum = getHRP(), getHum()
        if not h or not hum then return end
        local target = alPhase == 1 and L1 or LEND
        local d = Vector3.new(target.X - h.Position.X, 0, target.Z - h.Position.Z)
        if d.Magnitude < 1 then
            if alPhase == 1 then alPhase = 2; return
            else
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                stopAutoLeft(); return
            end
        end
        local md = d.Unit
        hum:Move(md, false)
        h.AssemblyLinearVelocity = Vector3.new(md.X * FSPD, h.AssemblyLinearVelocity.Y, md.Z * FSPD)
    end)
end

local function startAutoRight()
    if arConn then arConn:Disconnect() end; arPhase = 1
    arConn = rs.Heartbeat:Connect(function()
        if not arEnabled then return end
        local h, hum = getHRP(), getHum()
        if not h or not hum then return end
        local target = arPhase == 1 and R1 or REND
        local d = Vector3.new(target.X - h.Position.X, 0, target.Z - h.Position.Z)
        if d.Magnitude < 1 then
            if arPhase == 1 then arPhase = 2; return
            else
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                stopAutoRight(); return
            end
        end
        local md = d.Unit
        hum:Move(md, false)
        h.AssemblyLinearVelocity = Vector3.new(md.X * FSPD, h.AssemblyLinearVelocity.Y, md.Z * FSPD)
    end)
end

-- ============ AUTO PLAY ============
local function stopAutoPlayLeft()
    if aplConn then aplConn:Disconnect(); aplConn = nil end
    aplPhase = 1; aplOn = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end

local function stopAutoPlayRight()
    if aprConn then aprConn:Disconnect(); aprConn = nil end
    aprPhase = 1; aprOn = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end

local function startAutoPlayLeft()
    if aplConn then aplConn:Disconnect() end; aplPhase = 1
    aplConn = rs.Heartbeat:Connect(function()
        if not aplOn then return end
        local h, hum = getHRP(), getHum()
        if not h or not hum then return end
        if aplPhase == 1 then
            local d = Vector3.new(L1.X - h.Position.X, 0, L1.Z - h.Position.Z)
            if d.Magnitude < 1 then aplPhase = 2; return end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * FSPD, h.AssemblyLinearVelocity.Y, md.Z * FSPD)
        elseif aplPhase == 2 then
            local d = Vector3.new(LEND.X - h.Position.X, 0, LEND.Z - h.Position.Z)
            if d.Magnitude < 1 then
                aplPhase = 0
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                task.delay(0.1, function() if aplOn then aplPhase = 3 end end)
                return
            end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * FSPD, h.AssemblyLinearVelocity.Y, md.Z * FSPD)
        elseif aplPhase == 0 then return
        elseif aplPhase == 3 then
            local d = Vector3.new(L1.X - h.Position.X, 0, L1.Z - h.Position.Z)
            if d.Magnitude < 1 then aplPhase = 4; return end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * RSPD, h.AssemblyLinearVelocity.Y, md.Z * RSPD)
        elseif aplPhase == 4 then
            local d = Vector3.new(LFINAL.X - h.Position.X, 0, LFINAL.Z - h.Position.Z)
            if d.Magnitude < 1 then
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                stopAutoPlayLeft(); return
            end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * RSPD, h.AssemblyLinearVelocity.Y, md.Z * RSPD)
        end
    end)
end

local function startAutoPlayRight()
    if aprConn then aprConn:Disconnect() end; aprPhase = 1
    aprConn = rs.Heartbeat:Connect(function()
        if not aprOn then return end
        local h, hum = getHRP(), getHum()
        if not h or not hum then return end
        if aprPhase == 1 then
            local d = Vector3.new(R1.X - h.Position.X, 0, R1.Z - h.Position.Z)
            if d.Magnitude < 1 then aprPhase = 2; return end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * FSPD, h.AssemblyLinearVelocity.Y, md.Z * FSPD)
        elseif aprPhase == 2 then
            local d = Vector3.new(REND.X - h.Position.X, 0, REND.Z - h.Position.Z)
            if d.Magnitude < 1 then
                aprPhase = 0
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                task.delay(0.1, function() if aprOn then aprPhase = 3 end end)
                return
            end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * FSPD, h.AssemblyLinearVelocity.Y, md.Z * FSPD)
        elseif aprPhase == 0 then return
        elseif aprPhase == 3 then
            local d = Vector3.new(R1.X - h.Position.X, 0, R1.Z - h.Position.Z)
            if d.Magnitude < 1 then aprPhase = 4; return end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * RSPD, h.AssemblyLinearVelocity.Y, md.Z * RSPD)
        elseif aprPhase == 4 then
            local d = Vector3.new(RFINAL.X - h.Position.X, 0, RFINAL.Z - h.Position.Z)
            if d.Magnitude < 1 then
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                stopAutoPlayRight(); return
            end
            local md = d.Unit
            hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X * RSPD, h.AssemblyLinearVelocity.Y, md.Z * RSPD)
        end
    end)
end

-- ============ TELEPORT (Ragdoll Detect) ============
local function moveTo(pos)
    local c = player.Character
    if not c then return end
    c:PivotTo(CFrame.new(pos))
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
end

local function executeTpSequence(side)
    isTeleporting = true
    hasRecovered = false
    local targetB = side == "Left" and TP_B1 or TP_B2
    local targetFinal = side == "Left" and TP_F1 or TP_F2
    moveTo(TP_A); task.wait(0.12)
    moveTo(targetB); task.wait(0.12)
    moveTo(targetFinal)
    isTeleporting = false
end

rs.Heartbeat:Connect(function()
    local c = player.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local state = hum:GetState()
    local isRag = (state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.FallingDown)
    if not isRag then hasRecovered = true end
    if not isTeleporting and hasRecovered and isRag then
        if autoTpLeft then
            task.spawn(function() executeTpSequence("Left") end)
        elseif autoTpRight then
            task.spawn(function() executeTpSequence("Right") end)
        end
    end
end)

-- ============ BAT ============
local function getBat()
    local c = player.Character
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") and t.Name:lower():find("bat") then return t end
    end
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("bat") then
                t.Parent = c; return t
            end
        end
    end
end

local function hitBat()
    if batCD then return end; batCD = true
    local bat = getBat()
    if bat then
        pcall(function()
            bat:Activate()
            local evt = bat:FindFirstChildWhichIsA("RemoteEvent")
            if evt then evt:FireServer() end
        end)
    end
    task.delay(0.08, function() batCD = false end)
end

local function closestPlayer()
    local c = player.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, math.huge end
    local best, bestD = nil, math.huge
    for _, p in ipairs(game.Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (hrp.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < bestD then bestD = d; best = p end
        end
    end
    return best, bestD
end

local function flyToFront(tHRP)
    local c = player.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local front = tHRP.Position + tHRP.CFrame.LookVector * 1.5
    local dir = Vector3.new(front.X - hrp.Position.X, 0, front.Z - hrp.Position.Z)
    if dir.Magnitude < 0.1 then return end
    hrp.AssemblyLinearVelocity = Vector3.new(dir.Unit.X * 56.5, hrp.AssemblyLinearVelocity.Y, dir.Unit.Z * 56.5)
end

local function showBatRing()
    if batRing and batRing.Parent then return end
    local c = player.Character
    if not c then return end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local r = Instance.new("Part")
    r.Name = "BatRing"
    r.Size = Vector3.new(batRadius * 2, 0.2, batRadius * 2)
    r.Anchored = true; r.CanCollide = false
    r.Material = Enum.Material.Neon
    r.Color = Color3.fromRGB(255, 80, 80)
    r.Transparency = 0.35
    r.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 2.5, hrp.Position.Z)
    r.Parent = ws
    Instance.new("CylinderMesh", r)
    batRing = r
end

local function hideBatRing()
    if batRing then batRing:Destroy(); batRing = nil end
end

rs.Heartbeat:Connect(function()
    if not autoBat then return end
    local c = player.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if batRing and batRing.Parent and hrp then
        batRing.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 2.5, hrp.Position.Z)
        batRing.Size = Vector3.new(batRadius * 2, 0.2, batRadius * 2)
    end
    if not hrp then return end
    local target, dist = closestPlayer()
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        flyToFront(target.Character.HumanoidRootPart)
        if dist <= 5 then hitBat() end
    end
end)

-- ============ HARD HIT ============
local function showHHRing()
    local c = player.Character
    if not c then return end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if hhRing and hhRing.Parent then return end
    local cyl = Instance.new("CylinderHandleAdornment")
    cyl.Name = "HHRing"
    cyl.Adornee = hrp
    cyl.Color3 = Color3.fromRGB(255, 100, 100)
    cyl.AlwaysOnTop = true
    cyl.Transparency = 0
    cyl.Radius = hardHitRadius
    cyl.InnerRadius = hardHitRadius - 0.3
    cyl.Height = 0.15
    cyl.CFrame = CFrame.new(0, -3, 0)
    cyl.Parent = hrp
    hhRing = cyl
end

local function hideHHRing()
    if hhRing then hhRing:Destroy(); hhRing = nil end
end

rs.Heartbeat:Connect(function()
    if not hardhiton then return end
    local c = player.Character
    if not c or not c:FindFirstChild("HumanoidRootPart") then return end
    if not hhRing or not hhRing.Parent then showHHRing() end
    if hhRing then
        hhRing.Radius = hardHitRadius
        hhRing.InnerRadius = hardHitRadius - 0.3
    end
end)

-- ============ X-RAY ============
local function xrayToggle(e)
    xrayon = e
    local function isBase(o)
        if not (o:IsA("BasePart") or o:IsA("MeshPart") or o:IsA("UnionOperation")) then
            return false
        end
        local n = o.Name:lower()
        local p = o.Parent and o.Parent.Name:lower() or ""
        return string.find(n, "base") or string.find(n, "claim") or string.find(p, "base") or string.find(p, "claim")
    end
    if e then
        for _, c in pairs(xrayConns) do
            if c then c:Disconnect() end
        end
        xrayConns = {}
        xrayOg = {}
        for _, o in pairs(ws:GetDescendants()) do
            if isBase(o) then
                xrayOg[o] = o.LocalTransparencyModifier
                o.LocalTransparencyModifier = 0.8
            end
        end
        table.insert(xrayConns, ws.DescendantAdded:Connect(function(o)
            if isBase(o) then
                xrayOg[o] = o.LocalTransparencyModifier
                o.LocalTransparencyModifier = 0.8
            end
        end))
        table.insert(xrayConns, player.CharacterAdded:Connect(function()
            task.wait(0.5)
            for _, o in pairs(ws:GetDescendants()) do
                if isBase(o) then
                    if not xrayOg[o] then
                        xrayOg[o] = o.LocalTransparencyModifier
                    end
                    o.LocalTransparencyModifier = 0.8
                end
            end
        end))
    else
        for o, t in pairs(xrayOg) do
            if o and o.Parent then
                pcall(function() o.LocalTransparencyModifier = t end)
            end
        end
        for _, c in pairs(xrayConns) do
            if c then c:Disconnect() end
        end
        xrayConns = {}
        xrayOg = {}
    end
end

-- ============ OPTIMIZER ============
local function enableOptimizer()
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        lighting.GlobalShadows = false
        lighting.FogEnd = 9e9
        lighting.FogStart = 9e9
        for _, fx in ipairs(lighting:GetChildren()) do
            if fx:IsA("PostEffect") then fx.Enabled = false end
        end
    end)
    pcall(function()
        for _, obj in ipairs(ws:GetDescendants()) do
            pcall(function()
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj: