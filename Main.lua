-- 🔥 Aura Return ⚡ v1
-- Base: Nova Return v10
-- Tema: Aurora (Ungu + Cyan)

local player = game:GetService("Players").LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local spawnSlots, activeSlot = {}, 1
local debounce, debounceTime, COOLDOWN = false, 0, 0.8
local isMinimized, guiVisible = false, true
local modeIndex = 1
local modes = {
{name="HARD",  color=Color3.fromRGB(200,70,70),  emoji="🔴", desc="Instan"},
{name="SMART", color=Color3.fromRGB(60,180,100), emoji="🟢", desc="Jalan dulu"},
{name="GHOST", color=Color3.fromRGB(160,80,220), emoji="🟣", desc="Noclip"},
{name="BLINK", color=Color3.fromRGB(220,160,30), emoji="🟡", desc="Step"},
{name="ORBIT", color=Color3.fromRGB(30,190,220), emoji="🔵", desc="Spiral"},
{name="DASH",  color=Color3.fromRGB(255,80,150), emoji="🟥", desc="Sprint ke spawn"},
{name="PHASE", color=Color3.fromRGB(180,60,255), emoji="🌀", desc="Fade teleport"},
}

-- WARNA AURORA
local C_BG      = Color3.fromRGB(8,6,22)
local C_HDR     = Color3.fromRGB(18,10,45)
local C_PANEL   = Color3.fromRGB(22,12,55)
local C_ACCENT1 = Color3.fromRGB(140,60,255)
local C_ACCENT2 = Color3.fromRGB(40,200,230)
local C_TEXT    = Color3.fromRGB(220,200,255)
local C_SUBTEXT = Color3.fromRGB(140,160,210)
local C_BTN     = Color3.fromRGB(70,30,140)
local C_KICK    = Color3.fromRGB(180,30,60)

-- NOCLIP
local noclipConn
local function enableNoclip()
if noclipConn then return end
noclipConn = RunService.Stepped:Connect(function()
local c = player.Character
if not c then return end
for _, p in pairs(c:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide = false end
end
end)
end
local function disableNoclip()
if noclipConn then noclipConn:Disconnect() noclipConn = nil end
local c = player.Character
if not c then return end
for _, p in pairs(c:GetDescendants()) do
if p:IsA("BasePart") then p.CanCollide = true end
end
end

local function alive(c)
if not c then return false end
local h = c:FindFirstChildOfClass("Humanoid")
return h and h.Health > 0
end

local function autoSave(char)
local ok, hrp = pcall(function() return char:WaitForChild("HumanoidRootPart", 5) end)
if not ok or not hrp then return end
task.wait(0.5)
spawnSlots[activeSlot] = hrp.CFrame
end
if player.Character then task.spawn(function() autoSave(player.Character) end) end
player.CharacterAdded:Connect(function(c) task.spawn(function() autoSave(c) end) end)

-- TELEPORT MODES
local function hardTP(hrp, cf)
local d = cf + Vector3.new(0, 4, 0)
for _ = 1, 3 do
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
hrp.CFrame = d
task.wait(0.05)
end
end

local function smartTP(char, cf)
local hrp = char:FindFirstChild("HumanoidRootPart")
local hum = char:FindFirstChildOfClass("Humanoid")
if not hrp or not hum then return end
if (hrp.Position - cf.Position).Magnitude < 30 then hardTP(hrp, cf) return end
hum:MoveTo(cf.Position)
local done = false
local conn
conn = hum.MoveToFinished:Connect(function() done = true conn:Disconnect() end)
local t = tick()
while not done and tick() - t < 3 do task.wait(0.1) end
hardTP(hrp, cf)
end

local function ghostTP(char, cf)
local hrp = char:FindFirstChild("HumanoidRootPart")
if not hrp then return end
enableNoclip()
hardTP(hrp, cf)
task.delay(0.6, disableNoclip)
end

local function blinkTP(char, cf)
local hrp = char:FindFirstChild("HumanoidRootPart")
if not hrp then return end
local s = hrp.CFrame
local d = cf + Vector3.new(0, 4, 0)
for i = 1, 6 do
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = s:Lerp(d, i/6)
task.wait(0.06)
end
end

local function orbitTP(char, cf)
local hrp = char:FindFirstChild("HumanoidRootPart")
if not hrp then return end
local base = cf.Position + Vector3.new(0, 4, 0)
for i = 0, 20 do
local t2 = i/20
local a = t2 * math.pi * 4
local r = 14 * (1 - t2)
local h2 = (1 - t2) * 22
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = CFrame.new(base + Vector3.new(math.cos(a)*r, h2, math.sin(a)*r))
task.wait(0.04)
end
hardTP(hrp, cf)
end

local function dashTP(char, cf)
local hrp = char:FindFirstChild("HumanoidRootPart")
local hum = char:FindFirstChildOfClass("Humanoid")
if not hrp or not hum then return end
local origSpeed = hum.WalkSpeed
hum.WalkSpeed = 120
local s = hrp.CFrame
local d = cf + Vector3.new(0, 4, 0)
for i = 1, 12 do
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = s:Lerp(d, i/12)
task.wait(0.035)
end
hum.WalkSpeed = origSpeed
end

-- MODE BARU: PHASE
local function phaseTP(char, cf)
local hrp = char:FindFirstChild("HumanoidRootPart")
if not hrp then return end
local parts = {}
for _, p in pairs(char:GetDescendants()) do
if p:IsA("BasePart") or p:IsA("Decal") then
parts[p] = p.Transparency
end
end
for i = 1, 8 do
for p, _ in pairs(parts) do
pcall(function() p.Transparency = i/8 end)
end
task.wait(0.04)
end
hardTP(hrp, cf)
task.wait(0.05)
for i = 7, 0, -1 do
for p, orig in pairs(parts) do
pcall(function() p.Transparency = i == 0 and orig or i/8 end)
end
task.wait(0.04)
end
for p, orig in pairs(parts) do
pcall(function() p.Transparency = orig end)
end
end

local function doTP()
if debounce or (tick() - debounceTime) < COOLDOWN then return false end
local slot = spawnSlots[activeSlot]
if not slot then return false end
local char = player.Character
if not alive(char) then return false end
debounce = true
debounceTime = tick()
task.spawn(function()
local m, c = modeIndex, char
if     m == 1 then local h = c:FindFirstChild("HumanoidRootPart") if h then hardTP(h, slot) end
elseif m == 2 then smartTP(c, slot)
elseif m == 3 then ghostTP(c, slot)
elseif m == 4 then blinkTP(c, slot)
elseif m == 5 then orbitTP(c, slot)
elseif m == 6 then dashTP(c, slot)
elseif m == 7 then phaseTP(c, slot)
end
task.wait(COOLDOWN)
debounce = false
end)
return true
end

-- GUI SETUP
pcall(function()
local old = game:GetService("CoreGui"):FindFirstChild("AuraReturnV1")
if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "AuraReturnV1"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true

local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not ok then
gui.Parent = player:WaitForChild("PlayerGui")
end

-- TOAST
local tQ, tB = {}, false
local function toast(msg)
table.insert(tQ, msg)
if tB then return end
tB = true
task.spawn(function()
while #tQ > 0 do
local m = table.remove(tQ, 1)
local l = Instance.new("TextLabel", gui)
l.Size = UDim2.new(0, 290, 0, 36)
l.AnchorPoint = Vector2.new(0.5, 0)
l.Position = UDim2.new(0.5, 0, 0.01, 0)
l.BackgroundColor3 = Color3.fromRGB(14,8,38)
l.BackgroundTransparency = 0.1
l.TextTransparency = 1
l.TextColor3 = C_TEXT
l.TextScaled = true
l.Font = Enum.Font.GothamBold
l.Text = m
l.ZIndex = 20
Instance.new("UICorner", l).CornerRadius = UDim.new(0, 12)
local st = Instance.new("UIStroke", l)
st.Color = C_ACCENT1
st.Transparency = 0.3
TweenService:Create(l, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
{Position=UDim2.new(0.5,0,0.05,0), TextTransparency=0}):Play()
task.wait(2)
TweenService:Create(l, TweenInfo.new(0.18),
{Position=UDim2.new(0.5,0,0.01,0), TextTransparency=1, BackgroundTransparency=1}):Play()
task.wait(0.22)
l:Destroy()
task.wait(0.05)
end
tB = false
end)
end

-- TOGGLE BTN
local togBtn = Instance.new("TextButton", gui)
togBtn.Size = UDim2.new(0, 40, 0, 40)
togBtn.Position = UDim2.new(0, 10, 0, 10)
togBtn.Text = "🔥"
togBtn.BackgroundColor3 = C_HDR
togBtn.TextScaled = true
togBtn.Font = Enum.Font.GothamBold
togBtn.TextColor3 = Color3.new(1,1,1)
togBtn.AutoButtonColor = false
togBtn.ZIndex = 30
Instance.new("UICorner", togBtn).CornerRadius = UDim.new(0, 12)
local tst = Instance.new("UIStroke", togBtn)
tst.Color = C_ACCENT1
tst.Thickness = 2

task.spawn(function()
while gui and gui.Parent do
TweenService:Create(tst, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{Color=C_ACCENT2}):Play()
task.wait(1.4)
if not (gui and gui.Parent) then break end
TweenService:Create(tst, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{Color=C_ACCENT1}):Play()
task.wait(1.4)
end
end)

togBtn.MouseButton1Click:Connect(function()
guiVisible = not guiVisible
frame.Visible = guiVisible
toast(guiVisible and "🔥 Aura Return ditampilkan ⚡" or "🔥 Disembunyikan")
end)

-- FRAME UTAMA
local FW, FH = 305, 405
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, FW, 0, FH)
frame.Position = UDim2.new(0.5, -FW/2, 0.5, -FH/2)
frame.BackgroundColor3 = C_BG
frame.BackgroundTransparency = 0.05
frame.Active = true
frame.Draggable = true
frame.ZIndex = 5
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 18)

-- Border glow aurora
local gs = Instance.new("UIStroke", frame)
gs.Color = C_ACCENT1
gs.Thickness = 2.2
gs.Transparency = 0.1
task.spawn(function()
while gui and gui.Parent do
TweenService:Create(gs, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{Color=C_ACCENT2, Transparency=0.75}):Play()
task.wait(1.4)
if not (gui and gui.Parent) then break end
TweenService:Create(gs, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{Color=C_ACCENT1, Transparency=0.05}):Play()
task.wait(1.4)
end
end)

-- Overlay aurora
local gOv = Instance.new("Frame", frame)
gOv.Size = UDim2.new(1,0,1,0)
gOv.BackgroundColor3 = Color3.fromRGB(100,40,200)
gOv.BackgroundTransparency = 0.93
gOv.ZIndex = 1
Instance.new("UICorner", gOv).CornerRadius = UDim.new(0, 18)

-- HEADER
local hdr = Instance.new("Frame", frame)
hdr.Size = UDim2.new(1, 0, 0, 46)
hdr.BackgroundColor3 = C_HDR
hdr.BackgroundTransparency = 0.12
hdr.ZIndex = 6
Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 18)

-- Garis bawah header animasi
local hLine = Instance.new("Frame", hdr)
hLine.Size = UDim2.new(1, 0, 0, 2)
hLine.Position = UDim2.new(0, 0, 1, -2)
hLine.BackgroundColor3 = C_ACCENT1
hLine.BackgroundTransparency = 0.3
hLine.ZIndex = 7
task.spawn(function()
while gui and gui.Parent do
TweenService:Create(hLine, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{BackgroundColor3=C_ACCENT2}):Play()
task.wait(1.4)
if not (gui and gui.Parent) then break end
TweenService:Create(hLine, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{BackgroundColor3=C_ACCENT1}):Play()
task.wait(1.4)
end
end)

local ttl = Instance.new("TextLabel", hdr)
ttl.Size = UDim2.new(1, -70, 1, 0)
ttl.Position = UDim2.new(0, 12, 0, 0)
ttl.BackgroundTransparency = 1
ttl.Text = "🔥 Aura Return ⚡"
ttl.TextScaled = true
ttl.TextXAlignment = Enum.TextXAlignment.Left
ttl.TextColor3 = C_TEXT
ttl.Font = Enum.Font.GothamBold
ttl.ZIndex = 7

local function hBtn(txt, xOff, bg)
local b = Instance.new("TextButton", hdr)
b.Size = UDim2.new(0, 28, 0, 26)
b.Position = UDim2.new(1, xOff, 0.5, -13)
b.Text = txt
b.BackgroundColor3 = bg
b.TextColor3 = Color3.new(1,1,1)
b.TextScaled = true
b.Font = Enum.Font.GothamBold
b.ZIndex = 8
b.AutoButtonColor = false
Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
return b
end
local minBtn   = hBtn("—", -62, Color3.fromRGB(50,30,100))
local closeBtn = hBtn("✕", -30, Color3.fromRGB(175,45,45))

closeBtn.MouseButton1Click:Connect(function()
TweenService:Create(frame, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.In),
{Size=UDim2.new(0,0,0,0), BackgroundTransparency=1}):Play()
task.wait(0.32)
pcall(function() gui:Destroy() end)
end)

-- STATUS BAR
local sBar = Instance.new("Frame", frame)
sBar.Size = UDim2.new(1, -16, 0, 26)
sBar.Position = UDim2.new(0, 8, 0, 50)
sBar.BackgroundColor3 = C_PANEL
sBar.BackgroundTransparency = 0.25
sBar.ZIndex = 6
Instance.new("UICorner", sBar).CornerRadius = UDim.new(0, 8)
local sSt = Instance.new("UIStroke", sBar)
sSt.Color = C_ACCENT1
sSt.Transparency = 0.5

local sLbl = Instance.new("TextLabel", sBar)
sLbl.Size = UDim2.new(1, 0, 1, 0)
sLbl.BackgroundTransparency = 1
sLbl.TextScaled = true
sLbl.Font = Enum.Font.Gotham
sLbl.TextColor3 = C_TEXT
sLbl.ZIndex = 7

-- TP COUNT
local tpCount = 0
local tpCountLbl = Instance.new("TextLabel", frame)
tpCountLbl.Size = UDim2.new(1, -16, 0, 18)
tpCountLbl.Position = UDim2.new(0, 8, 0, 79)
tpCountLbl.BackgroundTransparency = 1
tpCountLbl.TextScaled = true
tpCountLbl.Font = Enum.Font.Gotham
tpCountLbl.TextXAlignment = Enum.TextXAlignment.Right
tpCountLbl.TextColor3 = C_SUBTEXT
tpCountLbl.ZIndex = 7
tpCountLbl.Text = "0x teleport"

task.spawn(function()
while gui and gui.Parent do
task.wait(0.2)
pcall(function()
local m = modes[modeIndex]
local sok = spawnSlots[activeSlot] ~= nil
sLbl.Text = m.emoji.." "..m.name.."   |   📍 Slot "..activeSlot..(sok and " ●" or " ○")
end)
end
end)

-- BODY
local body = Instance.new("Frame", frame)
body.Size = UDim2.new(1, 0, 1, -100)
body.Position = UDim2.new(0, 0, 0, 100)
body.BackgroundTransparency = 1
body.ZIndex = 5

minBtn.MouseButton1Click:Connect(function()
isMinimized = not isMinimized
if isMinimized then
minBtn.Text = "□"
body.Visible = false
sBar.Visible = false
tpCountLbl.Visible = false
TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Quad),
{Size=UDim2.new(0, FW, 0, 46)}):Play()
else
minBtn.Text = "—"
body.Visible = true
sBar.Visible = true
tpCountLbl.Visible = true
TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Back),
{Size=UDim2.new(0, FW, 0, FH)}):Play()
end
end)

-- BTN FACTORY
local P = 0.07
local W = 1 - P * 2

local function mkBtn(y, h, txt, bg)
local b = Instance.new("TextButton", body)
b.Position = UDim2.new(P, 0, 0, y)
b.Size = UDim2.new(W, 0, 0, h)
b.Text = txt
b.BackgroundColor3 = bg
b.TextColor3 = Color3.new(1,1,1)
b.TextScaled = true
b.Font = Enum.Font.GothamBold
b.AutoButtonColor = false
b.ZIndex = 6
Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
local st = Instance.new("UIStroke", b)
st.Thickness = 1
st.Color = Color3.fromRGB(200,180,255)
st.Transparency = 0.82
local orig = bg
b.MouseEnter:Connect(function()
TweenService:Create(b, TweenInfo.new(0.1),
{BackgroundColor3=orig:Lerp(Color3.new(1,1,1),0.15)}):Play()
end)
b.MouseLeave:Connect(function()
TweenService:Create(b, TweenInfo.new(0.1), {BackgroundColor3=orig}):Play()
end)
return b
end

local function div(y)
local d = Instance.new("Frame", body)
d.Size = UDim2.new(W, 0, 0, 1)
d.Position = UDim2.new(P, 0, 0, y)
d.BackgroundColor3 = C_ACCENT1
d.BackgroundTransparency = 0.55
d.ZIndex = 5
end

-- TELEPORT BTN
local teleBtn = mkBtn(8, 44, "🌀  Teleport ke Spawn", C_BTN)
local coolBar = Instance.new("Frame", teleBtn)
coolBar.Size = UDim2.new(0, 0, 1, 0)
coolBar.BackgroundColor3 = C_ACCENT2
coolBar.BackgroundTransparency = 0.65
coolBar.ZIndex = 7
Instance.new("UICorner", coolBar).CornerRadius = UDim.new(0, 10)

local function startCB()
coolBar.Size = UDim2.new(1, 0, 1, 0)
TweenService:Create(coolBar, TweenInfo.new(COOLDOWN, Enum.EasingStyle.Linear),
{Size=UDim2.new(0,0,1,0)}):Play()
end

-- MODE BTN
local modeBtn = mkBtn(62, 36,
modes[1].emoji.."  "..modes[1].name.."  —  "..modes[1].desc,
modes[1].color)

modeBtn.MouseButton1Click:Connect(function()
modeIndex = (modeIndex % #modes) + 1
local m = modes[modeIndex]
modeBtn.Text = m.emoji.."  "..m.name.."  —  "..m.desc
TweenService:Create(modeBtn, TweenInfo.new(0.18), {BackgroundColor3=m.color}):Play()
toast(m.emoji.." Mode: "..m.name.." — "..m.desc)
end)

div(108)

-- SLOT SECTION
local slotLbl = Instance.new("TextLabel", body)
slotLbl.Size = UDim2.new(W, 0, 0, 20)
slotLbl.Position = UDim2.new(P, 0, 0, 116)
slotLbl.BackgroundTransparency = 1
slotLbl.Text = "📍 Spawn Slots"
slotLbl.TextColor3 = C_ACCENT2
slotLbl.TextScaled = true
slotLbl.TextXAlignment = Enum.TextXAlignment.Left
slotLbl.Font = Enum.Font.GothamBold
slotLbl.ZIndex = 6

local slotRow = Instance.new("Frame", body)
slotRow.Size = UDim2.new(W, 0, 0, 34)
slotRow.Position = UDim2.new(P, 0, 0, 140)
slotRow.BackgroundTransparency = 1
slotRow.ZIndex = 5

local slotBtns = {}
local function refreshSlots()
for i, b in pairs(slotBtns) do
local f = spawnSlots[i] ~= nil
b.Text = (f and "● " or "○ ").."Slot "..i
b.TextColor3 = f and Color3.fromRGB(190,240,200) or Color3.fromRGB(160,160,190)
end
end

for i = 1, 3 do
local sb = Instance.new("TextButton", slotRow)
sb.Size = UDim2.new(0.31, 0, 1, 0)
sb.Position = UDim2.new((i-1)*0.345, 0, 0, 0)
sb.BackgroundColor3 = i==1 and C_ACCENT1 or Color3.fromRGB(30,18,65)
sb.TextColor3 = Color3.new(1,1,1)
sb.TextScaled = true
sb.Font = Enum.Font.GothamBold
sb.AutoButtonColor = false
sb.ZIndex = 6
Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 9)
Instance.new("UIStroke", sb).Color = Color3.fromRGB(160,100,255)
slotBtns[i] = sb
sb.MouseButton1Click:Connect(function()
activeSlot = i
for j, b in pairs(slotBtns) do
TweenService:Create(b, TweenInfo.new(0.14),
{BackgroundColor3=j==i and C_ACCENT1 or Color3.fromRGB(30,18,65)}):Play()
end
toast("📍 Slot "..i..(spawnSlots[i] and " — tersedia" or " — kosong"))
end)
end
refreshSlots()

div(184)

-- SAVE BTN
local saveBtn = mkBtn(192, 34, "💾  Save ke Slot 1", C_PANEL)
saveBtn.MouseButton1Click:Connect(function()
local char = player.Character
if not alive(char) then toast("❌ Karakter mati!") return end
local hrp = char:FindFirstChild("HumanoidRootPart")
if hrp then
spawnSlots[activeSlot] = hrp.CFrame
refreshSlots()
toast("✅ Slot "..activeSlot.." tersimpan!")
end
end)
task.spawn(function()
while gui and gui.Parent do
task.wait(0.25)
pcall(function() saveBtn.Text = "💾  Save ke Slot "..activeSlot end)
end
end)

div(236)

-- CLEAR SLOT BTN
local clearBtn = mkBtn(244, 28, "🗑️  Hapus Slot Aktif", Color3.fromRGB(110,35,35))
clearBtn.MouseButton1Click:Connect(function()
if not spawnSlots[activeSlot] then
toast("⚠️ Slot "..activeSlot.." sudah kosong!") return
end
spawnSlots[activeSlot] = nil
refreshSlots()
toast("🗑️ Slot "..activeSlot.." dihapus!")
end)

div(282)

-- AUTO KICK BTN
local kickBtn = mkBtn(290, 40, "⚡  AUTO KICK", C_KICK)
local kickSt = Instance.new("UIStroke", kickBtn)
kickSt.Color = Color3.fromRGB(255,80,120)
kickSt.Thickness = 1.5
kickSt.Transparency = 0.3

task.spawn(function()
while gui and gui.Parent do
TweenService:Create(kickSt, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{Transparency=0.72}):Play()
task.wait(1)
if not (gui and gui.Parent) then break end
TweenService:Create(kickSt, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
{Transparency=0.08}):Play()
task.wait(1)
end
end)

local kickConfirm = false
local kickTimer

kickBtn.MouseButton1Click:Connect(function()
if not kickConfirm then
kickConfirm = true
kickBtn.Text = "⚠️  Yakin? (klik lagi)"
TweenService:Create(kickBtn, TweenInfo.new(0.15),
{BackgroundColor3=Color3.fromRGB(220,50,80)}):Play()
toast("⚠️ Klik sekali lagi untuk disconnect!")
if kickTimer then task.cancel(kickTimer) end
kickTimer = task.delay(3, function()
kickConfirm = false
pcall(function()
kickBtn.Text = "⚡  AUTO KICK"
TweenService:Create(kickBtn, TweenInfo.new(0.15),
{BackgroundColor3=C_KICK}):Play()
end)
end)
else
kickConfirm = false
if kickTimer then task.cancel(kickTimer) end
kickBtn.Text = "👋 Disconnecting..."
toast("👋 Keluar dari server...")
task.wait(0.6)
local ok2 = pcall(function()
game:GetService("TeleportService"):Teleport(game.PlaceId, player)
end)
if not ok2 then
task.delay(1, function()
pcall(function() player:Kick("🔥 Auto Kick — Aura Return ⚡") end)
end)
end
end
end)

-- TELEPORT CLICK
teleBtn.MouseButton1Click:Connect(function()
if debounce then
toast("⏳ Cooldown...")
return
end

if not alive(player.Character) then   
	toast("❌ Karakter tidak aktif!")   
	return   
end  
  
if not spawnSlots[activeSlot] then  
	toast("⚠️ Slot "..activeSlot.." kosong!")  
	return  
end  
  
local ok = doTP()  
if ok then  
	tpCount += 1  
	tpCountLbl.Text = tpCount.."x teleport"  
	startCB()  
	toast("🌀 Teleport ke Slot "..activeSlot.." berhasil!")  
else  
	toast("❌ Gagal teleport!")  
end

end)

-- RESET NOCLIP SAAT RESPAWN
player.CharacterAdded:Connect(function()
disableNoclip()
end)
