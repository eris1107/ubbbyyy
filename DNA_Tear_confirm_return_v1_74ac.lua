-- DNA by Panda | LOGGER BERLISENSI PRODUKSI v1
-- Isolated test logger. Never use production webhook URLs or production queues.
-- Stop old activities manually first. Never close an old logger with pending jobs.
-- Server-licensed logger test. Connection and sending remain manual and OFF by default.
local licenseGuard={hooks=nil,retained=nil,owner=nil,lastConfirmed=0,retiring=false,paused=false,loggerURL=nil}
local runLicensedHub
local guardValid
function licenseGuard.allowed()
 return not licenseGuard.paused and guardValid and guardValid() or false
end
function licenseGuard.guard(callback)
 return function(...)
  if not licenseGuard.allowed() then return end
  return callback(...)
 end
end
function licenseGuard.authorized() return guardValid and guardValid() or false end
function licenseGuard.retire()
 licenseGuard.paused=true
 local hooks=licenseGuard.hooks
 licenseGuard.hooks=nil
 if not hooks then return end
 licenseGuard.retained=hooks
 licenseGuard.retiring=true
 pcall(hooks.suspend)
 licenseGuard.retiring=false
end

runLicensedHub=function(licenseGuard)
-- DNA by Panda Hub V1. Standalone bundle; no remote code loading.
-- Stop ALL previous DNA/Tear scripts before executing.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return end
if playerGui:FindFirstChild("DNAUnifiedHub") then warn("[DNA HUB] Panel sudah ada."); return end
-- Refuse automatic takeover of an existing logger; preserve its in-memory queue.
if playerGui:FindFirstChild("FishCatchLoggerPanel") or playerGui:FindFirstChild("DNA_TEMPO_S02") or _G.__FishCatchLoggerConnection then
    warn("[DNA HUB] Panel lama masih ada. Selesaikan pengiriman, pastikan Menunggu 0 dan File OK, lalu tutup panel lama secara manual.")
    return
end
local function make(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local dark = Color3.fromRGB(20, 21, 29)
local soft = Color3.fromRGB(34, 33, 47)
local purple = Color3.fromRGB(117, 77, 195)
local white = Color3.fromRGB(236, 232, 246)
local screen = make("ScreenGui", {Name="DNAUnifiedHub", ResetOnSpawn=false, DisplayOrder=100}, playerGui)
local window = make("Frame", {Name="Window", Size=UDim2.fromOffset(620,450), Position=UDim2.fromOffset(16,80), BackgroundColor3=dark, BorderSizePixel=0},screen)
make("UICorner",{CornerRadius=UDim.new(0,12)},window)
local scale = make("UIScale",{Scale=1},window)
local function resize()
    local camera=workspace.CurrentCamera
    if camera then scale.Scale=math.min(0.7,(camera.ViewportSize.X-24)/620,(camera.ViewportSize.Y-24)/450) end
end
resize()
local header=make("TextLabel",{Size=UDim2.new(1,-100,0,45),Position=UDim2.fromOffset(16,0),Text="DNA by Panda  /  Fish It",Font=Enum.Font.GothamBold,TextSize=18,TextColor3=white,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,Active=true},window)
local minimize=make("TextButton",{Text="—",Size=UDim2.fromOffset(34,28),Position=UDim2.new(1,-84,0,9),BackgroundColor3=soft,TextColor3=white,TextSize=20},window)
local close=make("TextButton",{Text="X",Size=UDim2.fromOffset(34,28),Position=UDim2.new(1,-44,0,9),BackgroundColor3=Color3.fromRGB(115,43,62),TextColor3=white},window)
local panda=make("TextButton",{Name="PandaRestoreIcon",Text="🐼",TextSize=30,Size=UDim2.fromOffset(52,52),Position=UDim2.fromOffset(20,100),Visible=false,BackgroundTransparency=1,BorderSizePixel=0,AutoButtonColor=false},screen)
make("UICorner",{CornerRadius=UDim.new(1,0)},panda)
local sidebar=make("Frame",{Size=UDim2.new(0,155,1,-57),Position=UDim2.fromOffset(10,49),BackgroundColor3=soft,BorderSizePixel=0},window)
make("UICorner",{CornerRadius=UDim.new(0,8)},sidebar)
local content=make("Frame",{Size=UDim2.fromOffset(430,380),Position=UDim2.fromOffset(178,55),BackgroundTransparency=1},window)
local pages={}
for _,name in ipairs({"Utama","Logger DNA","Ranking Speed","Auto Perfection","Auto Klik","Tear Scan","Teleport Area","Iki Iwak","Radar","Tambang","Spectator","Log"}) do
    pages[name]=make("Frame",{Name=name,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false},content)
end
local hub={screen=screen,alive=true,values={},tearLoaded=false}
local lampOff=Color3.fromRGB(100,100,110)
local pandaLamp=make("Frame",{Name="TearStatus",Size=UDim2.fromOffset(13,13),Position=UDim2.new(1,-15,0,2),BackgroundColor3=lampOff,BorderSizePixel=0,ZIndex=5},panda)
make("UICorner",{CornerRadius=UDim.new(1,0)},pandaLamp)
pandaLamp.Visible=true -- Status follows the panda restore icon when minimized.
make("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1.5},pandaLamp)
local headerLamp=make("Frame",{Name="TearStatus",Size=UDim2.fromOffset(12,12),Position=UDim2.new(1,-108,0,17),BackgroundColor3=lampOff,BorderSizePixel=0},window)
make("UICorner",{CornerRadius=UDim.new(1,0)},headerLamp)
hub.setTearLamp=function(color)
    if not hub.alive then return end
    pandaLamp.BackgroundColor3=color or lampOff
    headerLamp.BackgroundColor3=color or lampOff
end
local messages={}
local logLabel=make("TextLabel",{Size=UDim2.new(1,-12,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text="",TextColor3=white,TextSize=12,Font=Enum.Font.Code,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},nil)
local logScroll=make("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundColor3=soft,BorderSizePixel=0,ScrollBarThickness=5,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},pages.Log)
logLabel.Parent=logScroll
hub.log=function(category,text)
    if not hub.alive then return end
    table.insert(messages, string.format("[%s] %s",category,tostring(text)))
    if #messages>100 then table.remove(messages,1) end
    logLabel.Text=table.concat(messages,"\n\n")
end
local buttons={}
local function show(name)
    for key,page in pairs(pages) do page.Visible=key==name end
    for key,button in pairs(buttons) do button.BackgroundColor3=key==name and purple or soft end
end
for index,name in ipairs({"Utama","Logger DNA","Ranking Speed","Auto Perfection","Auto Klik","Tear Scan","Teleport Area","Iki Iwak","Radar","Tambang","Spectator","Log"}) do
    local destination=name
    local button=make("TextButton",{Size=UDim2.new(1,-12,0,24),Position=UDim2.fromOffset(6,8+(index-1)*26),Text=name,TextSize=13,Font=Enum.Font.Gotham,TextColor3=white,BackgroundColor3=soft,BorderSizePixel=0},sidebar)
    make("UICorner",{CornerRadius=UDim.new(0,6)},button)
    buttons[name]=button
    button.Activated:Connect(licenseGuard.guard(function() show(destination) end))
end
local stopAll=make("TextButton",{Size=UDim2.new(1,-12,0,36),Position=UDim2.new(0,6,1,-44),Text="STOP SEMUA",TextSize=13,BackgroundColor3=Color3.fromRGB(133,42,66),TextColor3=white},sidebar)
local function stopModules()
 for _,name in ipairs({"stopLogger","stopWeather","stopSpeed","stopToast","stopClick","stopFishing","stopTear","stopRadar","stopMiningVisual","stopSpectator","stopMiningNotification"}) do
  if type(hub[name])=="function" then pcall(hub[name]) end
 end
 hub.log("HUB","STOP semua diminta. Tunggu proses berhenti sebelum mulai lagi.")
end
stopAll.Activated:Connect(licenseGuard.guard(stopModules))
-- UI-only: keep panda visible in both states; dragging does not toggle panel.
panda.Visible=true
panda.Active=true
local dragConnections={}
local drag=nil
local suppressUntil=0
minimize.Activated:Connect(licenseGuard.guard(function() window.Visible=false end))
-- Read press/release directly: native drag can consume TextButton.Activated.
local pandaPress=nil
table.insert(dragConnections,panda.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        pandaPress={input=input,start=input.Position,icon=panda.AbsolutePosition,moved=false}
    end
end))
table.insert(dragConnections,UIS.InputChanged:Connect(function(input)
    local p=pandaPress
    if not p then return end
    if p.input.UserInputType==Enum.UserInputType.Touch then
        if input~=p.input then return end
    elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
    if (input.Position-p.start).Magnitude>6 or (panda.AbsolutePosition-p.icon).Magnitude>6 then p.moved=true end
end))
table.insert(dragConnections,UIS.InputEnded:Connect(function(input)
    local p=pandaPress
    if not p then return end
    if input~=p.input and not (p.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1) then return end
    pandaPress=nil
    if not p.moved and (panda.AbsolutePosition-p.icon).Magnitude<=6 then
        window.Visible=not window.Visible
    end
end))
table.insert(dragConnections,UIS.WindowFocusReleased:Connect(function() pandaPress=nil end))
print("[PANDA21] Direct click/release handler installed")
local function attachDrag(handle,target)
    table.insert(dragConnections,handle.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            drag={input=input,target=target,start=input.Position,origin=target.Position,moved=false}
        end
    end))
end
attachDrag(header,window)
-- Native UI drag, independent of mouse movement listeners.
panda.ZIndex=100
local nativeDragOK,nativeDragError=pcall(function()
    local detector=Instance.new("UIDragDetector")
    detector.Name="PandaNativeDrag20"
    detector.Parent=panda
    local startPosition=nil
    table.insert(dragConnections,detector.DragStart:Connect(function()
        startPosition=panda.Position
    end))
    table.insert(dragConnections,detector.DragContinue:Connect(function()
        if startPosition and panda.Position~=startPosition then
            suppressUntil=os.clock()+0.4
        end
    end))
    table.insert(dragConnections,detector.DragEnd:Connect(function()
        if startPosition and panda.Position~=startPosition then
            suppressUntil=os.clock()+0.4
        end
        startPosition=nil
    end))
end)
if not nativeDragOK then
    warn("[PANDA20] Native drag unavailable: "..tostring(nativeDragError))
    attachDrag(panda,panda)
else
    print("[PANDA20] Native UI drag installed")
end
table.insert(dragConnections,UIS.InputChanged:Connect(function(input)
    local d=drag
    if not d then return end
    if d.input.UserInputType==Enum.UserInputType.Touch then
        if input~=d.input then return end
    elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
    local delta=input.Position-d.start
    if not d.moved and delta.Magnitude<6 then return end
    d.moved=true
    if d.target==panda then suppressUntil=os.clock()+0.35 end
    local p=d.origin
    d.target.Position=UDim2.new(p.X.Scale,p.X.Offset+delta.X,p.Y.Scale,p.Y.Offset+delta.Y)
end))
table.insert(dragConnections,UIS.InputEnded:Connect(function(input)
    local d=drag
    if not d then return end
    if input==d.input or (d.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1) then
        if d.moved and d.target==panda then suppressUntil=os.clock()+0.35 end
        drag=nil
    end
end))
table.insert(dragConnections,UIS.WindowFocusReleased:Connect(function()
    if drag and drag.moved and drag.target==panda then suppressUntil=os.clock()+0.35 end
    drag=nil
end))
close.Activated:Connect(licenseGuard.guard(function()
    if hub.canCloseLogger then
        local ok,reason=hub.canCloseLogger()
        if not ok then hub.log("LOGGER",reason); warn(reason); return end
    end
    stopModules(); hub.alive=false
    for _,connection in ipairs(dragConnections) do connection:Disconnect() end
    screen:Destroy()
end))
local function label(parent,text,y,height)
    return make("TextLabel",{Position=UDim2.fromOffset(8,y),Size=UDim2.new(1,-16,0,height),BackgroundTransparency=1,Text=text,TextColor3=white,TextSize=14,TextWrapped=true,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top},parent)
end
-- DNA Spectator standalone v1
-- Camera/UI only. No logger, license, remote calls or gameplay input.
-- Runtime in Fish It has not been verified.
do
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local me = Players.LocalPlayer
local gui = pages.Spectator
local function make(kind, properties, parent)
    local object = Instance.new(kind)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end
local panel = make("Frame", {Size=UDim2.new(1,-16,0,240), Position=UDim2.fromOffset(8,8), BackgroundColor3=Color3.fromRGB(24,24,34)}, gui)
make("UICorner", {CornerRadius=UDim.new(0,10)}, panel)
local function label(text, x, y, w, h)
    return make("TextLabel", {Text=text, Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h), BackgroundTransparency=1, TextColor3=Color3.new(1,1,1), TextSize=15, TextWrapped=true}, panel)
end
local function button(text, x, y, w, callback)
    local b = make("TextButton", {Text=text, Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,30), BackgroundColor3=Color3.fromRGB(100,65,165), TextColor3=Color3.new(1,1,1), TextSize=15}, panel)
    make("UICorner", {CornerRadius=UDim.new(0,6)}, b)
    b.Activated:Connect(licenseGuard.guard(callback))
    return b
end
label("DNA · SPECTATOR",10,6,240,28)
local nameLabel = label("Spectator OFF",10,78,280,42)
local enabled = false
local selected = nil
local distance = 16
local saved = nil
local toggle
local targetConnection
local connections = {}
local function candidates()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= me then table.insert(list,p) end
    end
    table.sort(list,function(a,b) return a.UserId < b.UserId end)
    return list
end
local function restore()
    local camera = workspace.CurrentCamera
    if saved then
        me.CameraMinZoomDistance = 0.5
        me.CameraMaxZoomDistance = saved.max
        me.CameraMinZoomDistance = saved.min
        me.CameraMode = saved.mode
        if camera then
            camera.CameraType = saved.kind
            local own = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
            camera.CameraSubject = own or saved.subject
        end
        saved = nil
    end
end
local function zoom()
    me.CameraMinZoomDistance = 0.5
    me.CameraMaxZoomDistance = distance
    me.CameraMinZoomDistance = distance
end
local function follow()
    if not enabled then return end
    local camera = workspace.CurrentCamera
    local humanoid = selected and selected.Character and selected.Character:FindFirstChildOfClass("Humanoid")
    if selected then
        nameLabel.Text = selected.DisplayName .. " (@" .. selected.Name .. ")" .. (humanoid and "" or " · karakter belum tersedia")
    else
        nameLabel.Text = "Belum ada pemain lain"
    end
    if camera and humanoid then
        me.CameraMode = Enum.CameraMode.Classic
        camera.CameraType = Enum.CameraType.Custom
        camera.CameraSubject = humanoid
        zoom()
    elseif camera then
        local own = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
        if own then camera.CameraSubject = own end
    end
end
local function selectPlayer(p)
    if targetConnection then targetConnection:Disconnect(); targetConnection=nil end
    selected = p
    if p then
        targetConnection = p.CharacterAdded:Connect(function(character)
            character:WaitForChild("Humanoid",10)
            if enabled and selected == p then follow() end
        end)
    end
    follow()
end
local function step(direction)
    if not enabled then return end
    local list = candidates()
    if #list == 0 then selectPlayer(nil); return end
    local index = table.find(list,selected)
    if not index then selectPlayer(list[1]); return end
    selectPlayer(list[((index-1+direction) % #list)+1])
end
local function stop()
    enabled = false
    if targetConnection then targetConnection:Disconnect(); targetConnection=nil end
    selected = nil
    restore()
    toggle.Text = "OFF"
    nameLabel.Text = "Spectator OFF"
end
toggle = button("OFF",100,42,100,function()
    if enabled then stop(); return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    saved = {min=me.CameraMinZoomDistance,max=me.CameraMaxZoomDistance,mode=me.CameraMode,kind=camera.CameraType,subject=camera.CameraSubject}
    enabled = true
    toggle.Text = "ON"
    selectPlayer(candidates()[1])
end)
button("Back (B)",12,84,90,function() step(-1) end)
button("Next (N)",292,84,90,function() step(1) end)
nameLabel.Position = UDim2.fromOffset(108,78)
nameLabel.Size = UDim2.fromOffset(178,42)
button("Zoom +",32,133,110,function() if enabled then distance=math.max(2,distance-4); zoom() end end)
button("Zoom -",158,133,110,function() if enabled then distance=math.min(100,distance+4); zoom() end end)
local function cleanup()
    stop()
    for _, c in ipairs(connections) do c:Disconnect() end
end
hub.stopSpectator = stop
table.insert(connections,UIS.InputBegan:Connect(function(input, processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if not enabled or not licenseGuard.allowed() then return end
    if input.KeyCode == Enum.KeyCode.N then
        step(1)
    elseif input.KeyCode == Enum.KeyCode.B then
        step(-1)
    end
end))
label("N: Next | B: Back\nScroll atas: zoom in | bawah: zoom out",10,178,280,42)
table.insert(connections,UIS.InputChanged:Connect(function(input)
    if not enabled or not licenseGuard.allowed() then return end
    if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
    if UIS:GetFocusedTextBox() then return end
    distance = math.clamp(distance - input.Position.Z * 4,2,100)
    zoom()
end))
table.insert(connections,Players.PlayerRemoving:Connect(function(p)
    if enabled and selected == p then
        local nextPlayer
        for _, candidate in ipairs(candidates()) do if candidate ~= p then nextPlayer=candidate; break end end
        selectPlayer(nextPlayer)
    end
end))
table.insert(connections,Players.PlayerAdded:Connect(function()
    if enabled and not selected then selectPlayer(candidates()[1]) end
end))
table.insert(connections,workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(follow))
table.insert(connections,me.CharacterAdded:Connect(function(character)
    character:WaitForChild("Humanoid",10)
    if enabled then follow() end
end))
screen.Destroying:Connect(cleanup)
end

label(pages.Utama,"DNA by Panda | Hub V1",8,30)
label(pages.Utama,"Auto Perfection\nCharge ambang 0.999, auto reel, delay 0–10 detik, jeda cutscene berbasis kamera. Tetap menggunakan input mouse PC.",48,90)
label(pages.Utama,"Auto Anomaly\nAUTO awalnya OFF. Saat ON: jeda aktivitas, simpan posisi, cari Tear, Inspect sesuai durasi prompt, konfirmasi Found milikmu, lalu pulang.",145,100)
label(pages.Utama,"Auto Anomaly menjeda mancing/Auto Klik saat bertugas. STOP membatalkan tanpa teleport/resume terlambat; PULANG MANUAL tersedia. Minimize tidak menghentikan proses. X menutup hub. Tampilan sentuh tidak menjamin auto-fishing HP bekerja.",255,100)

-- Radar position reminder integrated as an optional module; original logger logic unchanged.
local function startRadarReminder()
-- Remembers positions observed from native green RadarHighlight only.
-- Historical markers, not proof of current safety. No clicks, remotes or teleport.
local player=game:GetService("Players").LocalPlayer
local gui=player:WaitForChild("PlayerGui")
if gui:FindFirstChild("DNARadarPositionMemory") then hub.log("RADAR","Panel radar sudah terbuka. Tutup versi terpisah jika ingin memakai radar gabungan.");return end
local screen=Instance.new("ScreenGui");screen.Name="DNARadarPositionMemory";screen.ResetOnSpawn=false;screen.DisplayOrder=1000;screen.IgnoreGuiInset=true
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(305,160);panel.Position=UDim2.fromOffset(8,210);panel.BackgroundColor3=Color3.fromRGB(22,22,30);panel.Parent=pages.Radar
local info=Instance.new("TextLabel");info.Size=UDim2.new(1,-45,0,80);info.Position=UDim2.fromOffset(5,3);info.TextWrapped=true;info.TextSize=12;info.BackgroundTransparency=1;info.TextColor3=Color3.new(1,1,1);info.Parent=panel
local function button(text,x,y,w)
 local b=Instance.new("TextButton");b.Size=UDim2.fromOffset(w,30);b.Position=UDim2.fromOffset(x,y);b.Text=text;b.Parent=panel;return b
end
-- Embedded controls follow the main hub visibility.
local clear=button("HAPUS SEMUA",5,86,145)
local close=button("HENTIKAN",155,86,145)
local toggle=button("PENANDA: ON",5,123,295)
-- No separate restore button.
local records={};local alive,visible=true,true;local epoch=0
local function wipe()
 epoch=epoch+1
 for _,r in ipairs(records) do r.label:Destroy() end
 records={}
end
local function near(c,r,g,b) return math.abs(c.R-r)<.025 and math.abs(c.G-g)<.025 and math.abs(c.B-b)<.025 end
local function record(h)
 local root=workspace:FindFirstChild("HighwindMinesLocal")
 if not root or not h.Parent or not h:IsDescendantOf(root) or h.Name~="RadarHighlight" or not h.Enabled then return false end
 if not near(h.FillColor,.165,.886,.463) or not near(h.OutlineColor,.549,1,.686) then return false end
 local target=h.Adornee or h.Parent
 if not target or not target:IsDescendantOf(root) then return false end
 local pos
 if target:IsA("Model") then pos=target:GetPivot().Position elseif target:IsA("BasePart") then pos=target.Position end
 if not pos then return false end
 for _,r in ipairs(records) do
  if r.name==target.Name and (r.position-pos).Magnitude<2 then r.at=os.clock();return true end
 end
 if #records>=100 then return true end
 local label=Instance.new("TextLabel");label.AnchorPoint=Vector2.new(.5,1);label.Size=UDim2.fromOffset(190,48);label.TextSize=12;label.TextWrapped=true;label.BackgroundColor3=Color3.fromRGB(15,35,25);label.BackgroundTransparency=.15;label.TextColor3=Color3.fromRGB(160,255,180);label.Active=false;label.Visible=false;label.Parent=screen
 table.insert(records,{name=target.Name,position=pos,at=os.clock(),label=label})
 print("[RADAR POSITION MEMORY] Hasil scan hijau "..target.Name.." posisi="..tostring(pos)..". Posisi historis, bukan jaminan aman.")
 return true
end
local link=workspace.DescendantAdded:Connect(function(o)
 if not o:IsA("Highlight") then return end
 local version=epoch
 task.spawn(function()
  for _=1,6 do
   if not alive or not licenseGuard.allowed() or not hub.alive or version~=epoch or not o.Parent then break end
   local ok,done=pcall(record,o);if ok and done then break end
   task.wait(.1)
  end
 end)
end)
-- Navigation is handled by the hub sidebar.
clear.Activated:Connect(wipe)
toggle.Activated:Connect(function() visible=not visible;toggle.Text=visible and "PENANDA: ON" or "PENANDA: OFF" end)
local render
local function stopRadar()
 if not alive then return end
 alive=false;link:Disconnect();if render then render:Disconnect() end;wipe();panel:Destroy();screen:Destroy()
 hub.stopRadar=nil
end
hub.stopRadar=stopRadar
close.Activated:Connect(stopRadar)
screen.Parent=gui
render=game:GetService("RunService").RenderStepped:Connect(function()
 if not hub.alive or not licenseGuard.allowed() then stopRadar();return end
 local camera=workspace.CurrentCamera
 info.Text="PENGINGAT POSISI | "..#records.." catatan\nScan radar MANUAL setelah script dibuka. Tanpa kedaluwarsa. Hapus saat pindah server/ronde atau bola berubah."
 for _,r in ipairs(records) do
  local show=false
  if camera and visible then
   local point,onScreen=camera:WorldToViewportPoint(r.position+Vector3.new(0,4,0))
   if onScreen then
    r.label.Position=UDim2.fromOffset(point.X,point.Y)
    local distance=(camera.CFrame.Position-r.position).Magnitude
    r.label.Text="◇ "..r.name.."\n"..math.floor(os.clock()-r.at).." dtk lalu | "..math.floor(distance).." stud\nPOSISI LAMA, BUKAN JAMINAN AMAN"
    show=true
   end
  end
  r.label.Visible=show
 end
end)

end
label(pages.Radar,"PENGINGAT RADAR",8,30)
label(pages.Radar,"Scan radar tetap manual. Posisi lama bukan jaminan aman. Notifikasi Mining Game menyimpan jumlah batu awal sampai panel bola ditutup.",48,58)
-- Mining reminder: observes UI text only; no synthetic input or remotes.
do
local enabled=false
local playerGui=player:WaitForChild('PlayerGui')
local miningCount=nil
local miningOpen=false
local elapsed=0
local links={}
local function openMining()
 local g=playerGui:FindFirstChild('MiningGame')
 local m=g and g:FindFirstChild('MainFrame')
 if not m or not m:IsA('GuiObject') then return nil end
 local a=m
 while a and a~=playerGui do
  if a:IsA('GuiObject') and not a.Visible then return nil end
  if a:IsA('ScreenGui') and not a.Enabled then return nil end
  a=a.Parent
 end
 return m
end
local reminder=make('TextLabel',{Name='DNAMiningCountReminder',AnchorPoint=Vector2.new(0,0),Size=UDim2.fromOffset(180,52),Position=UDim2.new(1,-190,.45,0),BackgroundColor3=soft,BackgroundTransparency=.1,TextColor3=white,TextSize=14,TextWrapped=true,Visible=false,Active=false,ZIndex=15},screen)
make('UICorner',{CornerRadius=UDim.new(0,8)},reminder)
local control=make('TextButton',{Name='MiningNotificationToggle',Text='Notifikasi Mining Game: OFF',Position=UDim2.fromOffset(8,112),Size=UDim2.fromOffset(414,36),BackgroundColor3=soft,TextColor3=white,TextSize=13},pages.Radar)
local function isVisible(o)
 local a=o
 while a and a~=playerGui do
  if a:IsA('GuiObject') and not a.Visible then return false end
  if a:IsA('ScreenGui') and not a.Enabled then return false end
  a=a.Parent
 end
 return a==playerGui
end
local function observe(o)
 if not enabled or not licenseGuard.allowed() then return end
 if not (o:IsA('TextLabel') or o:IsA('TextButton') or o:IsA('TextBox')) then return end
 if o:IsDescendantOf(screen) or not isVisible(o) then return end
 local s=o.Text:lower()
 local count=s:match('(%d+)%s+items?%s+detected%s+in%s+the%s+wall')
 if count then
  local n=tonumber(count)
  if n and n>0 and n<100 then miningCount=n end
 end
end
local function disconnectObservers()
 for _,c in ipairs(links) do c:Disconnect() end
 links={}
end
local function stopNotification()
 enabled=false;disconnectObservers();miningCount=nil;miningOpen=false
 reminder.Visible=false
 control.Text='Notifikasi Mining Game: OFF'
 control.BackgroundColor3=soft
end
local function watch(o)
 if o:IsA('TextLabel') or o:IsA('TextButton') or o:IsA('TextBox') then
  if o:IsDescendantOf(screen) then return end
  table.insert(links,o:GetPropertyChangedSignal('Text'):Connect(function() observe(o) end))
  observe(o)
 end
end
local function startNotification()
 enabled=true;miningCount=nil;miningOpen=openMining()~=nil
 control.Text='Notifikasi Mining Game: ON';control.BackgroundColor3=purple
 table.insert(links,playerGui.DescendantAdded:Connect(watch))
 for _,o in ipairs(playerGui:GetDescendants()) do watch(o) end
 table.insert(links,game:GetService('RunService').Heartbeat:Connect(function(dt)
  elapsed=elapsed+dt;if elapsed<.2 then return end;elapsed=0
  if not hub.alive or not licenseGuard.allowed() then stopNotification();return end
  local m=openMining()
  local opened=m~=nil
  if miningOpen and not opened then miningCount=nil end
  miningOpen=opened
  reminder.Visible=opened and enabled
  if not opened then return end
  reminder.Text=miningCount and ('Jumlah batu awal: '..miningCount) or 'Jumlah batu: belum terbaca'
  local camera=workspace.CurrentCamera
  if camera then
   local viewport=camera.ViewportSize
   local inset=game:GetService('GuiService'):GetGuiInset()
   local topOffset=screen.IgnoreGuiInset and 0 or inset.Y
   local origin=m.AbsolutePosition
   local size=m.AbsoluteSize
   -- Prefer right of the entire visible mining panel, clamped to viewport.
   local x=math.max(8,math.min(viewport.X-188,origin.X+size.X+12))
   local y=math.max(8,math.min(viewport.Y-topOffset-60,origin.Y+size.Y*.45))
   reminder.Position=UDim2.fromOffset(x,y)
  end
 end))
end
control.Activated:Connect(licenseGuard.guard(function()
 if enabled then stopNotification() else startNotification() end
end))
hub.stopMiningNotification=stopNotification
screen.Destroying:Connect(function() disconnectObservers() end)
end

local radarLauncher=make("TextButton",{Text="AKTIFKAN PENGINGAT RADAR",Position=UDim2.fromOffset(8,160),Size=UDim2.fromOffset(414,36),BackgroundColor3=purple,TextColor3=white,TextSize=12},pages.Radar)
radarLauncher.Activated:Connect(licenseGuard.guard(function()
 if hub.stopRadar then hub.log("RADAR","Radar sudah berjalan. Kontrol ada di menu Radar.");return end
 local ok,err=pcall(startRadarReminder)
 if not ok then
  if hub.stopRadar then pcall(hub.stopRadar) end
  hub.log("RADAR ERROR",tostring(err))
 end
end))

-- Optional local mining visual module; licensing and logger behavior retained.
local function startMiningVisual()
-- Local visual test only. No clicks, remotes, reward changes or mining automation.
-- Only ImageTransparency on observed Rock / Cracked1 / Cracked2 under CellContainer cells.
local gui=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
if gui:FindFirstChild("DNAMiningCoverTest") then warn("Panel tes sudah terbuka.");return end
local screen=Instance.new("Frame");screen.Name="DNAMiningCoverTest";screen.Size=UDim2.fromScale(1,1);screen.BackgroundTransparency=1
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(300,145);panel.Position=UDim2.fromOffset(8,215);panel.BackgroundColor3=Color3.fromRGB(22,22,30);panel.Parent=screen
local status=Instance.new("TextLabel");status.Size=UDim2.new(1,-10,0,70);status.Position=UDim2.fromOffset(5,3);status.BackgroundTransparency=1;status.TextSize=12;status.TextWrapped=true;status.TextColor3=Color3.new(1,1,1);status.Parent=panel
local toggle=Instance.new("TextButton");toggle.Text="TRANSPARANSI: OFF";toggle.Size=UDim2.fromOffset(225,30);toggle.Position=UDim2.fromOffset(5,76);toggle.Parent=panel
local close=Instance.new("TextButton");close.Text="STOP";close.Size=UDim2.fromOffset(60,30);close.Position=UDim2.fromOffset(235,76);close.Parent=panel
-- No separate minimize or restore controls.
local alive,on=true,false
local mode=0
local levels={0,0.4,0.7}
local originals={}
local function container()
 local gameUI=gui:FindFirstChild("MiningGame")
 local main=gameUI and gameUI:FindFirstChild("MainFrame")
 return main and main:FindFirstChild("CellContainer")
end
local function restoreAll()
 local restored=0
 for obj,value in pairs(originals) do
  if obj.Parent then
   local ok=pcall(function() obj.ImageTransparency=value end)
   if ok then restored=restored+1 end
  end
 end
 originals={}
 return restored
end
local function apply(root)
 for _,obj in ipairs(root:GetDescendants()) do
  local cell=obj.Parent
  if obj:IsA("ImageLabel") and (obj.Name=="Rock" or obj.Name=="Cracked1" or obj.Name=="Cracked2") and cell and cell:IsA("ImageButton") and cell.Parent==root and cell.Name:match("^Cell%d+$") then
   if originals[obj]==nil then originals[obj]=obj.ImageTransparency end
   -- Do not toggle Visible or change click handling / damage state.
   local alpha=originals[obj]+(1-originals[obj])*levels[mode+1]
   if obj.ImageTransparency~=alpha then obj.ImageTransparency=alpha end
  end
 end
end
local function summary()
 local count=0;for obj in pairs(originals) do if obj.Parent then count=count+1 end end
 return count
end
status.Text="Tes visual, awalnya OFF. Buka tambang lalu ON. Belum terbukti memperlihatkan hadiah. OFF/TUTUP memulihkan gambar. Tidak menjamin diizinkan game."
toggle.Activated:Connect(function()
 if not hub.alive or not licenseGuard.allowed() then return end
 local nextMode=(mode+1)%3
 if nextMode==0 then
  mode=0;on=false;local count=restoreAll()
  toggle.Text="TRANSPARANSI: OFF"
  status.Text="OFF: "..count.." gambar dipulihkan ke nilai tersimpan. Tekan lagi untuk 40%."
 else
  local root=container()
  if not root then status.Text="Buka minigame tambang dahulu.";return end
  mode=nextMode;on=true;apply(root)
  toggle.Text="TRANSPARANSI: "..math.floor(levels[mode+1]*100).."%"
  status.Text="Hanya gambar penutup. Tidak mengungkap batu yang belum tersedia. Tekan tombol untuk tingkat berikutnya."
 end
end)
-- The main hub controls visibility.
local function stopMiningVisual()
 if not alive then return end
 on=false;alive=false;restoreAll();screen:Destroy();hub.stopMiningVisual=nil
end
hub.stopMiningVisual=stopMiningVisual
close.Activated:Connect(stopMiningVisual)
screen.Parent=pages.Tambang
task.spawn(function()
 local previousRoot=nil
 while alive and screen.Parent do
  if not hub.alive or not licenseGuard.allowed() then stopMiningVisual();break end
  if on then
   local root=container()
   if root~=previousRoot then restoreAll();previousRoot=root end
   if root then
    apply(root)
    status.Text=math.floor(levels[mode+1]*100).."% | "..summary().." gambar penutup. Bukan petunjuk lokasi batu. Urutan: OFF / 40% / 70% / OFF."
   else status.Text="ON, menunggu panel tambang. OFF untuk hentikan." end
  else previousRoot=nil end
  task.wait(.25)
 end
end)

end
label(pages.Tambang,"TAMBANG | TRANSPARANSI",8,30)
label(pages.Tambang,"Kontrol OFF / 40% / 70% untuk gambar penutup. Awalnya OFF. Tidak menambang otomatis dan tidak menemukan batu yang datanya belum muncul. Tutup kontrol untuk memulihkan nilai tersimpan.",48,110)
local miningLauncher=make("TextButton",{Text="AKTIFKAN KONTROL TRANSPARANSI",Position=UDim2.fromOffset(8,170),Size=UDim2.fromOffset(414,36),BackgroundColor3=purple,TextColor3=white,TextSize=12},pages.Tambang)
miningLauncher.Activated:Connect(licenseGuard.guard(function()
 if hub.stopMiningVisual then hub.log("TAMBANG","Kontrol sudah aktif di menu Tambang.");return end
 local ok,err=pcall(startMiningVisual)
 if not ok then
  if hub.stopMiningVisual then pcall(hub.stopMiningVisual) end
  hub.log("TAMBANG ERROR",tostring(err))
 end
end))

-- Six explicit destinations supplied by the user. These are character-center coordinates.
-- This menu does not change the existing Tear scan route or its reference points.
local destinations = {
    {"Black Market", -9698.827, -74.280, -1738.109},
    {"Lava Basin", 985.778, 85.956, -10242.867},
    {"Mesin Cuaca", -1481.218, 11.407, 1832.173},
    {"Crystal Depth", 5614.175, -903.105, 15345.863},
    {"Labirin", 3349.252, -297.441, 3085.864},
    {"Underwater", -3141.325, -642.977, -10447.790},
    {"Cooper Canyon Luar", -4149.375, 7.947, 622.095},
    {"Cooper Canyon Dalam", -4074.773, -547.175, 526.702},
    {"Glacial Serpent", 876.697, 3.878, 3771.281},
    {"Cuci Ikan", 670.726, 1900.824, -5556.848},
    {"Tambang Kamboja", 59.379, 678.097, -5684.315},
    {"Cloudstone Temple", 194.129, 679.027, -5663.917}
    
    }
local areaPage = pages["Teleport Area"]
label(areaPage,"TELEPORT AREA",4,26)
local areaInfo=label(areaPage,"",34,0)
areaInfo.Visible=false
local areaList=make("ScrollingFrame",{Name="DaftarArea",Position=UDim2.fromOffset(0,40),Size=UDim2.fromOffset(430,198),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.fromOffset(0,math.ceil(#destinations/2)*44),ClipsDescendants=true},areaPage)
local selectedArea=nil
local areaButtons={}
for index,entry in ipairs(destinations) do
    local destination=entry
    local column=(index-1)%2
    local row=math.floor((index-1)/2)
    local choice=make("TextButton",{
        Size=UDim2.fromOffset(201,36),Position=UDim2.fromOffset(8+column*209,row*44),
        Text=destination[1],TextSize=14,Font=Enum.Font.Gotham,
        TextColor3=white,BackgroundColor3=soft,BorderSizePixel=0
    },areaList)
    make("UICorner",{CornerRadius=UDim.new(0,6)},choice)
    areaButtons[index]=choice
    choice.Activated:Connect(licenseGuard.guard(function()
        selectedArea=destination
        for key,control in ipairs(areaButtons) do control.BackgroundColor3=key==index and purple or soft end
        areaInfo.Text=string.format("%s | X %.3f  Y %.3f  Z %.3f",destination[1],destination[2],destination[3],destination[4])
    end))
end
local areaStatus=label(areaPage,"",245,36)
local moveButton=make("TextButton",{
    Size=UDim2.fromOffset(414,40),Position=UDim2.fromOffset(8,290),Text="TELEPORT KE AREA TERPILIH",
    TextSize=14,Font=Enum.Font.GothamBold,TextColor3=white,BackgroundColor3=purple,BorderSizePixel=0
},areaPage)
make("UICorner",{CornerRadius=UDim.new(0,6)},moveButton)
-- Static helper text removed; status/errors appear only when relevant.
local areaBusy=false
moveButton.Activated:Connect(licenseGuard.guard(function()
    if not hub.alive or areaBusy then return end
    if not selectedArea then areaStatus.Text="Pilih salah satu area dahulu."; return end
    if (hub.fishingRunning and hub.fishingRunning()) or (hub.clickRunning and hub.clickRunning()) then
        areaStatus.Text="STOP Auto Perfection / Auto Klik dahulu, tunggu proses berhenti."; return
    end
    if hub.tearScanning and hub.tearScanning() then
        areaStatus.Text="Tekan JEDA RUTE di Tear Scan dahulu."; return
    end
    local camera=workspace.CurrentCamera
    if not camera or camera.CameraType==Enum.CameraType.Scriptable then
        areaStatus.Text="Tunggu kamera/cutscene kembali normal sebelum teleport."; return
    end
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health<=0 then
        areaStatus.Text="Karakter belum siap / sedang mati."; return
    end
    local target=selectedArea
    local destination=Vector3.new(target[2],target[3],target[4])
    areaBusy=true
    local ok,err=pcall(function()
        character:PivotTo(CFrame.new(destination))
    end)
    if not ok then
        areaBusy=false
        areaStatus.Text="Perpindahan gagal. Lihat Log."
        hub.log("AREA",tostring(err))
        return
    end
    areaStatus.Text="Perpindahan diminta: "..target[1]
    hub.log("AREA",string.format("Permintaan ke %s | %.3f, %.3f, %.3f",target[1],target[2],target[3],target[4]))
    task.delay(0.5,function()
        areaBusy=false
        if not hub.alive then return end
        if player.Character~=character or not root:IsDescendantOf(character) then
            areaStatus.Text="Karakter berubah setelah permintaan teleport."; return
        end
        local distance=(root.Position-destination).Magnitude
        areaStatus.Text=string.format("%s | Jarak dari koordinat target saat dicek: %.1f stud",target[1],distance)
        hub.log("AREA",areaStatus.Text)
    end)
end))

-- Center-click module: requires executor mousemoveabs/mouse1press/mouse1release.
local clickPage=pages["Auto Klik"]
label(clickPage,"AUTO KLIK | TENGAH LAYAR",4,30)
local clickStatus=label(clickPage,"Siap. Titik klik mengikuti pusat viewport Roblox.",38,45)
local doubleMode=false
local unitMS=false
local clickRunning=false
local clickStop=false
hub.clickRunning=function() return clickRunning end
local modeButton=make("TextButton",{Position=UDim2.fromOffset(8,92),Size=UDim2.fromOffset(201,36),Text="Mode: SINGLE",TextSize=14,BackgroundColor3=soft,TextColor3=white},clickPage)
local unitButton=make("TextButton",{Position=UDim2.fromOffset(221,92),Size=UDim2.fromOffset(201,36),Text="Unit: s (detik)",TextSize=14,BackgroundColor3=soft,TextColor3=white},clickPage)
label(clickPage,"Jeda antar-rangkaian klik:",143,26)
local intervalBox=make("TextBox",{Position=UDim2.fromOffset(8,176),Size=UDim2.fromOffset(414,36),Text="1",ClearTextOnFocus=false,TextSize=16,BackgroundColor3=soft,TextColor3=white},clickPage)
label(clickPage,"Single = 1 klik. Double = 2 klik, jeda lepas 80 ms. Jeda di atas dihitung setelah satu rangkaian selesai. Minimum jeda: 10 ms.",224,62)
local clickStart=make("TextButton",{Position=UDim2.fromOffset(8,296),Size=UDim2.fromOffset(201,38),Text="START AUTO KLIK",TextSize=13,BackgroundColor3=Color3.fromRGB(40,145,90),TextColor3=white},clickPage)
local clickStopButton=make("TextButton",{Position=UDim2.fromOffset(221,296),Size=UDim2.fromOffset(201,38),Text="STOP AUTO KLIK",TextSize=13,BackgroundColor3=Color3.fromRGB(133,42,66),TextColor3=white},clickPage)
label(clickPage,"F6: START | F7: STOP (juga saat minimize). Mulai setelah 3 detik. Roblox tetap di depan; edit setting saat STOP.",342,36)
local marker=make("Frame",{Name="CenterClickPoint",Size=UDim2.fromOffset(6,6),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(255,90,150),BorderSizePixel=0,Visible=false,ZIndex=20},screen)
make("UICorner",{CornerRadius=UDim.new(1,0)},marker)
modeButton.Activated:Connect(licenseGuard.guard(function()
    if clickRunning then clickStatus.Text="STOP dahulu untuk mengganti mode."; return end
    doubleMode=not doubleMode
    modeButton.Text=doubleMode and "Mode: DOUBLE" or "Mode: SINGLE"
end))
unitButton.Activated:Connect(licenseGuard.guard(function()
    if clickRunning then clickStatus.Text="STOP dahulu untuk mengganti unit."; return end
    local number=tonumber((intervalBox.Text:gsub(",",".")))
    if not number or number~=number or number<=0 or number==math.huge then clickStatus.Text="Isi jeda dengan angka positif dahulu."; return end
    unitMS=not unitMS
    intervalBox.Text=string.format("%.6g",unitMS and number*1000 or number/1000)
    unitButton.Text=unitMS and "Unit: ms (milidetik)" or "Unit: s (detik)"
end))
hub.stopClick=function()
    hub.clickEpoch=(hub.clickEpoch or 0)+1
    clickStop=true
    if clickRunning then pcall(mouse1release) end
    marker.Visible=false
end
clickStopButton.Activated:Connect(licenseGuard.guard(hub.stopClick))
local function clickActive() return hub.alive and clickRunning and not clickStop end
local function clickWait(seconds)
    local deadline=os.clock()+seconds
    repeat
        if not clickActive() then return false end
        task.wait()
    until os.clock()>=deadline
    return clickActive()
end
local function centerPoint()
    local camera=workspace.CurrentCamera
    if not camera then return nil end
    local size=camera.ViewportSize
    local x,y=math.floor(size.X/2),math.floor(size.Y/2)
    local inset=game:GetService("GuiService"):GetGuiInset()
    marker.Position=UDim2.fromOffset(x-inset.X,y-inset.Y)
    return x,y
end
local function centerOverHub(x,y)
    for _,obj in ipairs(playerGui:GetGuiObjectsAtPosition(x,y)) do
        if obj~=marker and obj:IsDescendantOf(screen) then return true end
    end
    return false
end
local function startAutoClick()
    if clickRunning or not hub.alive then return end
    if (hub.fishingRunning and hub.fishingRunning()) or (hub.tearScanning and hub.tearScanning()) then
        clickStatus.Text="STOP memancing / JEDA RUTE Tear dahulu."; return
    end
    if type(mousemoveabs)~="function" or type(mouse1press)~="function" or type(mouse1release)~="function" then
        clickStatus.Text="Fungsi input tengah layar tidak tersedia pada executor ini."
        hub.log("KLIK",clickStatus.Text); return
    end
    local number=tonumber((intervalBox.Text:gsub(",",".")))
    local delay=number and (unitMS and number/1000 or number)
    if not delay or delay~=delay or delay<0.01 or delay>3600 then
        clickStatus.Text="Jeda harus 0.01–3600 s atau 10–3600000 ms."; return
    end
    local countPerSequence=doubleMode and 2 or 1
    hub.clickEpoch=(hub.clickEpoch or 0)+1
    clickRunning=true; clickStop=false
    task.spawn(function()
        local ok,err=pcall(function()
            clickStatus.Text="Mulai 3 detik lagi. Titik klik di tengah Roblox."
            hub.log("KLIK",string.format("START %s | Jeda %.4f s",countPerSequence==2 and "DOUBLE" or "SINGLE",delay))
            if not clickWait(3) then return end
            while clickActive() do
                local x,y=centerPoint()
                if not x then error("Kamera belum tersedia.") end
                marker.Visible=true
                if UIS:GetFocusedTextBox() or centerOverHub(x,y) then
                    clickStatus.Text="JEDA: ada input teks / panel DNA di tengah. Geser panel ke samping."
                    if not clickWait(0.1) then break end
                else
                    clickStatus.Text="Aktif | "..(countPerSequence==2 and "DOUBLE" or "SINGLE").." | Titik tengah"
                    for index=1,countPerSequence do
                        if not clickActive() then break end
                        local cx,cy=centerPoint()
                        if not cx then error("Kamera tidak tersedia.") end
                        if UIS:GetFocusedTextBox() or centerOverHub(cx,cy) then break end
                        mousemoveabs(cx,cy)
                        if not clickActive() then break end
                        mouse1press()
                        local held=clickWait(0.02)
                        mouse1release()
                        if not held then break end
                        if index<countPerSequence and not clickWait(0.08) then break end
                    end
                    if not clickWait(delay) then break end
                end
            end
        end)
        pcall(mouse1release)
        marker.Visible=false
        clickRunning=false
        clickStatus.Text=ok and "Auto Klik berhenti." or "Error: "..tostring(err)
        hub.log("KLIK",clickStatus.Text)
    end)
end
hub.pauseClickForTear=function()
    local was=clickRunning
    if was then hub.stopClick() end
    return was,hub.clickEpoch or 0
end
hub.resumeClickAfterTear=function(token)
    if hub.alive and token==(hub.clickEpoch or 0) and not clickRunning then startAutoClick() end
end
clickStart.Activated:Connect(licenseGuard.guard(startAutoClick))
local clickShortcut=UIS.InputBegan:Connect(function(input,processed)
    if not hub.alive then return end
    -- STOP must work even when a text box is focused or input is processed.
    if input.KeyCode==Enum.KeyCode.F7 then
        hub.stopClick()
        clickStatus.Text="STOP Auto Klik diminta lewat F7."
        return
    end
    if input.KeyCode==Enum.KeyCode.F6 and not processed and not UIS:GetFocusedTextBox() then
        startAutoClick()
    end
end)
table.insert(dragConnections,clickShortcut)

local startTear=make("TextButton",{Position=UDim2.fromOffset(8,310),Size=UDim2.fromOffset(414,40),Text="AKTIFKAN / MULAI ULANG MONITOR TEAR",BackgroundColor3=purple,TextColor3=white,TextSize=12},pages["Tear Scan"])
local function styleModule(host)
    for _,obj in ipairs(host:GetDescendants()) do
        if obj:IsA("TextBox") then obj.BackgroundColor3=soft; obj.TextColor3=white; obj.BorderSizePixel=0
        elseif obj:IsA("TextButton") then
            obj.BorderSizePixel=0
            if obj.BackgroundColor3==Color3.fromRGB(163,162,165) then obj.BackgroundColor3=soft; obj.TextColor3=white end
        end
    end
end
show("Utama")
hub.log("HUB","Siap. Modul tidak memancing atau menjalankan rute sampai START ditekan.")

local function runFishing(host)
-- DNA by Panda V4 - pause for Scriptable camera; never changes camera or skips cutscenes.
-- PC mouse-input test. Stop older scripts before executing.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui", 10)
if not gui then return end
if type(mouse1press) ~= "function" or type(mouse1release) ~= "function" then
    warn("[DNA V5] Fungsi klik tidak tersedia.")
    return
end
-- Duplicate hub instances are handled by the shared shell.
local function path(names)
    local obj = gui
    for _, name in ipairs(names) do obj = obj and obj:FindFirstChild(name) end
    return obj
end
local function getCharge() return path({"Charge", "Main", "CanvasGroup", "Bar"}) end
local function getReelLabel() return path({"Fishing", "Main", "TopTop", "Top", "ItemName"}) end
local function getThrowLabel() return path({"Indicator", "Box", "Horizontal", "Label"}) end
-- Fishing UI is resolved again when START runs; the hub can open before a rod is equipped.
-- Hiding old panels does NOT stop their running tasks.
for _, name in ipairs({"DNAByPandaV4", "DNAByPandaV3", "DNAByPandaV2", "DNAByPanda", "FishingThresholdTest", "FishingLoopV2", "FishingLoopPanel", "FullFishingTest", "ReelTestPanel", "ReelTestV2", "ReelStageTest", "ReelTestV3"}) do
    local old = gui:FindFirstChild(name)
    if old then old.Enabled = false end
end
local function make(class, properties, parent)
    local obj = Instance.new(class)
    for key, value in pairs(properties) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local screen = hub.screen
local panel = make("Frame", {
    Size = UDim2.fromOffset(320, 370), Position = UDim2.fromOffset(20, 90),
    BackgroundColor3 = Color3.fromRGB(26, 29, 35)
}, host)
panel.Position = UDim2.fromOffset(0, 0)
panel.Size = UDim2.fromOffset(430, 370)
panel.Name = "FishingModule"
make("UICorner", {CornerRadius = UDim.new(0, 12)}, panel)
make("TextLabel", {
    Size = UDim2.new(1, -60, 0, 42), Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1, Text = "DNA by Panda", TextColor3 = Color3.new(1, 1, 1),
    TextSize = 20, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left
}, panel)
local minimize = make("TextButton", {
    Size = UDim2.fromOffset(36, 30), Position = UDim2.new(1, -44, 0, 6), Text = "—", TextSize = 22
}, panel)
local panda = make("TextButton", {
    Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(20, 90), Text = "🐼",
    TextSize = 34, Visible = false, BackgroundColor3 = Color3.fromRGB(35, 39, 47)
}, screen)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, panda)
local status = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 55), Position = UDim2.fromOffset(12, 42),
    BackgroundTransparency = 1, Text = "Siap | Menunggu START",
    TextColor3 = Color3.fromRGB(190, 230, 210), TextWrapped = true, TextSize = 14
}, panel)
local settings = {cycle = 0.1, click = 0.12, bite = 40, ready = 60}
local boxes, applySettings = {}, {}
local function addSetting(key, caption, y, low, high)
    make("TextLabel", {
        Size = UDim2.fromOffset(205, 32), Position = UDim2.fromOffset(12, y),
        BackgroundTransparency = 1, Text = caption, TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 13
    }, panel)
    local box = make("TextBox", {
        Size = UDim2.fromOffset(80, 32), Position = UDim2.fromOffset(228, y),
        Text = tostring(settings[key]), ClearTextOnFocus = false, TextSize = 16
    }, panel)
    boxes[key] = box
    local function apply()
        local text = box.Text:gsub(",", ".")
        local value = tonumber(text)
        if value and value == value and value >= low and value <= high then
            settings[key] = value
        else
            local message = "Nilai harus " .. low .. " sampai " .. high .. ". Dipertahankan: " .. settings[key]
            status.Text = message
            warn("[DNA V5] " .. message)
        end
        box.Text = tostring(settings[key])
        hub.values[key] = settings[key]
    end
    local function stepButton(text, x, delta)
        local control = make("TextButton", {Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(x, y), Text = text, TextSize = 18}, panel)
        control.Activated:Connect(licenseGuard.guard(function()
            if (hub.fishingRunning and hub.fishingRunning()) or (hub.clickRunning and hub.clickRunning()) then return end
            local value = tonumber((box.Text:gsub(",", "."))) or settings[key]
            box.Text = tostring(math.round(math.clamp(value + delta, low, high) * 100) / 100)
            apply()
        end))
    end
    stepButton("-", 320, key == "cycle" and -0.05 or key == "click" and -0.01 or -1)
    stepButton("+", 358, key == "cycle" and 0.05 or key == "click" and 0.01 or 1)
    hub.values[key] = settings[key]
    applySettings[key] = apply
    box.FocusLost:Connect(apply)
end
addSetting("cycle", "Jeda setelah siap lempar (dtk)", 105, 0, 10)
addSetting("click", "Jeda lepas antar-klik (dtk)", 148, 0.05, 1)
addSetting("bite", "Batas tunggu sambaran (dtk)", 191, 10, 90)
addSetting("ready", "Batas tunggu siap lempar (dtk)", 234, 10, 180)
make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 28), Position = UDim2.fromOffset(12, 277),
    BackgroundTransparency = 1, Text = "Tekan: 0.08 dtk | Ambang charge: 0.999",
    TextColor3 = Color3.fromRGB(180, 185, 195), TextSize = 12
}, panel)
local start = make("TextButton", {
    Size = UDim2.fromOffset(140, 44), Position = UDim2.fromOffset(12, 314), Text = "START",
    BackgroundColor3 = Color3.fromRGB(40, 145, 90), TextColor3 = Color3.new(1, 1, 1)
}, panel)
local stop = make("TextButton", {
    Size = UDim2.fromOffset(140, 44), Position = UDim2.fromOffset(168, 314), Text = "STOP",
    BackgroundColor3 = Color3.fromRGB(170, 55, 65), TextColor3 = Color3.new(1, 1, 1)
}, panel)
minimize.Activated:Connect(licenseGuard.guard(function() panel.Visible = false; panda.Visible = true end))
panda.Activated:Connect(licenseGuard.guard(function() panda.Visible = false; panel.Visible = true end))
minimize.Visible = false
panda.Visible = false
local running, cancelled = false, false
hub.fishingRunning = function() return running end
local chargeConnection = nil
local function disconnectCharge()
    if chargeConnection then chargeConnection:Disconnect(); chargeConnection = nil end
end
local function report(text) status.Text = text; hub.log("FISH", text); print("[DNA HUB] " .. text) end
local SCENE = "DNA_CAMERA_PAUSE"
local scenePending = false
local function cameraBlocked()
    local camera = workspace.CurrentCamera
    return not camera or camera.CameraType == Enum.CameraType.Scriptable
end
local function check(ignoreScene)
    if cancelled then error("Dihentikan dengan STOP.", 0) end
    if not screen:IsDescendantOf(gui) then error("Panel sudah tidak tersedia.", 0) end
    if not ignoreScene and (scenePending or cameraBlocked()) then
        scenePending = true
        error(SCENE, 0)
    end
end
local function waitScene()
    check(true)
    if not scenePending and not cameraBlocked() then return end
    disconnectCharge()
    pcall(mouse1release)
    report("JEDA kamera cutscene. Menunggu normal + 1 detik...")
    local stableSince = nil
    local deadline = os.clock() + 120
    while os.clock() < deadline do
        check(true)
        if cameraBlocked() then
            stableSince = nil
        else
            stableSince = stableSince or os.clock()
            if os.clock() - stableSince >= 1 then
                scenePending = false
                report("Kamera normal 1 detik. Memeriksa kesiapan lempar kembali.")
                return
            end
        end
        task.wait()
    end
    error("Kamera belum normal setelah 120 detik. Berhenti.", 0)
end
local function waitSafe(seconds)
    local finishAt = os.clock() + seconds
    repeat check(); task.wait() until os.clock() >= finishAt
    check()
end
local function shown(obj)
    if not obj or not obj:IsA("GuiObject") or not obj:IsDescendantOf(gui) then return false end
    local current = obj
    while current and current ~= gui do
        if current:IsA("GuiObject") then
            if not current.Visible or current.AbsoluteSize.X <= 0 or current.AbsoluteSize.Y <= 0 then return false end
            if current:IsA("CanvasGroup") and current.GroupTransparency >= 0.99 then return false end
        elseif current:IsA("ScreenGui") and not current.Enabled then return false end
        current = current.Parent
    end
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local pos, size, view = obj.AbsolutePosition, obj.AbsoluteSize, camera.ViewportSize
    return pos.X < view.X and pos.Y < view.Y and pos.X + size.X > 0 and pos.Y + size.Y > 0
end
local function hasText(obj, first, second)
    if not obj then return false end
    if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return false end
    local text = string.lower(obj.Text)
    return string.find(text, first, 1, true) ~= nil and string.find(text, second, 1, true) ~= nil
end
local function reelActive()
    local obj = getReelLabel()
    return hasText(obj, "click", "fast") and shown(obj)
end
local function throwReady()
    local obj = getThrowLabel()
    local backpack = gui:FindFirstChild("Backpack")
    local backpackReady = not backpack or not backpack:IsA("ScreenGui") or backpack.Enabled
    return not cameraBlocked() and not scenePending and backpackReady
        and hasText(obj, "click", "throw") and shown(obj) and not reelActive()
end
local function pointerBlocked()
    for _, box in pairs(boxes) do if box:IsFocused() then return true end end
    local mouse = player:GetMouse()
    for _, obj in ipairs(gui:GetGuiObjectsAtPosition(mouse.X, mouse.Y)) do
        if obj:IsDescendantOf(screen) then return true end
    end
    return false
end
local function readyToClick()
    check()
    local deadline = os.clock() + 3
    while pointerBlocked() do
        check()
        if os.clock() >= deadline then error("Kursor atau ketikan masih di panel. Berhenti.", 0) end
        task.wait()
    end
end
local function waitForThrow(useDelay)
    local deadline = os.clock() + settings.ready
    local readySince, previous = nil, nil
    report("Menunggu indikator siap lempar...")
    while os.clock() < deadline do
        check()
        local ready = throwReady()
        if ready ~= previous then previous = ready; print("[DNA V5] Siap lempar:", ready) end
        if ready then
            if not readySince then readySince = os.clock() end
            local pause = useDelay and settings.cycle or 0
            if os.clock() - readySince >= pause then
                readyToClick()
                if throwReady() then return end
                readySince = nil
            else status.Text = "Siap lempar. Jeda " .. pause .. " detik" end
        else
            readySince = nil
            status.Text = "Menunggu indikator siap lempar..."
        end
        task.wait()
    end
    error("Batas waktu menunggu siap lempar tercapai.", 0)
end
local function cast()
    check()
    if not throwReady() then return false end
    local bar = getCharge()
    if not bar or not bar:IsA("GuiObject") then error("Bar charge tidak ditemukan.", 0) end
    local sawLow, triggered, armed = false, false, false
    local releaseError, peak = nil, nil
    local changes, began = 0, os.clock()
    disconnectCharge()
    chargeConnection = bar:GetPropertyChangedSignal("Size"):Connect(function()
        if not armed or triggered or cancelled or scenePending or cameraBlocked() then return end
        local value = bar.Size.Y.Scale
        changes += 1
        peak = peak and math.max(peak, value) or value
        if value < 0.5 then sawLow = true end
        if sawLow and value >= 0.999 then
            triggered = true
            local ok, err = pcall(mouse1release)
            if not ok then releaseError = tostring(err) end
            print(string.format("[DNA V5] Charge lepas %.7f | %.3f detik", value, os.clock() - began))
        end
    end)
    armed = true
    mouse1press()
    local deadline = os.clock() + 6
    while not triggered and os.clock() < deadline do
        check()
        if not bar:IsDescendantOf(gui) then error("Objek charge berubah saat mengisi.", 0) end
        -- No observed charge updates: release instead of holding for six seconds.
        if changes == 0 and os.clock() - began >= 1 then break end
        task.wait()
    end
    armed = false
    disconnectCharge()
    print("[DNA V5] Charge | Perubahan:", changes, "| Puncak:", peak or "tidak ada data", "| SawLow:", sawLow)
    if releaseError then error("Pelepasan klik gagal: " .. releaseError, 0) end
    if not triggered then
        local released, err = pcall(mouse1release)
        if not released then error("Gagal melepas input: " .. tostring(err), 0) end
        check()
        if changes == 0 then
            report("Charge belum mulai. Input dilepas untuk pemulihan.")
            return false
        end
        -- A partially observed charge may have produced a cast; do not blindly recast.
        error("Charge berubah tetapi ambang belum tercapai. Berhenti agar tidak salah lempar.", 0)
    end
    return true
end
local function stopFishing()
    hub.fishingEpoch=(hub.fishingEpoch or 0)+1
    cancelled = true
    disconnectCharge()
    pcall(mouse1release)
    status.Text = "STOP diminta."
end
hub.stopFishing = stopFishing
stop.Activated:Connect(licenseGuard.guard(stopFishing))
local function startFishing()
    if not hub.alive then return end
    if running then return end
    if hub.clickRunning and hub.clickRunning() then
        report("STOP Auto Klik dahulu sebelum Auto Perfection.")
        return
    end
    if hub.tearScanning and hub.tearScanning() then
        report("Jeda rute Tear dahulu sebelum memancing.")
        return
    end
    for _, box in pairs(boxes) do
        if box:IsFocused() then report("Selesaikan pengisian setting dahulu."); return end
    end
    if reelActive() then report("Tunggu tarikan saat ini selesai sebelum START."); return end
    for _, apply in pairs(applySettings) do apply() end
    hub.fishingEpoch=(hub.fishingEpoch or 0)+1
    running, cancelled = true, false
    scenePending = false
    task.spawn(function()
        local cycles = 0
        local cameraMonitor = game:GetService("RunService").Heartbeat:Connect(function()
            if not cancelled and not scenePending and cameraBlocked() then
                scenePending = true
                disconnectCharge()
                pcall(mouse1release)
                report("Mode kamera cutscene terdeteksi. Input dijeda.")
            end
        end)
        local ok, err = pcall(function()
            report("Mulai 3 detik lagi. Arahkan kursor ke air.")
            local countdown = os.clock() + 3
            repeat check(true); task.wait() until os.clock() >= countdown
            while not cancelled do
                waitScene()
                local cycleOK, cycleError = pcall(function()
                local castAccepted = false
                for attempt = 1, 3 do
                    waitForThrow(cycles > 0 or attempt > 1)
                    report("Siklus " .. (cycles + 1) .. " | Percobaan lempar " .. attempt .. "/3")
                    castAccepted = cast()
                    if castAccepted then break end
                    if attempt < 3 then
                        report("Jeda pemulihan 1 detik. Setelah itu periksa kesiapan lagi.")
                        waitSafe(1)
                        -- Late Click Fast means a cast may already have occurred.
                        if reelActive() then
                            castAccepted = true
                            report("Tarikan aktif terdeteksi saat pemulihan; tidak melempar ulang.")
                            break
                        end
                    end
                end
                if not castAccepted then
                    error("Tiga percobaan belum memulai charge. Berhenti untuk keamanan.", 0)
                end
                report("Menunggu sambaran...")
                local deadline = os.clock() + settings.bite
                while not reelActive() and os.clock() < deadline do check(); task.wait() end
                check()
                if not reelActive() then error("Batas waktu menunggu sambaran tercapai.", 0) end
                report("Menarik...")
                deadline = os.clock() + 10
                local clicks = 0
                while reelActive() and os.clock() < deadline do
                    readyToClick()
                    if not reelActive() then break end
                    mouse1press()
                    waitSafe(0.08)
                    mouse1release()
                    clicks += 1
                    if not reelActive() then break end
                    waitSafe(settings.click)
                end
                check()
                if reelActive() then error("Batas waktu tarikan tercapai.", 0) end
                cycles += 1
                print("[DNA V5] Tahap tarikan berakhir | Siklus:", cycles, "| Perintah klik:", clicks)
                end)
                if not cycleOK then
                    disconnectCharge()
                    pcall(mouse1release)
                    check(true)
                    if cycleError == SCENE or scenePending or cameraBlocked() then
                        scenePending = true
                        waitScene()
                    else
                        error(cycleError, 0)
                    end
                end
            end
        end)
        cameraMonitor:Disconnect()
        disconnectCharge()
        pcall(mouse1release)
        running = false
        if not ok then report(tostring(err)) else report("Dihentikan.") end
        print("[DNA V5] Berhenti | Total tahap tarikan berakhir:", cycles)
    end)
end
hub.pauseFishingForTear=function()
    local was=running
    if was then stopFishing() end
    return was,hub.fishingEpoch or 0
end
hub.resumeFishingAfterTear=function(token)
    if hub.alive and token==(hub.fishingEpoch or 0) and not running then startFishing() end
end
start.Activated:Connect(licenseGuard.guard(startFishing))
print("[DNA V5] DNA by Panda siap.")

end

local function runTear(host)
-- Auto Anomaly v1: client-visible targets, real prompt hold duration, fresh local Found confirmation.
-- No collection remotes, instant-prompt helpers, noclip, or anti-cheat bypass.
local W = game:GetService("Workspace")
local Players = game:GetService("Players")
local Chat = game:GetService("TextChatService")
local localPlayer = Players.LocalPlayer
local gui = localPlayer:WaitForChild("PlayerGui")
local points = {
 {"Fisherman",43.6,9.9,2813.2},{"Kohana",-643.8,16,627.4},
 {"Stringray",-2043.6,5.8,-587.4},{"Coral",-2794.4,9.3,2094.1},
 {"Tropical",-2038.5,6.3,3666},{"Crater",974.1,7.4,4892.2},
 {"Highwind",469.3,1897.9,-5666.4},{"Pirate Cove",3330.6,4.2,3540.4},
 {"Gloomcamp",5827.2,-860.2,12328.3},{"Planetary Obser",385.3,3.3,2147.3},
 {"Cloudstone Temple",287.7,690.1,-5573.2},{"Lava Basin",1022.5,85.9,-10243.9},
 {"Ancient Jungle",1313.1,7.8,-177.6},{"Esoteric Groove",2425.7,-1150.3,1299},
 {"Esoteric",3195,-1302.7,1457.4},{"Canyoon Mines",-4166.6,-554.2,534.8},
 {"Underwater",-3183.4,-636.6,-10232.1},{"Ancient Ruin",6050.2,-553,4444.1},
 {"Elemental",-664.6,4.2,5155.2},{"Ruang Tahta",-1235.2,-853.1,5502.5},
 {"Cooper Canyon",-4145,7.9,617.4},
}
local panel = make("Frame",{Name="TearModule",Size=UDim2.fromOffset(430,300),BackgroundColor3=dark,BorderSizePixel=0},host)
make("UICorner",{CornerRadius=UDim.new(0,10)},panel)
label(panel,"AUTO ANOMALY | DNA by Panda",8,28)
local state = label(panel,"AUTO OFF. SCAN MANUAL tersedia untuk pemeriksaan awal.",40,54)
local detail = label(panel,"Scan lalu pulang. TELEPORT manual tanpa Inspect/pulang otomatis. AUTO dibuka setelah screening.",98,46)
local autoButton = make("TextButton",{Text="AUTO ANOMALY: OFF",Size=UDim2.fromOffset(414,34),Position=UDim2.fromOffset(8,150),BackgroundColor3=purple,TextColor3=white,TextSize=14},panel)
local manualButton = make("TextButton",{Text="SCAN MANUAL (tanpa mengambil)",Size=UDim2.fromOffset(414,30),Position=UDim2.fromOffset(8,190),BackgroundColor3=soft,TextColor3=white,TextSize=12},panel)
local teleportButton = make("TextButton",{Text="TELEPORT TEAR TERDEKAT",Size=UDim2.fromOffset(205,28),Position=UDim2.fromOffset(8,226),BackgroundColor3=purple,TextColor3=white,TextSize=11},panel)
local homeButton = make("TextButton",{Text="PULANG MANUAL",Size=UDim2.fromOffset(203,28),Position=UDim2.fromOffset(219,226),BackgroundColor3=soft,TextColor3=white,TextSize=12},panel)
local screeningComplete=false
local stopButton = make("TextButton",{Text="STOP MONITOR ANOMALY",Size=UDim2.fromOffset(414,28),Position=UDim2.fromOffset(8,260),BackgroundColor3=Color3.fromRGB(133,42,66),TextColor3=white,TextSize=12},panel)
local running,armed,busy = true,false,false
local generation,lastTrip,lastNotice = 0,-math.huge,-math.huge
local job,anchor,heldPrompt,lastFound
local links = {}
local ignored = setmetatable({}, {__mode="k"})
local watched = setmetatable({}, {__mode="k"})
local beginTrip
local function say(text)
 if panel.Parent then state.Text=text end
 hub.log("TEAR AUTO",text)
end
local function connect(signal,fn)
 local c=signal:Connect(fn);links[#links+1]=c;return c
end
local function aliveCharacter(character)
 if not character then return false end
 local hum=character and character:FindFirstChildOfClass("Humanoid")
 return localPlayer.Character==character and character.Parent~=nil and hum and hum.Health>0 and character:FindFirstChild("HumanoidRootPart")
end
local function releasePrompt()
 local prompt=heldPrompt;heldPrompt=nil
 if prompt then pcall(function() prompt:InputHoldEnd() end) end
end
local function valid(current)
 return running and hub.alive and panel.Parent and current.generation==generation and aliveCharacter(current.character)
end
local function check(current)
 if not valid(current) then error("DIBATALKAN / karakter berubah atau mati",0) end
end
local function waitSafe(current,seconds)
 local untilAt=os.clock()+seconds
 repeat check(current);task.wait(0.1) until os.clock()>=untilAt
 check(current)
end
local function positionOf(object)
 if object:IsA("BasePart") then return object.Position end
 if object:IsA("Model") then return object:GetPivot().Position end
 if object:IsA("Attachment") then return object.WorldPosition end
end
local function targetPosition(object)
 local folder=W:FindFirstChild("AnomalyTears")
 if not object or not folder or not object:IsDescendantOf(folder) then return nil end
 local ok,value=pcall(positionOf,object)
 return ok and value or nil
end
local function nearestTarget(includeIgnored)
 local folder=W:FindFirstChild("AnomalyTears")
 local character=localPlayer.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not folder or not root then return nil end
 local best,distance
 for _,object in ipairs(folder:GetDescendants()) do
  local ancestor=object.Parent
  local nested=false
  while ancestor and ancestor~=folder do
   if ancestor:IsA("Model") then nested=true;break end
   ancestor=ancestor.Parent
  end
  if not nested and (includeIgnored or not ignored[object] or ignored[object]<os.clock()) then
   local p=targetPosition(object)
   if p then
    local d=(root.Position-p).Magnitude
    if not distance or d<distance then best,distance=object,d end
   end
  end
 end
 return best,distance
end
local function promptPosition(prompt)
 local parent=prompt.Parent
 if parent then return positionOf(parent) end
end
local function findPrompt(target)
 local candidates={}
 for _,object in ipairs(target:GetDescendants()) do
  if object:IsA("ProximityPrompt") then candidates[#candidates+1]=object end
 end
 local result
 for _,prompt in ipairs(candidates) do
  local description=string.lower(prompt.ObjectText.." "..prompt.ActionText)
  if prompt.Enabled and string.find(description,"inspect",1,true) then
   if result then error("Lebih dari satu prompt Inspect; dibatalkan agar tidak salah interaksi",0) end
   result=prompt
  end
 end
 return result
end
local function returnHome(saved)
 if not saved or not aliveCharacter(saved.character) then return false,"Karakter berubah/mati; tidak memindahkan karakter baru" end
 local camera=W.CurrentCamera
 if camera and camera.CameraType==Enum.CameraType.Scriptable then return false,"Cutscene masih aktif; gunakan PULANG MANUAL setelah selesai" end
 saved.character:PivotTo(saved.pivot)
 task.wait(0.3)
 if not aliveCharacter(saved.character) then return false,"Karakter berubah saat pulang" end
 local root=saved.character:FindFirstChild("HumanoidRootPart")
 if (root.Position-saved.rootPosition).Magnitude>8 then return false,"Posisi pulang belum diterima game" end
 if camera and camera==saved.camera then camera.CFrame=saved.cameraFrame;camera.Focus=saved.cameraFocus end
 return true
end
local function setArmed(value)
 armed=value
 autoButton.Text=value and "AUTO ANOMALY: ON" or "AUTO ANOMALY: OFF"
 autoButton.BackgroundColor3=value and Color3.fromRGB(35,130,75) or purple
end
local function cancel()
 setArmed(false);generation=generation+1;releasePrompt()
 if manualButton.Parent then manualButton.Text="SCAN MANUAL (tanpa mengambil)" end
 if busy then say("Batal. Interaksi dilepas; tidak teleport/resume otomatis. PULANG MANUAL tersedia.") end
end
hub.tearScanning=function() return busy end
hub.stopTear=function() cancel();running=false;hub.setTearLamp(nil) end
connect(autoButton.Activated,licenseGuard.guard(function()
 if armed then cancel();return end
 if busy then say("Tunggu tugas sebelumnya berhenti dahulu.");return end
 if not screeningComplete then say("Selesaikan SCAN MANUAL awal server dahulu sebelum mengaktifkan AUTO.");return end
 setArmed(true);say("AUTO ON. Menunggu notifikasi baru atau Tear yang terbaca.")
 local target=nearestTarget()
 if target and beginTrip then beginTrip("Tear sudah terbaca saat AUTO diaktifkan")
 elseif lastFound and os.clock()-lastFound.at<120 and beginTrip then beginTrip("Memeriksa ulang lokasi hasil SCAN MANUAL") end
end))
connect(manualButton.Activated,licenseGuard.guard(function()
 if busy then
  if job and job.manual then cancel() else say("Tunggu tugas AUTO selesai atau matikan AUTO dahulu.") end
  return
 end
 if armed then say("Matikan AUTO dahulu untuk memakai SCAN MANUAL tanpa pengambilan.");return end
 if beginTrip then beginTrip("SCAN MANUAL awal server",true) end
end))
connect(homeButton.Activated,licenseGuard.guard(function()
 if busy then say("Matikan AUTO dan tunggu tugas berhenti dahulu.");return end
 if (hub.fishingRunning and hub.fishingRunning()) or (hub.clickRunning and hub.clickRunning()) then say("STOP mancing / Auto Klik dahulu sebelum pulang manual.");return end
 local ok,result,why=pcall(returnHome,anchor)
 say(ok and result and "Sudah kembali. Mulai mancing secara manual jika diperlukan." or tostring(why or result))
end))
connect(teleportButton.Activated,licenseGuard.guard(function()
 if busy or armed then say("Selesaikan scan / matikan AUTO dahulu untuk teleport manual.");return end
 if not screeningComplete then say("Selesaikan SCAN MANUAL dahulu.");return end
 if (hub.fishingRunning and hub.fishingRunning()) or (hub.clickRunning and hub.clickRunning()) then say("STOP mancing / Auto Klik dahulu sebelum teleport manual.");return end
 local character=localPlayer.Character
 if not aliveCharacter(character) then say("Karakter belum siap.");return end
 local camera=W.CurrentCamera
 if not camera or camera.CameraType==Enum.CameraType.Scriptable or UIS:GetFocusedTextBox() then say("Tunggu kamera normal / selesai mengetik.");return end
 local target=nearestTarget(true)
 local position=target and targetPosition(target)
 local cached=false
 if not position and lastFound and os.clock()-lastFound.at<120 then position=lastFound.position;cached=true end
 if not position then say("Tear belum terbaca atau hasil scan kedaluwarsa. Jalankan SCAN MANUAL lagi.");return end
 local root=character:FindFirstChild("HumanoidRootPart")
 if not anchor or anchor.character~=character or not anchor.manualTeleport then
  anchor={character=character,pivot=character:GetPivot(),rootPosition=root.Position,camera=camera,cameraFrame=camera.CFrame,cameraFocus=camera.Focus,manualTeleport=true}
 end
 local ok,err=pcall(function() character:PivotTo(CFrame.new(position+Vector3.new(0,3,0))) end)
 if not ok then say("Teleport gagal: "..tostring(err));return end
 say(cached and "Menuju lokasi hasil scan terakhir; Tear perlu dicek ulang. Inspect dan pulang dilakukan manual." or "Dipindahkan dekat Tear terdekat yang terbaca. Inspect dan pulang dilakukan manual.")
end))
connect(stopButton.Activated,licenseGuard.guard(function() hub.stopTear() end))
local function localActor(prefix)
 prefix=prefix:gsub("^%s+",""):gsub("%s+$","")
 local function matches(name)
  name=string.lower(name)
  if prefix==name then return true end
  if #prefix>#name and prefix:sub(-#name)==name then
   local before=prefix:sub(1,#prefix-#name)
   return not string.find(before,"[%w_]")
  end
  return false
 end
 if matches(localPlayer.Name) then return true end
 if not matches(localPlayer.DisplayName) then return false end
 local display=string.lower(localPlayer.DisplayName)
 for _,other in ipairs(Players:GetPlayers()) do
  if other.UserId~=localPlayer.UserId and (string.lower(other.DisplayName)==display or string.lower(other.Name)==display) then return false end
 end
 return true
end
local function notification(raw,sourceUserId)
 if not running or type(raw)~="string" then return end
 local text=string.lower(raw:gsub("<[^>]->",""))
 local foundAt=string.find(text," found an anomaly tear",1,true)
 if foundAt then
  hub.setTearLamp(Color3.fromRGB(220,40,45))
  if job and job.collecting and os.clock()>=job.holdStarted and (not sourceUserId or sourceUserId==localPlayer.UserId) and localActor(text:sub(1,foundAt-1)) then
   job.confirmed=true;releasePrompt()
  end
  return
 end
 if not string.find(text,"anomaly",1,true) or not string.find(text,"tear",1,true) then return end
 local spawned=false
 for _,word in ipairs({"has opened","spawn","appeared","muncul"}) do if string.find(text,word,1,true) then spawned=true end end
 if spawned then
  hub.setTearLamp(Color3.fromRGB(0,210,80))
  if sourceUserId then return end -- Do not let other players' typed chat initiate a route.
  if os.clock()-lastNotice<5 then return end
  lastNotice=os.clock()
  if armed and not busy and beginTrip then beginTrip("Notifikasi spawn baru") end
 end
end
local function visible(object)
 local p=object
 while p and p~=gui do
  if p:IsA("GuiObject") and not p.Visible then return false end
  if p:IsA("ScreenGui") and not p.Enabled then return false end
  p=p.Parent
 end
 return p==gui
end
local function watch(object,isNew)
 if watched[object] or object:IsDescendantOf(hub.screen) or not (object:IsA("TextLabel") or object:IsA("TextButton")) then return end
 local ancestor=object.Parent
 while ancestor and ancestor~=gui do
  if string.find(string.lower(ancestor.Name),"chat",1,true) then return end
  ancestor=ancestor.Parent
 end
 watched[object]=true
 local previous=not isNew and visible(object) and object.Text or nil
 task.spawn(function()
  while running and hub.alive and object:IsDescendantOf(gui) do
   if visible(object) then
    local text=object.Text
    if text~=previous then previous=text;notification(text) end
   else previous=nil end
   task.wait(0.2)
  end
 end)
end
connect(gui.DescendantAdded,function(object) watch(object,true) end)
for _,object in ipairs(gui:GetDescendants()) do watch(object,false) end
pcall(function() connect(Chat.MessageReceived,function(message)
 notification(message.Text,message.TextSource and message.TextSource.UserId or nil)
end) end)
beginTrip=function(cause,manualOnly)
 if not running or not hub.alive or (not manualOnly and not armed) or busy or (not manualOnly and os.clock()-lastTrip<20) then return end
 local character=localPlayer.Character
 if not aliveCharacter(character) then say("Karakter belum siap; menunggu.");return end
 local camera=W.CurrentCamera
 if not camera or camera.CameraType==Enum.CameraType.Scriptable or UIS:GetFocusedTextBox() then say("Tunggu kamera normal / selesai mengetik.");return end
 local root=character:FindFirstChild("HumanoidRootPart")
 generation=generation+1;busy=true;if not manualOnly then lastTrip=os.clock() end
 local current={character=character,generation=generation,pivot=character:GetPivot(),rootPosition=root.Position,camera=camera,cameraFrame=camera.CFrame,cameraFocus=camera.Focus,confirmed=false,collecting=false}
 current.manual=manualOnly==true
 if current.manual then lastFound=nil;screeningComplete=false end
 job=current;anchor=current
 if current.manual then manualButton.Text="BATAL SCAN MANUAL" end
 task.spawn(function()
  local wasFishing,fishToken,wasClick,clickToken
  local target,moved,returned=false,false,false
  local ok,err=pcall(function()
   say(cause..". Menyimpan posisi dan menjeda aktivitas...")
   if hub.pauseFishingForTear then wasFishing,fishToken=hub.pauseFishingForTear() end
   if hub.pauseClickForTear then wasClick,clickToken=hub.pauseClickForTear() end
   local deadline=os.clock()+10
   while (hub.fishingRunning and hub.fishingRunning()) or (hub.clickRunning and hub.clickRunning()) do
    check(current);if os.clock()>=deadline then error("Aktivitas belum berhenti; tidak jadi berpindah",0) end
    task.wait(0.1)
   end
   check(current)
   target=nearestTarget(manualOnly)
   if not target and not manualOnly and lastFound and os.clock()-lastFound.at<120 then
    say("Memeriksa ulang koordinat hasil screening; keberadaan Tear belum dipastikan...")
    moved=true;character:PivotTo(CFrame.new(lastFound.position+Vector3.new(0,5,0)))
    local untilAt=os.clock()+5
    repeat waitSafe(current,0.2);target=nearestTarget() until target or os.clock()>=untilAt
   end
   if not target then
    for index,point in ipairs(points) do
     check(current);target=nearestTarget(manualOnly);if target then break end
     say(string.format("Mencari Tear %d/%d: %s",index,#points,point[1]))
     moved=true;character:PivotTo(CFrame.new(point[2],point[3]+5,point[4]))
     local untilAt=os.clock()+5
     repeat
      waitSafe(current,0.2);target=nearestTarget(manualOnly)
     until target or os.clock()>=untilAt
     if target then break end
    end
   end
   if not target then
    if manualOnly then current.manualResult="Tidak ada Tear terbaca pada rute 21 titik; bukan bukti server kosong";return end
    error("Tear belum terbaca setelah rute; bukan bukti seluruh map kosong",0)
   end
   local position=targetPosition(target)
   if not position then error("Target sudah hilang sebelum didekati",0) end
   if manualOnly then
    lastFound={position=position,at=os.clock()}
    local region,distance
    for _,point in ipairs(points) do
     local d=(position-Vector3.new(point[2],point[3],point[4])).Magnitude
     if not distance or d<distance then region,distance=point[1],d end
    end
    current.manualResult=string.format("Tear TERBACA dekat acuan %s | X %.1f Y %.1f Z %.1f | belum diambil",region,position.X,position.Y,position.Z)
    hub.log("TEAR SCAN MANUAL",current.manualResult)
    return -- Screening only: never enters the Inspect/collection branch.
   end
   say("Tear terbaca. Mendekati target...")
   moved=true;character:PivotTo(CFrame.new(position+Vector3.new(0,3,0)))
   waitSafe(current,0.7)
   local prompt=findPrompt(target)
   if not prompt then error("Prompt Inspect belum terbaca; tidak menebak remote pengambilan",0) end
   local p=promptPosition(prompt)
   local currentRoot=character:FindFirstChild("HumanoidRootPart")
   if not p or (currentRoot.Position-p).Magnitude>prompt.MaxActivationDistance then error("Di luar jarak interaksi yang diizinkan prompt",0) end
   if prompt.KeyboardKeyCode~=Enum.KeyCode.E then error("Tombol prompt bukan E; interaksi dibatalkan",0) end
   local hold=math.max(10,prompt.HoldDuration)
   if hold>60 then error("Durasi prompt melebihi batas tugas 60 detik",0) end
   current.collecting=true;current.holdStarted=os.clock();heldPrompt=prompt
   say("Inspect aktif. Menahan interaksi sesuai durasi prompt; menunggu Found milikmu...")
   prompt:InputHoldBegin()
   local holdEnd=os.clock()+hold
   repeat
    waitSafe(current,0.1)
    if current.confirmed then break end
    if not targetPosition(target) then break end
    local here=promptPosition(prompt)
    if not here or not prompt.Enabled or (character.HumanoidRootPart.Position-here).Magnitude>prompt.MaxActivationDistance then break end
   until os.clock()>=holdEnd
   releasePrompt()
   say("Menunggu notifikasi Found baru milikmu. Belum pulang; STOP untuk membatalkan atau gunakan PULANG MANUAL.")
   while not current.confirmed do waitSafe(current,0.1) end
   current.collecting=false
   if not current.confirmed then error("Pengambilan belum terkonfirmasi Found milikmu; tidak dianggap berhasil",0) end
   say("Found milikmu terkonfirmasi. Menunggu kamera siap untuk pulang...")
  end)
  releasePrompt();current.collecting=false
  if target and not manualOnly then ignored[target]=os.clock()+60 end
  -- Collection returns only after fresh local-player confirmation.
  -- Manual screening retains its original return behavior.
  -- STOP, death or respawn never causes a late teleport/resume.
  if valid(current) and (manualOnly or current.confirmed) then
   local waitUntil=os.clock()+20
   while valid(current) and W.CurrentCamera and W.CurrentCamera.CameraType==Enum.CameraType.Scriptable and os.clock()<waitUntil do task.wait(0.2) end
   if valid(current) then
    local homeOK,result=pcall(returnHome,current)
    returned=homeOK and result==true
   end
  end
  local canResume=valid(current) and returned
  if manualOnly and ok and canResume then screeningComplete=true end
  if job==current then job=nil;busy=false end
  if manualButton.Parent then manualButton.Text="SCAN MANUAL (tanpa mengambil)" end
  if canResume then
   if wasFishing then hub.resumeFishingAfterTear(fishToken) end
   if wasClick then hub.resumeClickAfterTear(clickToken) end
   if manualOnly then say("HASIL SCAN: "..tostring(current.manualResult or err)..". Sudah pulang; AUTO tetap OFF. Gunakan TELEPORT TEAR TERDEKAT atau aktifkan AUTO setelah screening.")
   elseif ok then say("Anomaly terkonfirmasi. Sudah pulang; aktivitas sebelumnya diminta lanjut.")
   else setArmed(false);say("AUTO OFF. "..tostring(err)..". Sudah kembali ke posisi awal.") end
  elseif current.generation==generation and running then
   setArmed(false);say("AUTO OFF. "..tostring(err or "Belum aman untuk pulang")..". Gunakan PULANG MANUAL saat aman.")
  end
 end)
end
say("Monitor siap. AUTO OFF. Gunakan SCAN MANUAL untuk screening awal tanpa mengambil.")
local ok,err=pcall(function()
 while running and hub.alive and panel.Parent do
  local target,distance=nearestTarget()
  if not busy then
   if target then
    detail.Text=string.format("Tear terlihat di klien | jarak %.1f stud. Deteksi bukan jaminan target masih tersedia.",distance)
    if armed then beginTrip("Tear baru terbaca di klien") end
   else detail.Text="Belum ada Tear yang terbaca di klien. Menunggu notifikasi atau objek muncul." end
  end
  task.wait(1)
 end
end)
cancel();running=false
for _,c in ipairs(links) do c:Disconnect() end
releasePrompt();hub.setTearLamp(nil);hub.tearLoaded=false
panel:Destroy()
if not ok then hub.log("TEAR AUTO ERROR",tostring(err)) end
end

local function startTearModule()
    if not hub.alive then return end
    if hub.tearLoaded then hub.log("TEAR","Monitor sudah aktif. Buka Tear Scan dan gunakan AUTO ANOMALY: ON/OFF."); return end
    hub.tearLoaded = true
    task.spawn(function()
        if not hub.alive then return end
        local ok, err = pcall(runTear, pages["Tear Scan"])
        if not ok then
            hub.tearLoaded = false
            if hub.stopTear then hub.stopTear() end
            local leftover=pages["Tear Scan"]:FindFirstChild("TearModule")
            if leftover then leftover:Destroy() end
            hub.log("ERROR TEAR", tostring(err))
        end
        if hub.alive and not pages["Tear Scan"]:FindFirstChild("TearModule") then hub.tearLoaded=false end
    end)
    task.defer(function() if hub.alive then styleModule(pages["Tear Scan"]) end end)
end
startTear.Activated:Connect(licenseGuard.guard(startTearModule))
local ok, err = pcall(runFishing, pages["Auto Perfection"])
if not ok then hub.log("ERROR FISH", tostring(err)) end
styleModule(pages["Auto Perfection"])
hub.log("HUB", "Buka Tear Scan, aktifkan monitor, lalu AUTO ANOMALY: ON. Hanya konfirmasi Found milikmu yang dianggap berhasil. Tidak ada bypass anti-cheat.")

-- Standalone Iki Iwak module, adapted from confirmed preview 12.
do
local iwakPage = pages["Iki Iwak"]
label(iwakPage,"IKI IWAK | Notifikasi tangkapan",8,32)
label(iwakPage,"Ganti gambar notifikasi tangkapanmu dengan iki iwak :, nama berwarna dan ikon kecil. Maksimal 10 baris, masing-masing 3 detik. Tanda ! dan model pemain lain tidak diubah.",48,100)
local iwakStatus = label(iwakPage,"Status: NONAKTIF",160,45)
local iwakStart = make("TextButton",{Text="AKTIFKAN",Size=UDim2.fromOffset(190,38),Position=UDim2.fromOffset(8,220),BackgroundColor3=purple,TextColor3=white,Font=Enum.Font.Gotham,TextSize=14},iwakPage)
local iwakStop = make("TextButton",{Text="NONAKTIFKAN",Size=UDim2.fromOffset(190,38),Position=UDim2.fromOffset(210,220),BackgroundColor3=soft,TextColor3=white,Font=Enum.Font.Gotham,TextSize=14},iwakPage)
local function startIwak()
if not hub.alive or hub.stopToast then return end
-- Replaces only the local Small Notification. World models, logger and ! unchanged.
local P = game:GetService("Players").LocalPlayer
local G = P and P:FindFirstChildOfClass("PlayerGui")
local N = G and G:FindFirstChild("Small Notification")
local D = N and N:FindFirstChild("Display")
local C = D and D:FindFirstChild("Container")
local I = C and C:FindFirstChild("ItemName")
local R = C and C:FindFirstChild("Rarity")
local V = D and D:FindFirstChild("VectorFrame")
local image = V and V:FindFirstChild("Vector")
if not D or not I or not I:IsA("TextLabel") then warn("[TOAST12] Observed notification unavailable") return end
if G:FindFirstChild("DNA_NameOnly08") or G:FindFirstChild("DNA_NameOnly09") or G:FindFirstChild("DNA_Toast10") then
    warn("[TOAST12] Stop the previous preview first, then run once") return
end
local active, pending, order = true, false, 0
local originalVisible = D.Visible
local connections, rows = {}, {}
local ui = Instance.new("ScreenGui")
ui.Name = "DNA_Toast10"
ui.ResetOnSpawn = false
ui.DisplayOrder = 50
ui.Parent = G
-- Controls live in the Iki Iwak hub page.
local stack = Instance.new("Frame")
stack.Name = "CatchToasts"
stack.AnchorPoint = Vector2.new(0.5,0)
stack.Position = UDim2.new(0.5,0,0,65)
stack.Size = UDim2.new(0.88,0,0,390)
stack.BackgroundTransparency = 1
stack.Parent = ui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(430,390)
limit.Parent = stack
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,5)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = stack
local function escape(s)
    return (s:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"))
end
-- Rarity catalog from prior DNA export, 29 Nov 2026; unknown names stay neutral.
local iwakCatalog = {
    ["arcade tuna"]="Common",
    ["ash basslet"]="Common",
    ["asteroid fish"]="Common",
    ["azure damsel"]="Common",
    ["beanie leedsicheye"]="Common",
    ["blueface sunfish"]="Common",
    ["blushfin"]="Common",
    ["boa angelfish"]="Common",
    ["boar fish"]="Common",
    ["boned arrowhead fish"]="Common",
    ["brinehead fish"]="Common",
    ["cactus fish"]="Common",
    ["candy corn fish"]="Common",
    ["charged isopod"]="Common",
    ["cindersail"]="Common",
    ["classic bass"]="Common",
    ["classic goldfish"]="Common",
    ["clownfish"]="Common",
    ["coconut dotty"]="Common",
    ["cold blue vinny"]="Common",
    ["conspi angelfish"]="Common",
    ["copperbite"]="Common",
    ["coral"]="Common",
    ["corazon damsel"]="Common",
    ["cosmic seastar"]="Common",
    ["cozy carp"]="Common",
    ["cracked egg fish"]="Common",
    ["crescentfin"]="Common",
    ["crimsonfin goby"]="Common",
    ["crowned hadal coffinfish"]="Common",
    ["crystal rockfish"]="Common",
    ["dead fish"]="Common",
    ["desert tailfish"]="Common",
    ["dusty falunder fish"]="Common",
    ["easter leaf fish"]="Common",
    ["easter swimmer"]="Common",
    ["electric eel"]="Common",
    ["elegant eel"]="Common",
    ["elf guppy"]="Common",
    ["emerald herring"]="Common",
    ["fade tang"]="Common",
    ["festive goby"]="Common",
    ["floaty damsel"]="Common",
    ["frostspine hake"]="Common",
    ["frozen tang"]="Common",
    ["galactic moonfish"]="Common",
    ["gingerbread tang"]="Common",
    ["gold bass"]="Common",
    ["goofy santa fish"]="Common",
    ["herring fish"]="Common",
    ["hoola hoop bass"]="Common",
    ["icecap runner"]="Common",
    ["icey pufferfish"]="Common",
    ["icy fish"]="Common",
    ["jennifer dottyback"]="Common",
    ["lava salmon"]="Common",
    ["lava sharpshead"]="Common",
    ["leaf fin"]="Common",
    ["lettuce"]="Common",
    ["magma tail fish"]="Common",
    ["masked angelfish"]="Common",
    ["minnow miner"]="Common",
    ["mistletoe damsel"]="Common",
    ["mossy vampire fish"]="Common",
    ["mummified minnow"]="Common",
    ["nebble fish"]="Common",
    ["neon tang"]="Common",
    ["new years clownfish"]="Common",
    ["new years goby"]="Common",
    ["night glider fish"]="Common",
    ["nighthorn"]="Common",
    ["nimbus guppy"]="Common",
    ["obsidian prawn"]="Common",
    ["old boot"]="Common",
    ["orangy goby"]="Common",
    ["pastel egg pufferfish"]="Common",
    ["pastel rainbow sardine"]="Common",
    ["patriot tang"]="Common",
    ["peach bubbler"]="Common",
    ["peach clownfish"]="Common",
    ["pendulum ray"]="Common",
    ["pixel puffer"]="Common",
    ["pumpkin guppy"]="Common",
    ["purp blisfish"]="Common",
    ["pygmy goby"]="Common",
    ["red velvet guppy"]="Common",
    ["reef bluefish"]="Common",
    ["reef chromis"]="Common",
    ["reindeer fish"]="Common",
    ["reindeer guppy"]="Common",
    ["runic wispeye"]="Common",
    ["sail tang"]="Common",
    ["santa guppy"]="Common",
    ["silver skydart"]="Common",
    ["skeleton fish"]="Common",
    ["skunk tilefish"]="Common",
    ["slipstream fish"]="Common",
    ["sona fin fish"]="Common",
    ["specked butterfly"]="Common",
    ["spectral chimera"]="Common",
    ["spooky peafish"]="Common",
    ["sprinkle fish"]="Common",
    ["sprinkle wrinkfish"]="Common",
    ["starback angler"]="Common",
    ["starback tang"]="Common",
    ["strawberry dotty"]="Common",
    ["striped beakfish"]="Common",
    ["stripped straw hat fish"]="Common",
    ["sunband fish"]="Common",
    ["sunny beakfish"]="Common",
    ["sunset shrimp"]="Common",
    ["temple parrotfish"]="Common",
    ["tiny retro moonfish"]="Common",
    ["tomato"]="Common",
    ["tortilla"]="Common",
    ["trench gulpe"]="Common",
    ["turbo catfish"]="Common",
    ["unknown fish"]="Common",
    ["vintage blue tang"]="Common",
    ["violet divafish"]="Common",
    ["volcanic basslet"]="Common",
    ["watanabei angelfish"]="Common",
    ["waveback fish"]="Common",
    ["white tang"]="Common",
    ["yellowstate angelfish"]="Common",
    ["zapfish"]="Common",
    ["zoster butterfly"]="Common",
    ["abracagoldfish"]="Uncommon",
    ["abyshorn fish"]="Uncommon",
    ["abyssal whisker"]="Uncommon",
    ["abyssjaw"]="Uncommon",
    ["ancient arapaima"]="Uncommon",
    ["angry rocky"]="Uncommon",
    ["arowana"]="Uncommon",
    ["asteroid"]="Uncommon",
    ["azure reef crab"]="Uncommon",
    ["baby shrimp"]="Uncommon",
    ["banded butterfly"]="Uncommon",
    ["bandit angelfish"]="Uncommon",
    ["beach ball"]="Uncommon",
    ["birthday betta"]="Uncommon",
    ["blackcap basslet"]="Uncommon",
    ["bleekers damsel"]="Uncommon",
    ["blockmine fish"]="Uncommon",
    ["blue-banded goby"]="Uncommon",
    ["bluefin eel"]="Uncommon",
    ["bluehood nautilus"]="Uncommon",
    ["blumato clownfish"]="Uncommon",
    ["blushwave"]="Uncommon",
    ["boltback fish"]="Uncommon",
    ["boltfin coelacanth"]="Uncommon",
    ["bowtie blobby"]="Uncommon",
    ["brassfin minnow"]="Uncommon",
    ["buildersclub fish"]="Uncommon",
    ["bytebug"]="Uncommon",
    ["cactus dorey"]="Uncommon",
    ["cactus pufferfish"]="Uncommon",
    ["candy butterfly"]="Uncommon",
    ["candy corn eel"]="Uncommon",
    ["candy sunfish"]="Uncommon",
    ["cantelope puffer"]="Uncommon",
    ["carrot fish"]="Uncommon",
    ["chill santa fish"]="Uncommon",
    ["christmas wreath fish"]="Uncommon",
    ["classic dorhey tang"]="Uncommon",
    ["clay reef fish"]="Uncommon",
    ["coal tang"]="Uncommon",
    ["coinchomp"]="Uncommon",
    ["conch shell"]="Uncommon",
    ["copperback shrimp"]="Uncommon",
    ["copperband butterfly"]="Uncommon",
    ["cosmic tailfish"]="Uncommon",
    ["crater fish"]="Uncommon",
    ["crown"]="Uncommon",
    ["curious garfish"]="Uncommon",
    ["cypress ratua"]="Uncommon",
    ["dark eel"]="Uncommon",
    ["dead scary clownfish"]="Uncommon",
    ["dewdrop tetra"]="Uncommon",
    ["doober fish"]="Uncommon",
    ["drippy tucanare"]="Uncommon",
    ["duckling fish"]="Uncommon",
    ["easter bunny fish"]="Uncommon",
    ["eerie fish"]="Uncommon",
    ["everblaze"]="Uncommon",
    ["festive salmon"]="Uncommon",
    ["fire goby"]="Uncommon",
    ["flame angelfish"]="Uncommon",
    ["flat fish"]="Uncommon",
    ["flying cavern fish"]="Uncommon",
    ["flying fish"]="Uncommon",
    ["foxtrot koanfish"]="Uncommon",
    ["frostfin"]="Uncommon",
    ["frozen clownfish"]="Uncommon",
    ["gar fish"]="Uncommon",
    ["ghost spiralfish"]="Uncommon",
    ["ghost whitefin"]="Uncommon",
    ["gingerbread clownfish"]="Uncommon",
    ["gingerbread fish"]="Uncommon",
    ["gingerbread starfish"]="Uncommon",
    ["glacierfin snapper"]="Uncommon",
    ["glass lancetfish"]="Uncommon",
    ["glitter bunnyfish"]="Uncommon",
    ["gold"]="Uncommon",
    ["golden butterfly fish"]="Uncommon",
    ["green gillfish"]="Uncommon",
    ["gummy fish"]="Uncommon",
    ["happy sunfish"]="Uncommon",
    ["hibiscus chromis"]="Uncommon",
    ["holiday guppy plushie"]="Uncommon",
    ["jewel tang"]="Uncommon",
    ["jingle bells fish"]="Uncommon",
    ["ketupat fish"]="Uncommon",
    ["lady luminelle"]="Uncommon",
    ["lava butterfly"]="Uncommon",
    ["lava sharptooth"]="Uncommon",
    ["lava tailfish"]="Uncommon",
    ["lifeguard longfish"]="Uncommon",
    ["lion fish"]="Uncommon",
    ["longspine dory"]="Uncommon",
    ["loving tang"]="Uncommon",
    ["magma goby"]="Uncommon",
    ["metal"]="Uncommon",
    ["mistle toe fish"]="Uncommon",
    ["mistle toe seahorse"]="Uncommon",
    ["molten parrotfish"]="Uncommon",
    ["moonfish"]="Uncommon",
    ["necro slime"]="Uncommon",
    ["nightfang"]="Uncommon",
    ["northfin helper"]="Uncommon",
    ["orange basslet"]="Uncommon",
    ["ornament fish"]="Uncommon",
    ["painted egg fish"]="Uncommon",
    ["peach tailfish"]="Uncommon",
    ["peach tuna"]="Uncommon",
    ["pilot fish"]="Uncommon",
    ["pink crystal eel"]="Uncommon",
    ["pink smith damsel"]="Uncommon",
    ["prismari"]="Uncommon",
    ["prismatic cucumber"]="Uncommon",
    ["pumpkin butterfly fish"]="Uncommon",
    ["pumpkin phantom"]="Uncommon",
    ["purple razorback"]="Uncommon",
    ["racoon butterfly fish"]="Uncommon",
    ["rainy dumbo"]="Uncommon",
    ["rattlefin"]="Uncommon",
    ["red goatfish"]="Uncommon",
    ["red snapper"]="Uncommon",
    ["reef minnow"]="Uncommon",
    ["retro crab"]="Uncommon",
    ["retro slitherfish"]="Uncommon",
    ["riftfin"]="Uncommon",
    ["rippleveil"]="Uncommon",
    ["rockfish"]="Uncommon",
    ["sail fish"]="Uncommon",
    ["sailor's bluefish"]="Uncommon",
    ["salmon"]="Uncommon",
    ["sand eel"]="Uncommon",
    ["scary clownfish"]="Uncommon",
    ["scissortail dartfish"]="Uncommon",
    ["scorebite piranha"]="Uncommon",
    ["sea shell"]="Uncommon",
    ["sea urchin"]="Uncommon",
    ["seahorse fish"]="Uncommon",
    ["shrimp goby"]="Uncommon",
    ["silver tuna"]="Uncommon",
    ["slurpfish chromis"]="Uncommon",
    ["smarty mcfish"]="Uncommon",
    ["snowflake puffer fish"]="Uncommon",
    ["sophisticated angler"]="Uncommon",
    ["spotted lantern fish"]="Uncommon",
    ["spyderware"]="Uncommon",
    ["starback catfish"]="Uncommon",
    ["stonebelly fish"]="Uncommon",
    ["stormy dumbo"]="Uncommon",
    ["sunfin spinefish"]="Uncommon",
    ["sunstripe reef fish"]="Uncommon",
    ["supply barrel"]="Uncommon",
    ["surfboard cardinal"]="Uncommon",
    ["swordfish"]="Uncommon",
    ["tempest stonefish"]="Uncommon",
    ["thinkler fish"]="Uncommon",
    ["tricolore butterfly"]="Uncommon",
    ["tumbleweed eel"]="Uncommon",
    ["turqoi backfin"]="Uncommon",
    ["vintage damsel"]="Uncommon",
    ["viperfish"]="Uncommon",
    ["void eel"]="Uncommon",
    ["wahoo"]="Uncommon",
    ["water snake"]="Uncommon",
    ["whispering beta"]="Uncommon",
    ["white clownfish"]="Uncommon",
    ["wing parrotfish"]="Uncommon",
    ["winter sweater redfin"]="Uncommon",
    ["witch fish"]="Uncommon",
    ["yello damselfish"]="Uncommon",
    ["yellow spinefin"]="Uncommon",
    ["zapfin fish"]="Uncommon",
    ["zebra snakehead"]="Uncommon",
    ["alienhead squid"]="Rare",
    ["amethyst snapper"]="Rare",
    ["ancient crawler"]="Rare",
    ["antique cup"]="Rare",
    ["antique watch"]="Rare",
    ["ashen seahorse"]="Rare",
    ["aurora grouper"]="Rare",
    ["aurora starfish"]="Rare",
    ["baby pumpkin shark"]="Rare",
    ["ballina angelfish"]="Rare",
    ["barracuda fish"]="Rare",
    ["berry batterfish"]="Rare",
    ["bloopet"]="Rare",
    ["bone"]="Rare",
    ["boney eel"]="Rare",
    ["builderman guppy"]="Rare",
    ["burlap bass"]="Rare",
    ["cabana-cuda"]="Rare",
    ["catfish"]="Rare",
    ["charmed tang"]="Rare",
    ["chocolate fish"]="Rare",
    ["christmas light carp"]="Rare",
    ["christmastree longnose"]="Rare",
    ["cinderplate coelacanth"]="Rare",
    ["classic dumbo"]="Rare",
    ["classic glass octopus"]="Rare",
    ["classic piranha"]="Rare",
    ["cloudsdriller"]="Rare",
    ["cloudy clown fish"]="Rare",
    ["comet stone"]="Rare",
    ["coney fish"]="Rare",
    ["cosmic bass"]="Rare",
    ["cow moonfish"]="Rare",
    ["crimson piranha"]="Rare",
    ["crystal oni fish"]="Rare",
    ["cute octopus"]="Rare",
    ["dark tentacle"]="Rare",
    ["darwin clownfish"]="Rare",
    ["dawnblaze koi"]="Rare",
    ["deep sea diving helmet"]="Rare",
    ["deep sea eel"]="Rare",
    ["desert snail"]="Rare",
    ["dusty horseshoe crab"]="Rare",
    ["easter duckling"]="Rare",
    ["easter flower fish"]="Rare",
    ["emberfin pike"]="Rare",
    ["energyore garp"]="Rare",
    ["finny present"]="Rare",
    ["flowery fish"]="Rare",
    ["flying hearts"]="Rare",
    ["football"]="Rare",
    ["forever forehead"]="Rare",
    ["freshwater piranha"]="Rare",
    ["frog"]="Rare",
    ["frostwhisker"]="Rare",
    ["gamepad clownfish"]="Rare",
    ["ghostlight oarfish"]="Rare",
    ["gilded giant isopod"]="Rare",
    ["gingerbread fish plushie"]="Rare",
    ["glacial fangtooth"]="Rare",
    ["glowstone seaslug"]="Rare",
    ["golden drill fish"]="Rare",
    ["grumpy angler"]="Rare",
    ["guest guppy"]="Rare",
    ["guest pufferfish"]="Rare",
    ["gumball whale"]="Rare",
    ["holiday turtle plushie"]="Rare",
    ["horseshoe crab"]="Rare",
    ["icefang angler"]="Rare",
    ["icy depths koi"]="Rare",
    ["jellyfin"]="Rare",
    ["jellyfish"]="Rare",
    ["jinglefin"]="Rare",
    ["jolly crab"]="Rare",
    ["kau cardinal"]="Rare",
    ["ketupat slug"]="Rare",
    ["king mackerel"]="Rare",
    ["king swirl pufferfish"]="Rare",
    ["korean angelfish"]="Rare",
    ["liar nose fish"]="Rare",
    ["lightning grouper"]="Rare",
    ["luminous thornyhead"]="Rare",
    ["lunar crescent fish"]="Rare",
    ["magma eel"]="Rare",
    ["magma smeltfish"]="Rare",
    ["magma tuna"]="Rare",
    ["maze angelfish"]="Rare",
    ["melting minnow"]="Rare",
    ["moonribbon"]="Rare",
    ["mossy fishlet"]="Rare",
    ["orange octopus"]="Rare",
    ["parachute betta"]="Rare",
    ["parrot blopfish"]="Rare",
    ["parrot fish"]="Rare",
    ["pastel guppie"]="Rare",
    ["patchwork guppy"]="Rare",
    ["pearl"]="Rare",
    ["peppermint fish"]="Rare",
    ["phantail betta"]="Rare",
    ["pirate blue lobster"]="Rare",
    ["pizza slice"]="Rare",
    ["power jelly"]="Rare",
    ["pumpkin hermit crab"]="Rare",
    ["radiant catfish"]="Rare",
    ["radioactive longfish"]="Rare",
    ["red urchin"]="Rare",
    ["retro viper angler"]="Rare",
    ["rockform cardinal"]="Rare",
    ["rubber ducky"]="Rare",
    ["runic grouper"]="Rare",
    ["saturnpuff"]="Rare",
    ["scaly parrot fish"]="Rare",
    ["scarrock mudfish"]="Rare",
    ["sea anemone"]="Rare",
    ["sheepshead fish"]="Rare",
    ["snappy tooth fish"]="Rare",
    ["solpuff"]="Rare",
    ["sparkly eel"]="Rare",
    ["spine eel"]="Rare",
    ["spotted grouper"]="Rare",
    ["starfish"]="Rare",
    ["steelfin marlin"]="Rare",
    ["strawberry fish"]="Rare",
    ["striped retro fish"]="Rare",
    ["sunglass snapper"]="Rare",
    ["swirl crab cake"]="Rare",
    ["toothy fish"]="Rare",
    ["tourist tang"]="Rare",
    ["traffic cone fish"]="Rare",
    ["tree frog"]="Rare",
    ["tropical doober fish"]="Rare",
    ["tumbleweed"]="Rare",
    ["turboclub manfish"]="Rare",
    ["vineback pike"]="Rare",
    ["violet frog"]="Rare",
    ["viperangler fish"]="Rare",
    ["volsail tang"]="Rare",
    ["willowray"]="Rare",
    ["witch koi fish"]="Rare",
    ["zebra striped fish"]="Rare",
    ["alien dumbo"]="Epic",
    ["alien guppy"]="Epic",
    ["angelic highschool walrus"]="Epic",
    ["angler fish"]="Epic",
    ["angrylion fish"]="Epic",
    ["astra damsel"]="Epic",
    ["aurora narwhal"]="Epic",
    ["banditfish"]="Epic",
    ["basalt ghost shark"]="Epic",
    ["blobby shieldfish"]="Epic",
    ["block fish"]="Epic",
    ["blocky octopus"]="Epic",
    ["bloodlight anglerfish"]="Epic",
    ["blue lobster"]="Epic",
    ["blue moonfish"]="Epic",
    ["bodyswap jellyfish"]="Epic",
    ["brighteyes guppy"]="Epic",
    ["bumblebee grouper"]="Epic",
    ["cabana carp"]="Epic",
    ["cactus piranha"]="Epic",
    ["cactus turtle"]="Epic",
    ["cake turtle"]="Epic",
    ["candycane lobster"]="Epic",
    ["carrot eel"]="Epic",
    ["cavern toad"]="Epic",
    ["chocolate bunny fish"]="Epic",
    ["chrome tuna"]="Epic",
    ["classic angler"]="Epic",
    ["classy snowfish"]="Epic",
    ["clawfetti crab"]="Epic",
    ["cloudswimmer"]="Epic",
    ["copperscale seahorse"]="Epic",
    ["cosmic jellyfish"]="Epic",
    ["cow clownfish"]="Epic",
    ["cozy narwhal plushie"]="Epic",
    ["cracked egg jellyfish"]="Epic",
    ["crimson octopus"]="Epic",
    ["crimson stream eel"]="Epic",
    ["crystal pufferfish"]="Epic",
    ["crystalized crab"]="Epic",
    ["cupid octopus"]="Epic",
    ["cutlass runner"]="Epic",
    ["cutsie fish"]="Epic",
    ["dead spooky koi fish"]="Epic",
    ["deepblue lion fish"]="Epic",
    ["deepsea dweller"]="Epic",
    ["deepsea piranha"]="Epic",
    ["desert frog"]="Epic",
    ["disco party puffer"]="Epic",
    ["dogfish"]="Epic",
    ["domino damsel"]="Epic",
    ["dorhey tang"]="Epic",
    ["drip walrus"]="Epic",
    ["duskleaf puffer"]="Epic",
    ["easter eel"]="Epic",
    ["emberback spider crab"]="Epic",
    ["enchant stone"]="Epic",
    ["enchanted angelfish"]="Epic",
    ["enchanted turtle"]="Epic",
    ["expensive chain"]="Epic",
    ["fangtooth"]="Epic",
    ["festive pufferfish"]="Epic",
    ["firecoal damsel"]="Epic",
    ["flashfin swordfish"]="Epic",
    ["frankenpuffer"]="Epic",
    ["friendly lobster"]="Epic",
    ["fulgur naso"]="Epic",
    ["gamefin marlin"]="Epic",
    ["gilded bonepiercer"]="Epic",
    ["gingerbread crab"]="Epic",
    ["gingerbread ray"]="Epic",
    ["glacier bass"]="Epic",
    ["glowcap hermit"]="Epic",
    ["glowspore toad"]="Epic",
    ["golden bonefish"]="Epic",
    ["goldmask tetra"]="Epic",
    ["goliath tiger"]="Epic",
    ["greenbee grouper"]="Epic",
    ["helios wrasse"]="Epic",
    ["holiday angler plushie"]="Epic",
    ["home run starfish"]="Epic",
    ["hyper eel"]="Epic",
    ["infernal claw"]="Epic",
    ["iron domefin"]="Epic",
    ["jester pufferfish"]="Epic",
    ["ketupat tailfish"]="Epic",
    ["king frog"]="Epic",
    ["lava lamp jelly"]="Epic",
    ["lavafin tuna"]="Epic",
    ["lobster"]="Epic",
    ["longboard boxfish"]="Epic",
    ["longnose butterfly"]="Epic",
    ["loungehorn cowfish"]="Epic",
    ["lovtopus"]="Epic",
    ["magic tang"]="Epic",
    ["magma pufferfish"]="Epic",
    ["magmajaw"]="Epic",
    ["maroon butterfly"]="Epic",
    ["midnight whiskerfish"]="Epic",
    ["monk fish"]="Epic",
    ["moonlit beakfish"]="Epic",
    ["moorish idol"]="Epic",
    ["narwhal"]="Epic",
    ["new years grouper"]="Epic",
    ["new years jellyfish"]="Epic",
    ["new years pufferfish"]="Epic",
    ["nightshade fangtooth"]="Epic",
    ["octovisor"]="Epic",
    ["offshore herald"]="Epic",
    ["orange striped squid"]="Epic",
    ["outrageous celebrity fish"]="Epic",
    ["panther grouper"]="Epic",
    ["peppermint spike"]="Epic",
    ["petalfish"]="Epic",
    ["phosphor jellyfish"]="Epic",
    ["pink dolphin"]="Epic",
    ["pirate dreadfin"]="Epic",
    ["pirate starfish"]="Epic",
    ["pocyfied tetra"]="Epic",
    ["poolside nautilus"]="Epic",
    ["princess pufferfish"]="Epic",
    ["pufferfish"]="Epic",
    ["pumpkin angler fish"]="Epic",
    ["purple retro squid"]="Epic",
    ["rainy koi"]="Epic",
    ["red fedora fish"]="Epic",
    ["retro burger fish"]="Epic",
    ["ripplefin"]="Epic",
    ["sapphyra"]="Epic",
    ["scorehorse"]="Epic",
    ["scoria stone crab"]="Epic",
    ["seaweed pufferfish"]="Epic",
    ["shedletsky guppy"]="Epic",
    ["sheriff badge"]="Epic",
    ["skeleton angler fish"]="Epic",
    ["spear guardian"]="Epic",
    ["spooky koi fish"]="Epic",
    ["starjam tang"]="Epic",
    ["starlight crab"]="Epic",
    ["starlight scampi"]="Epic",
    ["strawberry pufferfish"]="Epic",
    ["studded dolphin"]="Epic",
    ["sundial tuna"]="Epic",
    ["sushi cardinal"]="Epic",
    ["thunder clam"]="Epic",
    ["toadstool puffer"]="Epic",
    ["toxic jellyfish"]="Epic",
    ["toxic needlefish"]="Epic",
    ["toxic prospector"]="Epic",
    ["unicorn tang"]="Epic",
    ["valentine eel"]="Epic",
    ["valentine pearl fish"]="Epic",
    ["vampire squid"]="Epic",
    ["voidlight deepfish"]="Epic",
    ["wild west crab"]="Epic",
    ["wintermaw wolfeel"]="Epic",
    ["wraithfin abyssal"]="Epic",
    ["yellowfin tuna"]="Epic",
    ["pyrafruit relic"]="Legendary",
    ["embercrux"]="Legendary",
    ["midnight star squid"]="Legendary",
    ["evolved enchant stone"]="Legendary",
    ["abyssal maw angler"]="Legendary",
    ["alligator snapper"]="Legendary",
    ["ancient pufferfish"]="Legendary",
    ["aquaceratops"]="Legendary",
    ["aurora butterfly fish"]="Legendary",
    ["aurora manatee"]="Legendary",
    ["azul crab"]="Legendary",
    ["axolotl"]="Legendary",
    ["baby fiery shark"]="Legendary",
    ["balloon shrimp"]="Legendary",
    ["bandit octopus"]="Legendary",
    ["biolumiscent octopus"]="Legendary",
    ["bitbreaker"]="Legendary",
    ["black tide shrimp"]="Legendary",
    ["blackhole sea dragon"]="Legendary",
    ["blossom jelly"]="Legendary",
    ["blue sea dragon"]="Legendary",
    ["blue shell crab"]="Legendary",
    ["blueflame ray"]="Legendary",
    ["brassmaw diver"]="Legendary",
    ["brimstone catfish"]="Legendary",
    ["bucket fish"]="Legendary",
    ["business crab"]="Legendary",
    ["captain pufferfish"]="Legendary",
    ["carrotfish"]="Legendary",
    ["chainfin chomper"]="Legendary",
    ["charon's chum"]="Legendary",
    ["cherry spearfish"]="Legendary",
    ["christmas penguin"]="Legendary",
    ["cloudy seal"]="Legendary",
    ["comet toad"]="Legendary",
    ["compass carp"]="Legendary",
    ["constellation kittyfish"]="Legendary",
    ["cosmic seahorse"]="Legendary",
    ["count inkula"]="Legendary",
    ["cousin tentacles"]="Legendary",
    ["cowboy octopus"]="Legendary",
    ["cryoclaw lobster"]="Legendary",
    ["crystal lancer"]="Legendary",
    ["crystal octopus"]="Legendary",
    ["crystal salamander"]="Legendary",
    ["cursedroot lobster"]="Legendary",
    ["cute dumbo"]="Legendary",
    ["cyberay"]="Legendary",
    ["deep sea crab"]="Legendary",
    ["diamond ring"]="Legendary",
    ["dotted stingray"]="Legendary",
    ["dream jelly"]="Legendary",
    ["drippy retro octopus"]="Legendary",
    ["easter pufferfish"]="Legendary",
    ["easter snail"]="Legendary",
    ["exorbound"]="Legendary",
    ["fish fossil"]="Legendary",
    ["flarebait angler"]="Legendary",
    ["flying manta"]="Legendary",
    ["frost crab"]="Legendary",
    ["frostbite bluefinn"]="Legendary",
    ["frozen tundra"]="Legendary",
    ["galactic pilotfish"]="Legendary",
    ["geode drifter"]="Legendary",
    ["geodeback sea turtle"]="Legendary",
    ["ghastly crab"]="Legendary",
    ["ghastly hermit crab"]="Legendary",
    ["giftback turtle"]="Legendary",
    ["gingerbread turtle"]="Legendary",
    ["glacierback sea turtle"]="Legendary",
    ["glasswing devil ray"]="Legendary",
    ["gourdgriped crab"]="Legendary",
    ["graveyard gator"]="Legendary",
    ["gumball crawler"]="Legendary",
    ["guttenfang"]="Legendary",
    ["halo fish"]="Legendary",
    ["hammerhead shark"]="Legendary",
    ["heart octopus"]="Legendary",
    ["heart walrus"]="Legendary",
    ["hyperjelly"]="Legendary",
    ["jellypad"]="Legendary",
    ["ketupat lobster"]="Legendary",
    ["kitefin fish"]="Legendary",
    ["lake sturgeon"]="Legendary",
    ["lined cardinal fish"]="Legendary",
    ["loggerhead turtle"]="Legendary",
    ["lumenray"]="Legendary",
    ["lumilotl"]="Legendary",
    ["lumina stinger"]="Legendary",
    ["magma crab"]="Legendary",
    ["magma piranha"]="Legendary",
    ["magmaquill pufferfish"]="Legendary",
    ["manoai statue fish"]="Legendary",
    ["manta ray"]="Legendary",
    ["matrix fish"]="Legendary",
    ["midnight stars squid"]="Legendary",
    ["neonite fish"]="Legendary",
    ["new years axolotl"]="Legendary",
    ["new years lobster"]="Legendary",
    ["nine tailed fish"]="Legendary",
    ["og snail"]="Legendary",
    ["outlaw seahorse"]="Legendary",
    ["pastel easter sawfish"]="Legendary",
    ["pizza clownfish"]="Legendary",
    ["polkadot party fish"]="Legendary",
    ["primal axolotl"]="Legendary",
    ["primal lobster"]="Legendary",
    ["prismatic nudibranch"]="Legendary",
    ["prismy seahorse"]="Legendary",
    ["prison lionfish"]="Legendary",
    ["pumpkin carved shark"]="Legendary",
    ["pumpkin jellyfish"]="Legendary",
    ["pumpkin stoneturtle"]="Legendary",
    ["radiant dolphin"]="Legendary",
    ["red rose"]="Legendary",
    ["reindeer shark"]="Legendary",
    ["retro crocodile"]="Legendary",
    ["rocky scorpion"]="Legendary",
    ["ruby"]="Legendary",
    ["runic axolotl"]="Legendary",
    ["runic lobster"]="Legendary",
    ["s.w.a.t soldier fish"]="Legendary",
    ["sacred guardian squid"]="Legendary",
    ["sailor crab"]="Legendary",
    ["saw fish"]="Legendary",
    ["sheriff lobster"]="Legendary",
    ["slender lobster"]="Legendary",
    ["snorkel sturgeon"]="Legendary",
    ["star snail"]="Legendary",
    ["starbell angler"]="Legendary",
    ["starbloom jelly"]="Legendary",
    ["strawberry seahorse"]="Legendary",
    ["strippled seahorse"]="Legendary",
    ["studded jellyfish"]="Legendary",
    ["sunbather manta ray"]="Legendary",
    ["sunfang nautilus"]="Legendary",
    ["sunfire carp"]="Legendary",
    ["synodontis"]="Legendary",
    ["teacup puffer"]="Legendary",
    ["temple spokes tuna"]="Legendary",
    ["teslacoil octopus"]="Legendary",
    ["thresher shark"]="Legendary",
    ["thundercrest ray"]="Legendary",
    ["thunderhead cuttlefish"]="Legendary",
    ["thunderstorm jelly"]="Legendary",
    ["tidecrest dolphin"]="Legendary",
    ["trav grupper"]="Legendary",
    ["treasure crab"]="Legendary",
    ["tree horse"]="Legendary",
    ["twinkle star jelly"]="Legendary",
    ["twinkleclaw"]="Legendary",
    ["valentine lion fish"]="Legendary",
    ["voltveil ray"]="Legendary",
    ["walrus bride"]="Legendary",
    ["walrus gentlemen"]="Legendary",
    ["winged seahorse"]="Legendary",
    ["wizard stingray"]="Legendary",
    ["abyr squid"]="Mythic",
    ["abyss seahorse"]="Mythic",
    ["aetherhorn charger"]="Mythic",
    ["ancient relic crocodile"]="Mythic",
    ["ancient squid"]="Mythic",
    ["armor catfish"]="Mythic",
    ["astral kelpie"]="Mythic",
    ["astronaut manatee"]="Mythic",
    ["ax-0tl"]="Mythic",
    ["baby maya fish"]="Mythic",
    ["bashfin shark"]="Mythic",
    ["bioluminescent manta ray"]="Mythic",
    ["blob fish"]="Mythic",
    ["bloodborn ravanger"]="Mythic",
    ["bottlenose bonanza"]="Mythic",
    ["boulder buddy"]="Mythic",
    ["cactus spearfish"]="Mythic",
    ["cavern dweller"]="Mythic",
    ["cerulean lurker"]="Mythic",
    ["choco shark"]="Mythic",
    ["cindering reefback"]="Mythic",
    ["circuit shark"]="Mythic",
    ["classic ufo turtle"]="Mythic",
    ["coral manta ray"]="Mythic",
    ["cosmic blobfish"]="Mythic",
    ["cosmic hammerhead shark"]="Mythic",
    ["cow narwhale"]="Mythic",
    ["crocodile"]="Mythic",
    ["dark pumpkin appafish"]="Mythic",
    ["dawnflare crab"]="Mythic",
    ["deepsea flying fish"]="Mythic",
    ["deepsea leech"]="Mythic",
    ["dollfin belle"]="Mythic",
    ["dr. plagueapus"]="Mythic",
    ["easter blobfish"]="Mythic",
    ["f-15h"]="Mythic",
    ["festive dolphin"]="Mythic",
    ["flatheaded whale shark"]="Mythic",
    ["fossilized shark"]="Mythic",
    ["frankenstein longsnapper"]="Mythic",
    ["freakshow clownfish"]="Mythic",
    ["frostborn cataclypse"]="Mythic",
    ["frostbound oracle"]="Mythic",
    ["frostbreaker whale"]="Mythic",
    ["frostglass mako shark"]="Mythic",
    ["frostglow globe jelly"]="Mythic",
    ["frostshell turtle"]="Mythic",
    ["frostveil ray"]="Mythic",
    ["gingerbread shark"]="Mythic",
    ["goblin shark"]="Mythic",
    ["groveback hermit"]="Mythic",
    ["guppyfish"]="Mythic",
    ["hallowbloom hammerhead"]="Mythic",
    ["hammerhead mummy"]="Mythic",
    ["hawks turtle"]="Mythic",
    ["heart dolphin"]="Mythic",
    ["hermit crab"]="Mythic",
    ["hybodus shark"]="Mythic",
    ["icy swordfish"]="Mythic",
    ["jammerhead shark"]="Mythic",
    ["ketupat sea turtle"]="Mythic",
    ["ketupat swordfish"]="Mythic",
    ["komodo dragon"]="Mythic",
    ["korblox shark"]="Mythic",
    ["linked sword fish"]="Mythic",
    ["loving shark"]="Mythic",
    ["luminous fish"]="Mythic",
    ["lunar koi"]="Mythic",
    ["magma ptychodus"]="Mythic",
    ["magma shark"]="Mythic",
    ["magma swordfish"]="Mythic",
    ["mammoth appafish"]="Mythic",
    ["mediclaw"]="Mythic",
    ["misty sword fish"]="Mythic",
    ["moonstrider turtle"]="Mythic",
    ["mr. bubbles"]="Mythic",
    ["necromanta"]="Mythic",
    ["new years seahorse"]="Mythic",
    ["new years whale shark"]="Mythic",
    ["nutcracker ray"]="Mythic",
    ["opalshell snail"]="Mythic",
    ["pailatee"]="Mythic",
    ["parasitic mutant shark"]="Mythic",
    ["phantom goblin shark"]="Mythic",
    ["pinata crab"]="Mythic",
    ["pinata squid"]="Mythic",
    ["pirate sailfish"]="Mythic",
    ["plasma serpent"]="Mythic",
    ["plasma shark"]="Secret",
    ["postmaster koi"]="Mythic",
    ["primordial octopus"]="Mythic",
    ["prisoner fish"]="Mythic",
    ["pumpkin ray"]="Mythic",
    ["purranormal"]="Mythic",
    ["pyroclast stonefish"]="Mythic",
    ["rose bouquet"]="Mythic",
    ["rose swordfish"]="Mythic",
    ["runebound crocodile"]="Mythic",
    ["runic abyssal shark"]="Mythic",
    ["runic sea crustacean"]="Mythic",
    ["runic squid"]="Mythic",
    ["rustborne shark"]="Mythic",
    ["sapphire octopus"]="Mythic",
    ["sea crustacean"]="Mythic",
    ["sharp one"]="Mythic",
    ["sheriff sawfish"]="Mythic",
    ["silly easter duck"]="Mythic",
    ["solar koi"]="Mythic",
    ["solarflare koi"]="Mythic",
    ["solwyrm"]="Mythic",
    ["spectral seamoth"]="Mythic",
    ["spfin shark"]="Mythic",
    ["sporeback sturgeon"]="Mythic",
    ["starbloom manta"]="Mythic",
    ["starlight manta ray"]="Mythic",
    ["starry night shark"]="Mythic",
    ["starry nights sawfish"]="Mythic",
    ["steampunk diver"]="Mythic",
    ["steamwork sawfish"]="Mythic",
    ["stormbulb dolphin"]="Mythic",
    ["stormcaller hammerhead"]="Mythic",
    ["stormfrill axolotl"]="Mythic",
    ["sunpiercer swordfish"]="Mythic",
    ["taco fish"]="Mythic",
    ["talon's blob fish"]="Mythic",
    ["thunder manta ray"]="Mythic",
    ["thunder squid"]="Mythic",
    ["tombweeper"]="Mythic",
    ["toytech angler"]="Mythic",
    ["tralalero tralala"]="Mythic",
    ["velastra"]="Mythic",
    ["whaleware"]="Mythic",
    ["runic enchant stone"]="Secret",
    ["1x1x1x1 comet shark"]="Secret",
    ["1x1x1x1 shark"]="Secret",
    ["ancient lochness monster"]="Secret",
    ["ancient magma whale"]="Secret",
    ["ancient whale"]="Secret",
    ["ashen kingfish"]="Secret",
    ["astrelle"]="Secret",
    ["aurelion"]="Secret",
    ["blob shark"]="Secret",
    ["blocky lochness monster"]="Secret",
    ["bloodmoon whale"]="Secret",
    ["bone whale"]="Secret",
    ["bonemaw tyrant"]="Secret",
    ["broken heart nessie"]="Secret",
    ["caeruleum razerback"]="Secret",
    ["caustic maw"]="Secret",
    ["colossal shipwreck crab"]="Secret",
    ["coral reaper"]="Secret",
    ["coral whale"]="Secret",
    ["cosmic mutant shark"]="Secret",
    ["cryoshade glider"]="Secret",
    ["crystal crab"]="Secret",
    ["crystal goliath"]="Secret",
    ["cursed kraken"]="Secret",
    ["dark megalodon"]="Secret",
    ["dawnbringer betta"]="Secret",
    ["dead zombie shark"]="Secret",
    ["deepsea monster axolotl"]="Secret",
    ["depthseeker ray"]="Secret",
    ["disco frogalloon"]="Secret",
    ["eerie shark"]="Secret",
    ["elemental tempestray"]="Secret",
    ["elparty gran maja"]="Secret",
    ["elpirate gran maja"]="Secret",
    ["elretro gran maja"]="Secret",
    ["elshark gran maja"]="Secret",
    ["emerald winter whale"]="Secret",
    ["flame tyrant"]="Secret",
    ["frostborn shark"]="Secret",
    ["frostmoon whale"]="Secret",
    ["ghost shark"]="Secret",
    ["ghost worm fish"]="Secret",
    ["giant squid"]="Secret",
    ["gigabyte"]="Secret",
    ["glacial serpent"]="Secret",
    ["gladiator shark"]="Secret",
    ["great christmas whale"]="Secret",
    ["great whale"]="Secret",
    ["icebreaker whale"]="Secret",
    ["jellybeam"]="Secret",
    ["ketupat whale"]="Secret",
    ["king crab"]="Secret",
    ["king jelly"]="Secret",
    ["krampus shark"]="Secret",
    ["leviathan"]="Secret",
    ["lochness monster"]="Secret",
    ["love nessie"]="Secret",
    ["machodon"]="Secret",
    ["megalodon"]="Secret",
    ["midnight blue wildes shark"]="Secret",
    ["monster shark"]="Secret",
    ["moonwake ray"]="Secret",
    ["mosasaur shark"]="Secret",
    ["mr money bags"]="Secret",
    ["mutant runic koi"]="Secret",
    ["oathbreaker dragonfish"]="Secret",
    ["oathkeeper dragonfish"]="Secret",
    ["orca"]="Secret",
    ["panther eel"]="Secret",
    ["pelagon"]="Secret",
    ["phantom dead zombie shark"]="Secret",
    ["pirate megalodon"]="Secret",
    ["pressurized king crab"]="Secret",
    ["pyrocoil"]="Secret",
    ["queen crab"]="Secret",
    ["rainbow comet shark"]="Secret",
    ["riftborn arowana"]="Secret",
    ["robot kraken"]="Secret",
    ["scare"]="Secret",
    ["scorching veinmaw"]="Secret",
    ["shellshock x"]="Secret",
    ["skeleton narwhal"]="Secret",
    ["sky blue talon shark"]="Secret",
    ["soulveil koi"]="Secret",
    ["spiritborn axolotl"]="Secret",
    ["starglass guardian"]="Secret",
    ["starry night whale"]="Secret",
    ["steamforged whale"]="Secret",
    ["stormshell brute"]="Secret",
    ["strawberry choc megalodon"]="Secret",
    ["strawberry orca"]="Secret",
    ["sunken hadalith"]="Secret",
    ["sweettooth gourdling"]="Secret",
    ["talon serpent"]="Secret",
    ["thin armor shark"]="Secret",
    ["two-headed shark"]="Secret",
    ["velobyte"]="Secret",
    ["vineyard kraken"]="Secret",
    ["viridis lurker"]="Secret",
    ["wild serpent"]="Secret",
    ["winter frost shark"]="Secret",
    ["wintertusk mammofin"]="Secret",
    ["worm fish"]="Secret",
    ["zombie megalodon"]="Secret",
    ["zombie shark"]="Secret",
    ["astralune"]="Forgotten",
    ["cenobyte.exe"]="Forgotten",
    ["cerulean dragon"]="Forgotten",
    ["crimson dreadtusk"]="Forgotten",
    ["crystalline behemoth"]="Forgotten",
    ["elemental hydra"]="Forgotten",
    ["everbloom"]="Forgotten",
    ["fluorivane"]="Forgotten",
    ["frostbite leviathan"]="Forgotten",
    ["iridesca"]="Forgotten",
    ["mawsoleum"]="Forgotten",
    ["overlord hydra"]="Forgotten",
    ["ragnarex"]="Forgotten",
    ["sea eater"]="Forgotten",
    ["seraphyrion"]="Forgotten",
    ["soulwake express"]="Forgotten",
    ["thunderzilla"]="Forgotten",
    ["trench warden"]="Forgotten",
}
local iwakPalette = {
    Common=Color3.fromRGB(255,255,255),
    Uncommon=Color3.fromRGB(255,244,150),
    Rare=Color3.fromRGB(125,205,255),
    Epic=Color3.fromRGB(190,125,255),
    Legendary=Color3.fromRGB(218,165,32),
    Mythic=Color3.fromRGB(255,65,65),
    Secret=Color3.fromRGB(0,221,176),
    Forgotten=Color3.fromRGB(0,0,0)
}
local function iwakRarity(name)
    local clean = name:gsub("<[^>]*>",""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if iwakCatalog[clean] then return iwakCatalog[clean] end
    local best, length = nil, 0
    for base, rarity in pairs(iwakCatalog) do
        if #base > length and #clean > #base and clean:sub(-#base-1) == " " .. base then
            best, length = rarity, #base
        end
    end
    return best
end
local crossSource = {}
local function addToast(payload)
    if not active then return end
    local fromChat = type(payload) == "table" and payload.source == "chat"
    local capturedName = fromChat and payload.name or I.Text
    local capturedImage = fromChat and "" or (image and image:IsA("ImageLabel") and image.Image or "")
    local now = os.clock()
    local key = capturedName:lower():gsub("%s+", " ")
    local previous = crossSource[key]
    local source = fromChat and "chat" or "notification"
    if previous and previous.source ~= source and now-previous.at < 1.2 then return end
    crossSource[key] = {source=source,at=now}
    for oldKey, record in pairs(crossSource) do
        if now-record.at > 4 then crossSource[oldKey] = nil end
    end
    task.defer(function()
        if not active then return end
        local name = capturedName:gsub("%s*%([^()]*kg%)%s*$", "")
        if name == "" then return end
        local rarity = iwakRarity(name)
        local color = iwakPalette[rarity] or Color3.fromRGB(195,200,210)
        local isForgotten = rarity == "Forgotten"
        if not rarity then print("[IKI IWAK] RARITY_UNKNOWN | " .. name) end
        order += 1
        local row = Instance.new("Frame")
        row.Name = "Catch"
        row.LayoutOrder = order
        row.Size = UDim2.new(1,-4,0,32)
        row.BackgroundColor3 = isForgotten and Color3.fromRGB(235,239,245) or Color3.fromRGB(28,40,53)
        row.BackgroundTransparency = isForgotten and 0 or 0.18
        row.BorderSizePixel = 0
        row.Parent = stack
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0,5)
        corner.Parent = row
        local border = Instance.new("UIStroke")
        border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        border.Color = color
        border.Thickness = 1.5
        border.Parent = row
        local text = Instance.new("TextLabel")
        text.BackgroundTransparency = 1
        text.Position = UDim2.fromOffset(10,0)
        text.Size = UDim2.new(1,-57,1,0)
        text.TextColor3 = isForgotten and Color3.fromRGB(30,35,45) or Color3.fromRGB(250,250,255)
        text.Font = Enum.Font.Gotham
        text.TextSize = 17
        text.TextWrapped = true
        text.TextStrokeTransparency = 1
        text.RichText = true
        text.Text = 'iki iwak : <font color="#' .. color:ToHex() .. '">' .. escape(name) .. '</font>'
        text.Parent = row
        local icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        icon.AnchorPoint = Vector2.new(1,0.5)
        icon.Position = UDim2.new(1,-9,0.5,0)
        icon.Size = UDim2.fromOffset(30,30)
        icon.ScaleType = Enum.ScaleType.Fit
        icon.Image = capturedImage
        icon.Parent = row
        table.insert(rows,row)
        while #rows > 10 do table.remove(rows,1):Destroy() end
        task.delay(3,function()
            if not active then return end
            local index = table.find(rows,row)
            if index then table.remove(rows,index) row:Destroy() end
        end)
        print("[IKI IWAK17] SHOW | " .. name .. " | source=" .. source)
    end)
end
local function finish()
    if not active then return end
    active = false
    for _, c in ipairs(connections) do c:Disconnect() end
    pcall(function() D.Visible = originalVisible end)
    ui:Destroy()
    hub.stopToast = nil
    iwakStatus.Text = "Status: NONAKTIF"
    hub.log("IKI IWAK","Nonaktif. Visibilitas notifikasi bawaan dipulihkan.")
end
hub.stopToast = finish
iwakStatus.Text = "Status: AKTIF"
table.insert(connections,I:GetPropertyChangedSignal("Text"):Connect(addToast))

-- Live chat only. No replay of existing chat history; no scoring or web delivery.
local highRarity = {Legendary=true,Mythic=true,Secret=true,Forgotten=true}
local recentChat = {}
local function ownName(sender)
    if sender == P.Name then return true end
    if sender ~= P.DisplayName then return false end
    local matches = 0
    for _, candidate in ipairs(game:GetService("Players"):GetPlayers()) do
        if candidate.Name == sender or candidate.DisplayName == sender then matches += 1 end
    end
    return matches == 1
end
local function readLiveChat(message)
    if not active then return end
    local text = tostring(message.Text or ""):gsub("<[^>]*>", ""):gsub("&amp;", "&")
    local sender, details = text:match("^%s*(.-)%s+obtained%s+(.+)%s+with%s+a%s+1%s+in%s+")
    if not sender or not ownName(sender) then return end
    details = details:gsub("^an%s+", ""):gsub("^a%s+", "")
    local name = details:gsub("%s*%([^()]*kg%)%s*$", "")
    if not highRarity[iwakRarity(name)] then return end
    local now = os.clock()
    if recentChat[text] and now-recentChat[text] < 0.4 then return end
    recentChat[text] = now
    for key, at in pairs(recentChat) do if now-at > 2 then recentChat[key] = nil end end
    addToast({source="chat",name=details})
    print("[IKI IWAK] CHAT_HIGH | " .. name)
end
local chatOK, chatError = pcall(function()
    local service = game:GetService("TextChatService")
    table.insert(connections,service.MessageReceived:Connect(function(message)
        -- Reject ordinary player-authored chat masquerading as a catch announcement.
        if message.TextSource ~= nil then return end
        readLiveChat(message)
    end))
end)
if chatOK then hub.log("IKI IWAK","Pembaca chat sistem baru terpasang; penerimaan pesan game masih perlu uji.")
else hub.log("IKI IWAK","Pembaca chat gagal: " .. tostring(chatError)) end

table.insert(connections,D:GetPropertyChangedSignal("Visible"):Connect(function()
    if active and D.Visible then D.Visible = false end
end))
D.Visible = false
hub.log("IKI IWAK","Aktif hingga NONAKTIFKAN, STOP SEMUA, atau X. Maksimal 10 baris.")
end
iwakStart.Activated:Connect(licenseGuard.guard(startIwak))
iwakStop.Activated:Connect(licenseGuard.guard(function() if hub.stopToast then hub.stopToast() end end))

end

-- Embedded modules: UI integration only. Existing delivery and timing logic retained.
do
local loggerPage=pages["Logger DNA"]
local info=label(loggerPage,"Logger DNA s74 VPS. Klik BUKA LOGGER untuk memuat kontrol. Koneksi dan Kirim tetap diaktifkan manual. Jangan jalankan logger lain bersamaan.",12,110)
local open=make("TextButton",{Text="BUKA LOGGER",Position=UDim2.fromOffset(8,135),Size=UDim2.fromOffset(220,38),BackgroundColor3=purple,TextColor3=white,Font=Enum.Font.Gotham,TextSize=14},loggerPage)
local loaded=false
local function runLogger(host)
-- DNA s74 VPS TEST: trace existing Common-Epic PetFishing path, no new listener.
-- Root cause of missing pet scores is NOT yet established; this is an instrumented candidate.
-- Keeps s73 rarity catalog, native Big/Shiny, timing policies and VPS queue namespace.
-- High rarity obtained route unchanged. No historical replay. Stop the old sender before loading.
-- Original base notes follow:
-- DNA s73 VPS CANDIDATE for https://dna-panda.duckdns.org ONLY.
-- Prepared after VPS staging passed. LIVE HTTPS ingest has NOT been tested.
-- DO NOT EXECUTE/SEND until the VPS server rollout is confirmed.
-- Separate VPS settings/outbox/archive namespace. Never imports or replays local/old jobs.
-- Native Big reader and archive button are retained from the local s73 base.
-- Previous local-build notes below describe its provenance, not endpoint permissions.
-- New button/confirmation has NOT been runtime-tested. Native Big reader unchanged from proven s73.
-- Use with connection+send OFF; verifies archive copies; pending retained; no replay/deletion.
-- DNA s73 LOCAL TEST CANDIDATE: native game-name Big for remote Common-Epic.
-- Not runtime-tested. Keep s72 as fallback. No production/VPS changes.
-- Scope: same existing remote events and metadata, native GetItemName(record,catalog).
-- Legendary-Forgotten obtained-text route is unchanged; explicit Big/Shiny prefixes retained.
-- No inventory lookup/matching, replay, guessed weight formula, historical scoring changes.
-- s72 archive and delivery safeguards retained. Missing/ambiguous catalog => Big unknown.
-- Never run two sending loggers. Unsaved memory in an old instance cannot be recovered here.
local FISH_RARITY = {}

-- Catalog exported 29 Nov 2026; Panther Eel explicitly overridden to Secret.
local FISH_GROUPS = {
    Common = [[
arcade tuna
ash basslet
asteroid fish
azure damsel
beanie leedsicheye
blueface sunfish
blushfin
boa angelfish
boar fish
boned arrowhead fish
brinehead fish
cactus fish
candy corn fish
charged isopod
cindersail
classic bass
classic goldfish
clownfish
coconut dotty
cold blue vinny
conspi angelfish
copperbite
coral
corazon damsel
cosmic seastar
cozy carp
cracked egg fish
crescentfin
crimsonfin goby
crowned hadal coffinfish
crystal rockfish
dead fish
desert tailfish
dusty falunder fish
easter leaf fish
easter swimmer
electric eel
elegant eel
elf guppy
emerald herring
fade tang
festive goby
floaty damsel
frostspine hake
frozen tang
galactic moonfish
gingerbread tang
gold bass
goofy santa fish
herring fish
hoola hoop bass
icecap runner
icey pufferfish
icy fish
jennifer dottyback
lava salmon
lava sharpshead
leaf fin
lettuce
magma tail fish
masked angelfish
minnow miner
mistletoe damsel
mossy vampire fish
mummified minnow
nebble fish
neon tang
new years clownfish
new years goby
night glider fish
nighthorn
nimbus guppy
obsidian prawn
old boot
orangy goby
pastel egg pufferfish
pastel rainbow sardine
patriot tang
peach bubbler
peach clownfish
pendulum ray
pixel puffer
pumpkin guppy
purp blisfish
pygmy goby
red velvet guppy
reef bluefish
reef chromis
reindeer fish
reindeer guppy
runic wispeye
sail tang
santa guppy
silver skydart
skeleton fish
skunk tilefish
slipstream fish
sona fin fish
specked butterfly
spectral chimera
spooky peafish
sprinkle fish
sprinkle wrinkfish
starback angler
starback tang
strawberry dotty
striped beakfish
stripped straw hat fish
sunband fish
sunny beakfish
sunset shrimp
temple parrotfish
tiny retro moonfish
tomato
tortilla
trench gulpe
turbo catfish
unknown fish
vintage blue tang
violet divafish
volcanic basslet
watanabei angelfish
waveback fish
white tang
yellowstate angelfish
zapfish
zoster butterfly
    ]],
    Uncommon = [[
abracagoldfish
abyshorn fish
abyssal whisker
abyssjaw
ancient arapaima
angry rocky
arowana
asteroid
azure reef crab
baby shrimp
banded butterfly
bandit angelfish
beach ball
birthday betta
blackcap basslet
bleekers damsel
blockmine fish
blue-banded goby
bluefin eel
bluehood nautilus
blumato clownfish
blushwave
boltback fish
boltfin coelacanth
bowtie blobby
brassfin minnow
buildersclub fish
bytebug
cactus dorey
cactus pufferfish
candy butterfly
candy corn eel
candy sunfish
cantelope puffer
carrot fish
chill santa fish
christmas wreath fish
classic dorhey tang
clay reef fish
coal tang
coinchomp
conch shell
copperback shrimp
copperband butterfly
cosmic tailfish
crater fish
crown
curious garfish
cypress ratua
dark eel
dead scary clownfish
dewdrop tetra
doober fish
drippy tucanare
duckling fish
easter bunny fish
eerie fish
everblaze
festive salmon
fire goby
flame angelfish
flat fish
flying cavern fish
flying fish
foxtrot koanfish
frostfin
frozen clownfish
gar fish
ghost spiralfish
ghost whitefin
gingerbread clownfish
gingerbread fish
gingerbread starfish
glacierfin snapper
glass lancetfish
glitter bunnyfish
gold
golden butterfly fish
green gillfish
gummy fish
happy sunfish
hibiscus chromis
holiday guppy plushie
jewel tang
jingle bells fish
ketupat fish
lady luminelle
lava butterfly
lava sharptooth
lava tailfish
lifeguard longfish
lion fish
longspine dory
loving tang
magma goby
metal
mistle toe fish
mistle toe seahorse
molten parrotfish
moonfish
necro slime
nightfang
northfin helper
orange basslet
ornament fish
painted egg fish
peach tailfish
peach tuna
pilot fish
pink crystal eel
pink smith damsel
prismari
prismatic cucumber
pumpkin butterfly fish
pumpkin phantom
purple razorback
racoon butterfly fish
rainy dumbo
rattlefin
red goatfish
red snapper
reef minnow
retro crab
retro slitherfish
riftfin
rippleveil
rockfish
sail fish
sailor's bluefish
salmon
sand eel
scary clownfish
scissortail dartfish
scorebite piranha
sea shell
sea urchin
seahorse fish
shrimp goby
silver tuna
slurpfish chromis
smarty mcfish
snowflake puffer fish
sophisticated angler
spotted lantern fish
spyderware
starback catfish
stonebelly fish
stormy dumbo
sunfin spinefish
sunstripe reef fish
supply barrel
surfboard cardinal
swordfish
tempest stonefish
thinkler fish
tricolore butterfly
tumbleweed eel
turqoi backfin
vintage damsel
viperfish
void eel
wahoo
water snake
whispering beta
white clownfish
wing parrotfish
winter sweater redfin
witch fish
yello damselfish
yellow spinefin
zapfin fish
zebra snakehead
    ]],
    Rare = [[
alienhead squid
amethyst snapper
ancient crawler
antique cup
antique watch
ashen seahorse
aurora grouper
aurora starfish
baby pumpkin shark
ballina angelfish
barracuda fish
berry batterfish
bloopet
bone
boney eel
builderman guppy
burlap bass
cabana-cuda
catfish
charmed tang
chocolate fish
christmas light carp
christmastree longnose
cinderplate coelacanth
classic dumbo
classic glass octopus
classic piranha
cloudsdriller
cloudy clown fish
comet stone
coney fish
cosmic bass
cow moonfish
crimson piranha
crystal oni fish
cute octopus
dark tentacle
darwin clownfish
dawnblaze koi
deep sea diving helmet
deep sea eel
desert snail
dusty horseshoe crab
easter duckling
easter flower fish
emberfin pike
energyore garp
finny present
flowery fish
flying hearts
football
forever forehead
freshwater piranha
frog
frostwhisker
gamepad clownfish
ghostlight oarfish
gilded giant isopod
gingerbread fish plushie
glacial fangtooth
glowstone seaslug
golden drill fish
grumpy angler
guest guppy
guest pufferfish
gumball whale
holiday turtle plushie
horseshoe crab
icefang angler
icy depths koi
jellyfin
jellyfish
jinglefin
jolly crab
kau cardinal
ketupat slug
king mackerel
king swirl pufferfish
korean angelfish
liar nose fish
lightning grouper
luminous thornyhead
lunar crescent fish
magma eel
magma smeltfish
magma tuna
maze angelfish
melting minnow
moonribbon
mossy fishlet
orange octopus
parachute betta
parrot blopfish
parrot fish
pastel guppie
patchwork guppy
pearl
peppermint fish
phantail betta
pirate blue lobster
pizza slice
power jelly
pumpkin hermit crab
radiant catfish
radioactive longfish
red urchin
retro viper angler
rockform cardinal
rubber ducky
runic grouper
saturnpuff
scaly parrot fish
scarrock mudfish
sea anemone
sheepshead fish
snappy tooth fish
solpuff
sparkly eel
spine eel
spotted grouper
starfish
steelfin marlin
strawberry fish
striped retro fish
sunglass snapper
swirl crab cake
toothy fish
tourist tang
traffic cone fish
tree frog
tropical doober fish
tumbleweed
turboclub manfish
vineback pike
violet frog
viperangler fish
volsail tang
willowray
witch koi fish
zebra striped fish
    ]],
    Epic = [[
alien dumbo
alien guppy
angelic highschool walrus
angler fish
angrylion fish
astra damsel
aurora narwhal
banditfish
basalt ghost shark
blobby shieldfish
block fish
blocky octopus
bloodlight anglerfish
blue lobster
blue moonfish
bodyswap jellyfish
brighteyes guppy
bumblebee grouper
cabana carp
cactus piranha
cactus turtle
cake turtle
candycane lobster
carrot eel
cavern toad
chocolate bunny fish
chrome tuna
classic angler
classy snowfish
clawfetti crab
cloudswimmer
copperscale seahorse
cosmic jellyfish
cow clownfish
cozy narwhal plushie
cracked egg jellyfish
crimson octopus
crimson stream eel
crystal pufferfish
crystalized crab
cupid octopus
cutlass runner
cutsie fish
dead spooky koi fish
deepblue lion fish
deepsea dweller
deepsea piranha
desert frog
disco party puffer
dogfish
domino damsel
dorhey tang
drip walrus
duskleaf puffer
easter eel
emberback spider crab
enchant stone
enchanted angelfish
enchanted turtle
expensive chain
fangtooth
festive pufferfish
firecoal damsel
flashfin swordfish
frankenpuffer
friendly lobster
fulgur naso
gamefin marlin
gilded bonepiercer
gingerbread crab
gingerbread ray
glacier bass
glowcap hermit
glowspore toad
golden bonefish
goldmask tetra
goliath tiger
greenbee grouper
helios wrasse
holiday angler plushie
home run starfish
hyper eel
infernal claw
iron domefin
jester pufferfish
ketupat tailfish
king frog
lava lamp jelly
lavafin tuna
lobster
longboard boxfish
longnose butterfly
loungehorn cowfish
lovtopus
magic tang
magma pufferfish
magmajaw
maroon butterfly
midnight whiskerfish
monk fish
moonlit beakfish
moorish idol
narwhal
new years grouper
new years jellyfish
new years pufferfish
nightshade fangtooth
octovisor
offshore herald
orange striped squid
outrageous celebrity fish
panther grouper
peppermint spike
petalfish
phosphor jellyfish
pink dolphin
pirate dreadfin
pirate starfish
pocyfied tetra
poolside nautilus
princess pufferfish
pufferfish
pumpkin angler fish
purple retro squid
rainy koi
red fedora fish
retro burger fish
ripplefin
sapphyra
scorehorse
scoria stone crab
seaweed pufferfish
shedletsky guppy
sheriff badge
skeleton angler fish
spear guardian
spooky koi fish
starjam tang
starlight crab
starlight scampi
strawberry pufferfish
studded dolphin
sundial tuna
sushi cardinal
thunder clam
toadstool puffer
toxic jellyfish
toxic needlefish
toxic prospector
unicorn tang
valentine eel
valentine pearl fish
vampire squid
voidlight deepfish
wild west crab
wintermaw wolfeel
wraithfin abyssal
yellowfin tuna
    ]],
    Legendary = [[
pyrafruit relic
embercrux
midnight star squid
evolved enchant stone
abyssal maw angler
alligator snapper
ancient pufferfish
aquaceratops
aurora butterfly fish
aurora manatee
azul crab
axolotl
baby fiery shark
balloon shrimp
bandit octopus
biolumiscent octopus
bitbreaker
black tide shrimp
blackhole sea dragon
blossom jelly
blue sea dragon
blue shell crab
blueflame ray
brassmaw diver
brimstone catfish
bucket fish
business crab
captain pufferfish
carrotfish
chainfin chomper
charon's chum
cherry spearfish
christmas penguin
cloudy seal
comet toad
compass carp
constellation kittyfish
cosmic seahorse
count inkula
cousin tentacles
cowboy octopus
cryoclaw lobster
crystal lancer
crystal octopus
crystal salamander
cursedroot lobster
cute dumbo
cyberay
deep sea crab
diamond ring
dotted stingray
dream jelly
drippy retro octopus
easter pufferfish
easter snail
exorbound
fish fossil
flarebait angler
flying manta
frost crab
frostbite bluefinn
frozen tundra
galactic pilotfish
geode drifter
geodeback sea turtle
ghastly crab
ghastly hermit crab
giftback turtle
gingerbread turtle
glacierback sea turtle
glasswing devil ray
gourdgriped crab
graveyard gator
gumball crawler
guttenfang
halo fish
hammerhead shark
heart octopus
heart walrus
hyperjelly
jellypad
ketupat lobster
kitefin fish
lake sturgeon
lined cardinal fish
loggerhead turtle
lumenray
lumilotl
lumina stinger
magma crab
magma piranha
magmaquill pufferfish
manoai statue fish
manta ray
matrix fish
midnight stars squid
neonite fish
new years axolotl
new years lobster
nine tailed fish
og snail
outlaw seahorse
pastel easter sawfish
pizza clownfish
polkadot party fish
primal axolotl
primal lobster
prismatic nudibranch
prismy seahorse
prison lionfish
pumpkin carved shark
pumpkin jellyfish
pumpkin stoneturtle
radiant dolphin
red rose
reindeer shark
retro crocodile
rocky scorpion
ruby
runic axolotl
runic lobster
s.w.a.t soldier fish
sacred guardian squid
sailor crab
saw fish
sheriff lobster
slender lobster
snorkel sturgeon
star snail
starbell angler
starbloom jelly
strawberry seahorse
strippled seahorse
studded jellyfish
sunbather manta ray
sunfang nautilus
sunfire carp
synodontis
teacup puffer
temple spokes tuna
teslacoil octopus
thresher shark
thundercrest ray
thunderhead cuttlefish
thunderstorm jelly
tidecrest dolphin
trav grupper
treasure crab
tree horse
twinkle star jelly
twinkleclaw
valentine lion fish
voltveil ray
walrus bride
walrus gentlemen
winged seahorse
wizard stingray
    ]],
    Mythic = [[
abyr squid
abyss seahorse
aetherhorn charger
ancient relic crocodile
ancient squid
armor catfish
astral kelpie
astronaut manatee
ax-0tl
baby maya fish
bashfin shark
bioluminescent manta ray
blob fish
bloodborn ravanger
bottlenose bonanza
boulder buddy
cactus spearfish
cavern dweller
cerulean lurker
choco shark
cindering reefback
circuit shark
classic ufo turtle
coral manta ray
cosmic blobfish
cosmic hammerhead shark
cow narwhale
crocodile
dark pumpkin appafish
dawnflare crab
deepsea flying fish
deepsea leech
dollfin belle
dr. plagueapus
easter blobfish
f-15h
festive dolphin
flatheaded whale shark
fossilized shark
frankenstein longsnapper
freakshow clownfish
frostborn cataclypse
frostbound oracle
frostbreaker whale
frostglass mako shark
frostglow globe jelly
frostshell turtle
frostveil ray
gingerbread shark
goblin shark
groveback hermit
guppyfish
hallowbloom hammerhead
hammerhead mummy
hawks turtle
heart dolphin
hermit crab
hybodus shark
icy swordfish
jammerhead shark
ketupat sea turtle
ketupat swordfish
komodo dragon
korblox shark
linked sword fish
loving shark
luminous fish
lunar koi
magma ptychodus
magma shark
magma swordfish
mammoth appafish
mediclaw
misty sword fish
moonstrider turtle
mr. bubbles
necromanta
new years seahorse
new years whale shark
nutcracker ray
opalshell snail
pailatee
parasitic mutant shark
phantom goblin shark
pinata crab
pinata squid
pirate sailfish
plasma serpent
plasma shark
postmaster koi
primordial octopus
prisoner fish
pumpkin ray
purranormal
pyroclast stonefish
rose bouquet
rose swordfish
runebound crocodile
runic abyssal shark
runic sea crustacean
runic squid
rustborne shark
sapphire octopus
sea crustacean
sharp one
sheriff sawfish
silly easter duck
solar koi
solarflare koi
solwyrm
spectral seamoth
spfin shark
sporeback sturgeon
starbloom manta
starlight manta ray
starry night shark
starry nights sawfish
steampunk diver
steamwork sawfish
stormbulb dolphin
stormcaller hammerhead
stormfrill axolotl
sunpiercer swordfish
taco fish
talon's blob fish
thunder manta ray
thunder squid
tombweeper
toytech angler
tralalero tralala
velastra
whaleware
    ]],
    Secret = [[
runic enchant stone
1x1x1x1 comet shark
1x1x1x1 shark
ancient lochness monster
ancient magma whale
ancient whale
ashen kingfish
astrelle
aurelion
blob shark
blocky lochness monster
bloodmoon whale
bone whale
bonemaw tyrant
broken heart nessie
caeruleum razerback
caustic maw
colossal shipwreck crab
coral reaper
coral whale
cosmic mutant shark
cryoshade glider
crystal crab
crystal goliath
cursed kraken
dark megalodon
dawnbringer betta
dead zombie shark
deepsea monster axolotl
depthseeker ray
disco frogalloon
eerie shark
elemental tempestray
elparty gran maja
elpirate gran maja
elretro gran maja
elshark gran maja
emerald winter whale
flame tyrant
frostborn shark
frostmoon whale
ghost shark
ghost worm fish
giant squid
gigabyte
glacial serpent
gladiator shark
great christmas whale
great whale
icebreaker whale
jellybeam
ketupat whale
king crab
king jelly
krampus shark
leviathan
lochness monster
love nessie
machodon
megalodon
midnight blue wildes shark
monster shark
moonwake ray
mosasaur shark
mr money bags
mutant runic koi
oathbreaker dragonfish
oathkeeper dragonfish
orca
panther eel
pelagon
phantom dead zombie shark
pirate megalodon
pressurized king crab
pyrocoil
queen crab
rainbow comet shark
riftborn arowana
robot kraken
scare
scorching veinmaw
shellshock x
skeleton narwhal
sky blue talon shark
soulveil koi
spiritborn axolotl
starglass guardian
starry night whale
steamforged whale
stormshell brute
strawberry choc megalodon
strawberry orca
sunken hadalith
sweettooth gourdling
talon serpent
thin armor shark
two-headed shark
velobyte
vineyard kraken
viridis lurker
wild serpent
winter frost shark
wintertusk mammofin
worm fish
zombie megalodon
zombie shark
    ]],
    Forgotten = [[
astralune
cenobyte.exe
cerulean dragon
crimson dreadtusk
crystalline behemoth
elemental hydra
everbloom
fluorivane
frostbite leviathan
iridesca
mawsoleum
overlord hydra
ragnarex
sea eater
seraphyrion
soulwake express
thunderzilla
trench warden
    ]],
}

local function trim(text)
    return text:match("^%s*(.-)%s*$")
end

local function normalize(text)
    return trim(text:lower():gsub("%s+", " "))
end

for rarity, names in pairs(FISH_GROUPS) do
    for name in names:gmatch("[^\r\n]+") do
        local key = normalize(name)
        if key ~= "" then
            FISH_RARITY[key] = rarity
        end
    end
end

local function classifyFish(name)
    return FISH_RARITY[normalize(name)] or "Unknown"
end
-- Preserve R10 filter state independently of the V33 catalog.
local RARITY_ORDER = {
    "Common", "Uncommon", "Rare", "Epic",
    "Legendary", "Mythic", "Secret", "Forgotten",
}
local selectedRarities = {}
for _, rarity in ipairs(RARITY_ORDER) do
    selectedRarities[rarity] = true
end
local MUTATIONS = {
    "8-Bit",
    "Abyssal",
    "Albino",
    "Arctic Frost",
    "Aurora",
    "Binary",
    "Birthday",
    "Bloodmoon",
    "Color Burn",
    "Corrupt",
    "Cosmic",
    "Crystalized",
    "Disco",
    "Duskbreaker",
    "Elemental",
    "Fairy Dust",
    "Festive",
    "Frozen",
    "Galaxy",
    "Gemstone",
    "Ghost",
    "Glitch",
    "Gold",
    "Golden",
    "Haunted",
    "Holographic",
    "Leviathan's Rage",
    "Lightning",
    "Midnight",
    "Moon Fragment",
    "Noob",
    "Radioactive",
    "Sandy",
    "Solar",
    "Stone",
}

table.sort(MUTATIONS, function(a, b)
    return #a > #b
end)

local function expandNumber(text)
    local number, suffix = text:match("^([%d%.]+)([KkMmBb]?)$")
    number = tonumber(number)

    if not number then
        return nil
    end

    local multipliers = {
        K = 1000,
        M = 1000000,
        B = 1000000000,
    }

    return number * (multipliers[suffix:upper()] or 1)
end

local function parseCatch(message)
    local plain = message:gsub("<[^>]+>", "")

    local playerName, details, weight, rarity = plain:match(
        "^%s*(.-)%s+obtained%s+(.+)%s+%(([^()]+)%)"
        .. "%s+with%s+a%s+1%s+in%s+([%d%.]+[KkMmBb]?)"
    )

    -- Format item tanpa berat.
    if not playerName then
        playerName, details, rarity = plain:match(
            "^%s*(.-)%s+obtained%s+(.+)%s+with%s+a%s+1%s+in%s+([%d%.]+[KkMmBb]?)"
        )
    end

    if not playerName then
        return nil
    end

    playerName = trim(playerName)
    details = trim(details)

    if details:sub(1, 3):lower() == "an " then
        details = trim(details:sub(4))
    elseif details:sub(1, 2):lower() == "a " then
        details = trim(details:sub(3))
    end

    local mutation
    local big = false
    local shiny = false

    while details ~= "" do
        local lowered = details:lower()
        local matched = false

        if lowered:sub(1, 4) == "big " then
            big = true
            details = trim(details:sub(5))
            matched = true

        elseif lowered:sub(1, 6) == "shiny " then
            shiny = true
            details = trim(details:sub(7))
            matched = true

        else
            -- Pertahankan nama ikan asli yang sudah dikenal.
            if classifyFish(details) ~= "Unknown" then
                break
            end

            for _, name in ipairs(MUTATIONS) do
                local prefix = name:lower() .. " "

                if lowered:sub(1, #prefix) == prefix then
                    mutation = name
                    details = trim(details:sub(#prefix + 1))
                    matched = true
                    break
                end
            end
        end

        if not matched then
            break
        end
    end

    if details == "" then
        return nil
    end

    local weightNumber = weight and trim(weight):match(
        "^([%d%.]+[KkMmBb]?)%s*[Kk][Gg]$"
    )

    return {
        player_name = playerName,
        fish_name = details,
        mutation = mutation,
        big = big,
        shiny = shiny,
        weight_raw = weight,
        weight_kg = weightNumber and expandNumber(weightNumber),
        rarity_raw = "1 in " .. rarity,
        rarity_denominator = expandNumber(rarity),
        raw_message = plain,
    }
end

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")

local player = Players.LocalPlayer
if not player then
    error("[Fish Logger] Jalankan dari sisi pemain/client.")
end

local playerGui = player:WaitForChild("PlayerGui", 15)
if not playerGui then
    error("[Fish Logger] PlayerGui tidak tersedia.")
end

do
    local oldReport = playerGui:FindFirstChild(licenseGuard.namespace.."ReadOnlyReport")
    if oldReport then oldReport:Destroy() end
end

local oldGui = playerGui:FindFirstChild("FishCatchLoggerPanel")
if oldGui then error("Logger lama masih ada. Tidak diganti otomatis.") end

local gui = Instance.new("ScreenGui")
gui.Name = "FishCatchLoggerPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 300)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(27, 30, 39)
frame.Parent = host

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -92, 0, 36)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 16
title.Font = Enum.Font.SourceSansBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "DNA | Koneksi + Pengamatan"
title.Parent = frame

local body = Instance.new("ScrollingFrame")
body.Position = UDim2.fromOffset(8, 38)
body.Size = UDim2.new(1, -16, 1, -46)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 5
body.ScrollingDirection = Enum.ScrollingDirection.Y
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.CanvasSize = UDim2.new()
body.Parent = frame

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)
layout.Parent = body

local order = 0

local function ordered(item)
    order = order + 1
    item.LayoutOrder = order
    item.Parent = body
    return item
end

local function label(text)
    local item = Instance.new("TextLabel")
    item.Size = UDim2.new(1, -12, 0, 22)
    item.AutomaticSize = Enum.AutomaticSize.Y
    item.BackgroundTransparency = 1
    item.TextColor3 = Color3.fromRGB(235, 235, 240)
    item.Font = Enum.Font.SourceSans
    item.TextSize = 14
    item.TextWrapped = true
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.TextYAlignment = Enum.TextYAlignment.Top
    item.Text = text
    return ordered(item)
end

label("webhook JSON: nama_pemain, nama_ikan, kelangkaan, mutasi, shiny, big")

-- VPS candidate: allow ONLY the merchant-confirmed HTTPS hostname.
local function dnaLocalURL(url) -- Legacy helper name; validation is VPS-only here.
    if type(url)~="string" then return false end
    return licenseGuard.isLoggerURL(url)
end
local urlBox = Instance.new("TextBox")
urlBox.Size = UDim2.new(1, -12, 0, 36)
urlBox.BackgroundColor3 = Color3.fromRGB(45, 49, 61)
urlBox.TextColor3 = Color3.new(1, 1, 1)
urlBox.TextSize = 14
urlBox.ClearTextOnFocus = false
urlBox.PlaceholderText = "https://dna-panda.duckdns.org/api/hooks/ID/TOKEN"
urlBox.Text = licenseGuard.loggerURL or ""
urlBox.TextTruncate = Enum.TextTruncate.AtEnd
ordered(urlBox)

-- Separate VPS namespace. NEVER import/reroute local or older production pending jobs.
local saveFile = licenseGuard.namespace .. "webhook_settings.json"
local autoSaveUrl = false
local persistenceReady = type(readfile) == "function"
    and type(writefile) == "function"

local saveButton = Instance.new("TextButton")
saveButton.Size = UDim2.new(1, -12, 0, 34)
saveButton.TextColor3 = Color3.new(1, 1, 1)
saveButton.TextSize = 14
ordered(saveButton)

local saveNotice = label(
    "Auto-save hanya menyimpan URL; koneksi dan kirim tetap OFF saat mulai."
)

local function refreshSaveButton()
    saveButton.Text = "Auto-save URL: "
        .. (autoSaveUrl and "ON" or "OFF")

    saveButton.BackgroundColor3 = autoSaveUrl
        and Color3.fromRGB(35, 112, 78)
        or Color3.fromRGB(130, 52, 52)
end

local function persistUrl()
    if not persistenceReady then
        return false
    end

    return pcall(function()
        writefile(saveFile, HttpService:JSONEncode({
            auto_save = autoSaveUrl,
            url = autoSaveUrl and trim(urlBox.Text) or "",
        }))
    end)
end

-- Muat URL hanya jika sebelumnya auto-save diaktifkan.
if persistenceReady then
    local ok, saved = pcall(function()
        return HttpService:JSONDecode(readfile(saveFile))
    end)

    if ok
        and type(saved) == "table"
        and saved.auto_save == true
        and type(saved.url) == "string" then

        autoSaveUrl = true
        urlBox.Text = saved.url
        saveNotice.Text = "URL lokal dimuat. Koneksi dan kirim tetap OFF."
    end
else
    saveNotice.Text =
        "Auto-save tidak tersedia: readfile/writefile tidak didukung."
end

refreshSaveButton()

saveButton.Activated:Connect(licenseGuard.guard(function()
    if not persistenceReady then
        saveNotice.Text =
            "Tidak bisa auto-save di lingkungan ini. URL hanya ada di memori sesi."
        return
    end

    if not autoSaveUrl then
        local url = trim(urlBox.Text)

        if not dnaLocalURL(url) then
            saveNotice.Text =
                "Isi URL webhook PRODUKSI milik akun ini sebelum mengaktifkan auto-save."
            return
        end
    end

    local previous = autoSaveUrl
    autoSaveUrl = not autoSaveUrl

    if not persistUrl() then
        autoSaveUrl = previous
        refreshSaveButton()
        saveNotice.Text =
            "Gagal menyimpan pengaturan. Status tidak diubah; file lama mungkin masih ada."
        return
    end

    refreshSaveButton()

    saveNotice.Text = autoSaveUrl
        and "ON: URL disimpan lokal sebagai teks biasa. Hindari perangkat bersama."
        or "OFF: URL dikosongkan dari file pengaturan; URL panel tetap untuk sesi ini."
end))

local saveVersion = 0

urlBox:GetPropertyChangedSignal("Text"):Connect(function()
    saveVersion = saveVersion + 1
    local version = saveVersion

    if not autoSaveUrl then
        return
    end

    task.delay(0.6, function()
        if version ~= saveVersion
            or not autoSaveUrl
            or not gui.Parent then
            return
        end

        local url = trim(urlBox.Text)

        if url == "" or dnaLocalURL(url) then
            if persistUrl() then
                saveNotice.Text =
                    "URL lokal diperbarui. Pengiriman tetap dikendalikan tombol kirim."
            else
                saveNotice.Text =
                    "Gagal memperbarui URL lokal; file mungkin masih berisi URL sebelumnya."
            end
        else
            saveNotice.Text =
                "URL belum valid; file lokal belum diperbarui."
        end
    end)
end)

local masterButton = Instance.new("TextButton")
masterButton.Size = UDim2.new(1, -12, 0, 36)
masterButton.BackgroundColor3 = Color3.fromRGB(130, 52, 52)
masterButton.TextColor3 = Color3.new(1, 1, 1)
masterButton.TextSize = 15
masterButton.Text = "Koneksi utama: OFF"
ordered(masterButton)

local actionRow = Instance.new("Frame")
actionRow.Size = UDim2.new(1, -12, 0, 34)
actionRow.BackgroundTransparency = 1
ordered(actionRow)

local function button(text, x, width)
    local item = Instance.new("TextButton")
    item.Position = UDim2.new(x, 0, 0, 0)
    item.Size = UDim2.new(width, -4, 1, 0)
    item.BackgroundColor3 = Color3.fromRGB(55, 92, 150)
    item.TextColor3 = Color3.new(1, 1, 1)
    item.TextSize = 14
    item.TextWrapped = true
    item.Text = text
    item.Parent = actionRow
    return item
end

local testButton = button("Tes webhook", 0, 0.5)
local toggleButton = button("kirim: off", 0.5, 0.5)
toggleButton.BackgroundColor3 = Color3.fromRGB(130, 52, 52)

local function updateSendButton(isOn)
    toggleButton.Text = isOn and "kirim: on" or "kirim: off"
    toggleButton.BackgroundColor3 = isOn
        and Color3.fromRGB(35, 112, 78)
        or Color3.fromRGB(130, 52, 52)
end

label("filter tangkapan dan webhook")

local filters = Instance.new("Frame")
filters.Size = UDim2.new(1, -12, 0, 146)
filters.BackgroundTransparency = 1
ordered(filters)

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0.5, -4, 0, 32)
grid.CellPadding = UDim2.fromOffset(6, 6)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = filters

for index, rarity in ipairs(RARITY_ORDER) do
    local key = rarity
    local displayName = key == "Legendary" and "legend" or key:lower()

    local filter = Instance.new("TextButton")
    filter.LayoutOrder = index
    filter.TextColor3 = Color3.new(1, 1, 1)
    filter.TextSize = 14
    filter.TextWrapped = true
    filter.Parent = filters

    local function refresh()
        filter.Text = displayName
            .. (selectedRarities[key] and " : on" or " : off")

        filter.BackgroundColor3 = selectedRarities[key]
            and Color3.fromRGB(35, 112, 78)
            or Color3.fromRGB(66, 66, 73)
    end

    filter.Activated:Connect(licenseGuard.guard(function()
        selectedRarities[key] = not selectedRarities[key]
        refresh()
    end))

    refresh()
end

label("Status dan tangkapan terakhir:")

local statusLabel = label("Panel siap; menunggu listener.")
local deliveryLabel = label("Webhook: belum ada pengiriman di sesi ini.")
local lastLabel = label("Belum ada tangkapan yang terbaca.")

label("Katalog R10: 8 rarity. Panther Eel = Secret. Filter awal semua ON; Unknown tetap diteruskan.")

local function setDeliveryStatus(text)
    if deliveryLabel.Parent then
        deliveryLabel.Text = "Webhook: " .. text
    end
end

local function setStatus(text)
    if statusLabel.Parent then
        statusLabel.Text = text
    end
end

local function resizePanel()
    local camera = workspace.CurrentCamera

    if camera then
        local size = camera.ViewportSize

        frame.Size = UDim2.fromOffset(
            math.min(340, math.max(180, size.X - 24)),
            math.min(300, math.max(130, size.Y - 48))
        )
    end
end

frame.AnchorPoint=Vector2.new(0,0)
frame.Position=UDim2.fromOffset(0,0)
frame.Size=UDim2.fromScale(1,1)

local enabled = false
local activeUrl = nil
local sending = false
local masterEnabled = false
local stoppedGeneration = 0
local disposed = false
local connection = nil
local connectionKey = "__FishCatchLoggerConnection"

local function readUrl()
    local url = trim(urlBox.Text)

    if not dnaLocalURL(url) then
        return nil, "Khusus VPS: https://dna-panda.duckdns.org/api/hooks/ID/TOKEN"
    end

    return url
end

local function transport()
    if not licenseGuard.allowed() then return nil end
    return function(options) return licenseGuard.send(options) end
end

-- Message identity, NOT fish/time proximity, is the deduplication key.
-- Hex encoding is lossless; never truncate IDs or merge similar catches.
local missingSourceIds = 0
local function sourceEventId(message)
    local ok, messageId = pcall(function() return message.MessageId end)
    if not ok or type(messageId) ~= "string" or messageId == "" then
        return nil
    end
    local serverId = game.JobId
    if type(serverId) ~= "string" or serverId == "" then return nil end
    local function hex(value)
        return (value:gsub(".", function(char)
            return string.format("%02x", string.byte(char))
        end))
    end
    if 12 + 2 * (#serverId + #messageId) > 200 then return nil end
    return "dna-msg-v1:" .. hex(serverId) .. ":" .. hex(messageId)
end

-- DNA DIAGNOSTIC 20261124 r1: local observations only, no webhook changes.
-- Per-run rotating files; retains up to 400 parsed catch observations.
local diagnosticRun = HttpService:GenerateGUID(false)
local diagnosticPrefix = licenseGuard.namespace .. "diag_" .. diagnosticRun
local diagnosticRows = {}
local diagnosticSequence = 0
local diagnosticWarned = false
local diagnosticDirty = false
local function diagnosticValue(object, key)
    local ok, value = pcall(function() return object[key] end)
    if not ok or value == nil then return nil end
    return tostring(value):sub(1, 1500)
end
-- Customer trial: skip only the observed Global Alerts channel.
-- Unknown/unavailable channel names retain the original behavior.
local skippedGlobalAlerts = 0
local function isGlobalAlertsMessage(message)
    local ok, name = pcall(function()
        return message.TextChannel.Name
    end)
    return ok and name == "Global Alerts"
end
local function recordCatchDiagnostic(catch, message, tier)
    -- Diagnostic failures must never interrupt the existing scoring/delivery path.
    local ok, problem = pcall(function()
        local channel = nil
        local source = nil
        pcall(function() channel = message.TextChannel end)
        pcall(function() source = message.TextSource end)
        local timestamp = nil
        pcall(function() timestamp = message.Timestamp.UnixTimestampMillis end)
        diagnosticSequence = diagnosticSequence + 1
        local row = {
            sequence = diagnosticSequence,
            observed_utc_ms = catch._dna_capture and catch._dna_capture.observedUTC or DateTime.now().UnixTimestampMillis,
            message_utc_ms = timestamp,
            logger_run = diagnosticRun,
            observer_name = player.Name,
            observer_user_id = player.UserId,
            roblox_server = game.JobId,
            roblox_place_id = game.PlaceId,
            message_id = diagnosticValue(message, "MessageId"),
            event_id = sourceEventId(message),
            channel_name = diagnosticValue(channel, "Name"),
            source_user_id = diagnosticValue(source, "UserId"),
            raw_text = diagnosticValue(message, "Text"),
            plain_text = tostring(catch.raw_message or ""):sub(1, 1500),
            player_name = catch.player_name,
            fish = catch.fish_name,
            mutation = catch.mutation,
            big = catch.big,
            shiny = catch.shiny,
            weight_raw = catch.weight_raw,
            rarity_raw = catch.rarity_raw,
            classified_rarity = tier,
            logger_variant = "DNA_CUSTOMER_SKIP_GLOBAL_ALERTS_20261125_R1",
            channel_policy = "SKIP_GLOBAL_ALERTS",
            channel_allows = not isGlobalAlertsMessage(message),
            channel_block_reason = isGlobalAlertsMessage(message) and "GLOBAL_ALERTS_SKIPPED" or nil,
            filter_allows = tier == "Unknown" or selectedRarities[tier] == true,
            sending_enabled = enabled,
            destination_configured = activeUrl ~= nil,
        }
        table.insert(diagnosticRows, row)
        if #diagnosticRows > 400 then table.remove(diagnosticRows, 1) end
        diagnosticDirty = true -- No disk I/O in the capture callback.
    end)
    if not ok and not diagnosticWarned then
        diagnosticWarned = true
        warn("DNA diagnostic file failed; existing catch delivery unchanged: " .. tostring(problem))
    end
end
warn("DNA DIAGNOSTIC r1 enabled. Local files: " .. diagnosticPrefix .. "_a.json / _b.json")
-- Coalesce diagnostic writes; delivery snapshots retain their original durability rules.
task.spawn(function()
    while not disposed or diagnosticDirty do
        task.wait(1)
        if disposed then break end
        if diagnosticDirty then
            local sequence=diagnosticSequence
            local ok=pcall(function()
                if type(writefile)~="function" or type(readfile)~="function" then error("NO_DIAGNOSTIC_STORAGE") end
                local filename=diagnosticPrefix..(sequence%2==0 and "_a.json" or "_b.json")
                local encoded=HttpService:JSONEncode({format="DNA_DIAGNOSTIC_V1",logger_run=diagnosticRun,
                    sequence=sequence,observations=diagnosticRows})
                writefile(filename,encoded)
                if readfile(filename)~=encoded then error("DIAGNOSTIC_READBACK") end
            end)
            if ok and diagnosticSequence==sequence then diagnosticDirty=false end
            if not ok and not diagnosticWarned then
                diagnosticWarned=true
                warn("DNA: diagnostic disk write failed; catch outbox remains separate.")
            end
        end
        if disposed then break end
    end
end)

local function makeCatchPayload(catch, tier, eventId)
    return {
        event_id = eventId,
        nama_pemain = catch.player_name,
        username = catch.player_username,
        roblox_user_id = catch.roblox_user_id,
        display_name = catch.player_display_name,
        nama_ikan = catch.fish_name,
        kelangkaan = tier,
        mutasi = catch.mutation or "",
        shiny = catch.shiny == true,
        shiny_known = catch.shiny ~= nil,
        big = catch.big, -- nil omitted => Big unknown on patched server
    }
end

-- DNA delivery v2 TEST: local outbox, two verified rotating snapshots.
-- VPS CANDIDATE: requires a verified server rollout of DNA_DELIVERY_V2 + DNA_CLOCK_CONTEXT_V1.
-- Do not send until server deployment is confirmed. No local/legacy outbox is loaded.
-- Run only ONE logger instance per device/workspace.
local OUTBOX_FILES = {licenseGuard.namespace .. "outbox_a.json", licenseGuard.namespace .. "outbox_b.json"}
local OUTBOX_LIMIT = 20000
local MAX_SNAPSHOT_BYTES = 12 * 1024 * 1024
local ledger = {version = 3, sequence = 0, jobs = {}, confirmed = 0, rejected = 0}
local ledgerLoaded = false
local ledgerBusy = false
local storageHealthy = false
local storageNotice = "Belum diperiksa"
local captureFailures = 0
local batchLimit = 50

local function destinationOf(url)
    if type(url) ~= "string" then return nil end
    -- Save account destination ONLY, never the webhook token.
    if not dnaLocalURL(url) then return nil end
    return url:match("^(https://dna%-panda%.duckdns%.org/api/hooks/%d+)/[^/?#%s]+$")
end

local function lockLedger()
    while ledgerBusy do task.wait(0.02) end
    ledgerBusy = true
end

local function unlockLedger()
    ledgerBusy = false
end

local function storedForReview(job)
    return job.receipt_status=="stored_unscored" or
        (job.state=="rejected" and type(job.reason)=="string" and job.reason:match("^Tersimpan server; perlu diperiksa:")~=nil)
end
local function countJobs()
    local pending,held,stored=0,0,0
    for _,job in ipairs(ledger.jobs) do
        if job.state=="pending" then pending=pending+1
        elseif storedForReview(job) then stored=stored+1
        else held=held+1 end
    end
    return pending,held,stored
end

local function showLedger(note)
    local pending, held, stored = countJobs()
    setDeliveryStatus((note or "") .. " | menunggu " .. pending
        .. "; ditahan " .. held .. "; tersimpan perlu tinjau " .. stored .. "; konfirmasi " .. ledger.confirmed
        .. "; gagal masuk antrean " .. captureFailures
        .. "; tanpa ID sumber " .. missingSourceIds
        .. (storageHealthy and " | file OK" or " | FILE BERMASALAH: " .. storageNotice))
end

local function validLedger(value)
    if type(value) ~= "table" or value.version ~= 3
        or type(value.sequence) ~= "number" or value.sequence < 0
        or value.sequence % 1 ~= 0 or type(value.jobs) ~= "table"
        or #value.jobs > OUTBOX_LIMIT then return false end
    local seen = {}
    for _, job in ipairs(value.jobs) do
        if type(job) ~= "table" or type(job.id) ~= "string"
            or job.id == "" or #job.id > 200 or seen[job.id]
            or type(job.destination) ~= "string"
            or not licenseGuard.isLoggerDestination(job.destination)
            or type(job.payload) ~= "table"
            or job.payload.event_id ~= job.id
            or (job.state ~= "pending" and job.state ~= "rejected") then return false end
        seen[job.id] = true
    end
    return true
end

-- Archive files are immutable, private local records. Never auto-load/replay them.
-- Caller holds ledger lock. Originals remain in memory unless active snapshot succeeds.
local function archiveRejectedJobs(jobs)
    local keep, rejected = {}, {}
    for _, job in ipairs(jobs) do
        if job.state == "rejected" then
            rejected[#rejected + 1] = job
        else
            keep[#keep + 1] = job
        end
    end
    if #rejected == 0 then error("OUTBOX_SIZE_LIMIT_NO_ARCHIVABLE_JOBS") end
    local prefix = licenseGuard.namespace .. "archive_" .. HttpService:GenerateGUID(false)
    local files = {}
    local function verifiedNewFile(name, text)
        if isfile(name) then error("ARCHIVE_NAME_EXISTS") end
        writefile(name, text)
        if readfile(name) ~= text then error("ARCHIVE_READBACK_MISMATCH") end
    end
    for first = 1, #rejected, 100 do
        local chunk = {}
        for index = first, math.min(first + 99, #rejected) do
            chunk[#chunk + 1] = rejected[index]
        end
        local text = HttpService:JSONEncode({
            format = "DNA_REJECTED_ARCHIVE_V1", source_sequence = ledger.sequence,
            replay_allowed = false, jobs = chunk,
        })
        if #text > MAX_SNAPSHOT_BYTES then error("ARCHIVE_CHUNK_TOO_LARGE") end
        local name = prefix .. "_" .. tostring(#files + 1) .. ".json"
        verifiedNewFile(name, text)
        files[#files + 1] = {name = name, bytes = #text, count = #chunk}
    end
    local manifest = HttpService:JSONEncode({
        format = "DNA_REJECTED_ARCHIVE_MANIFEST_V1", source_sequence = ledger.sequence,
        archived_count = #rejected, files = files, replay_allowed = false,
        note = "Rejected includes stored_unscored; preserve reasons/IDs/timing. Never auto replay.",
    })
    verifiedNewFile(prefix .. "_manifest.json", manifest)
    return keep
end

-- Both rotating snapshots still require successful write AND exact readback before HTTP.
local function persistLedger(forceArchive)
    local originalJobs = ledger.jobs
    local candidate = {
        version = 3, sequence = ledger.sequence + 1, jobs = originalJobs,
        confirmed = ledger.confirmed, rejected = ledger.rejected,
    }
    local ok, problem = pcall(function()
        local encoded = HttpService:JSONEncode(candidate)
        -- Leave headroom; never merely raise the size limit or discard rejected records.
        if forceArchive or #encoded > 8 * 1024 * 1024 then
            candidate.jobs = archiveRejectedJobs(originalJobs)
            encoded = HttpService:JSONEncode(candidate)
        end
        if #encoded > MAX_SNAPSHOT_BYTES then error("OUTBOX_SIZE_LIMIT") end
        local slot = candidate.sequence % 2 + 1
        writefile(OUTBOX_FILES[slot], encoded)
        if readfile(OUTBOX_FILES[slot]) ~= encoded then error("READBACK_MISMATCH") end
        ledger.jobs = candidate.jobs
        ledger.sequence = candidate.sequence
    end)
    if not ok then ledger.jobs = originalJobs end
    storageHealthy = ok
    if ok then
        storageNotice = "OK"
    else
        -- Show only known error codes, never raw errors containing paths/credentials.
        local text = tostring(problem)
        local code = "WRITE_OR_ENCODE_ERROR"
        for _, known in ipairs({"OUTBOX_SIZE_LIMIT_NO_ARCHIVABLE_JOBS", "ARCHIVE_READBACK_MISMATCH", "ARCHIVE_NAME_EXISTS", "ARCHIVE_CHUNK_TOO_LARGE", "READBACK_MISMATCH", "OUTBOX_SIZE_LIMIT"}) do
            if text:find(known, 1, true) then code = known; break end
        end
        storageNotice = "Tulis/verifikasi file gagal; pengiriman dijeda [" .. code .. "]"
    end
    return ok
end

local function loadLedger()
    if type(readfile) ~= "function" or type(writefile) ~= "function"
        or type(isfile) ~= "function" then
        storageNotice = "Perlu readfile, writefile dan isfile; tidak beralih diam-diam ke memori"
        return false
    end
    local candidates = {}
    local anyExists = false
    for _, name in ipairs(OUTBOX_FILES) do
        local existsOK, exists = pcall(isfile, name)
        if not existsOK then storageNotice = "Pemeriksaan file gagal"; return false end
        if exists then
            anyExists = true
            local ok, value = pcall(function()
                local text = readfile(name)
                if #text > MAX_SNAPSHOT_BYTES then error("FILE_TOO_LARGE") end
                return HttpService:JSONDecode(text)
            end)
            if ok and validLedger(value) then table.insert(candidates, value) end
        end
    end
    if anyExists and #candidates == 0 then
        storageNotice = "Kedua snapshot tidak dapat dibaca; jangan hapus file"
        return false
    end
    if #candidates > 0 then
        table.sort(candidates, function(a,b) return a.sequence > b.sequence end)
        ledger = candidates[1]
        ledger.confirmed = tonumber(ledger.confirmed) or 0
        ledger.rejected = tonumber(ledger.rejected) or 0
        for _, job in ipairs(ledger.jobs) do job.readyAt = 0 end
    end
    ledgerLoaded = true
    -- Verify that recovery AND fresh writes work before starting HTTP.
    if not persistLedger() then return false end
    if not persistLedger() then return false end
    return true
end

local function ensureLedger()
    if not ledgerLoaded then return loadLedger() end
    if not storageHealthy then return persistLedger() end
    return true
end

local function safeReason(value)
    -- Reason is shown locally; URLs and credentials are never included intentionally.
    local text = tostring(value or "Tanpa alasan")
    text = text:gsub("https?://%S+", "[URL disembunyikan]")
    return text:sub(1, 180)
end

-- Capture context is immutable once attached to an outbox entry.
-- The signed snapshot authenticates server session facts, NOT the truth of a catch.
-- s51n diagnostic-only: last 12 successful clock samples in memory.
-- No timing policy, delivery payload or persistent queue format changes.
-- s74: bounded, memory-only trace for the SAME existing Common-Epic pet callback.
-- This does not create a catch listener or change scoring/timing/queue schema.
local petTrace={rows={},byId={},sequence=0,counts={}}
function petTrace.step(row,stage,reason)
    if not row then return end
    row.stage=stage
    row.reason=reason and safeReason(reason) or nil
    row.transitions=row.transitions or {}
    if #row.transitions<10 then
        row.transitions[#row.transitions+1]={stage=stage,reason=row.reason}
    end
    petTrace.counts[stage]=(petTrace.counts[stage] or 0)+1
end
function petTrace.begin(catch)
    local evidence=catch._dna_pet
    if type(evidence)~='table' or evidence.source~='PetFishing' then return nil end
    if catch._dna_pet_trace then return catch._dna_pet_trace end
    petTrace.sequence=petTrace.sequence+1
    local row={number=petTrace.sequence,owner_user_id=catch.roblox_user_id,
        owner_username=catch.player_username,fish=catch.fish_name,rarity=classifyFish(catch.fish_name),
        pet_id=evidence.pet_id,pet_uuid=evidence.pet_uuid,
        source='PetFishing',identity_evidence='Player supplied in this same game event'}
    catch._dna_pet_trace=row
    petTrace.rows[#petTrace.rows+1]=row
    if #petTrace.rows>80 then
        local old=table.remove(petTrace.rows,1)
        if old.event_id then petTrace.byId[old.event_id]=nil end
    end
    petTrace.step(row,'READ_EXISTING_LOW_CALLBACK')
    return row
end
function petTrace.bind(payload,catch)
    local row=catch._dna_pet_trace
    if not row then return end
    if type(payload.event_id)=='string' and payload.event_id~='' then
        row.event_id=payload.event_id
        petTrace.byId[payload.event_id]=row
    end
    petTrace.step(row,'PASSED_FILTER_TO_DELIVERY')
end
function petTrace.byEvent(id,stage,reason)
    petTrace.step(petTrace.byId[id],stage,reason)
end

local clockContext = nil
local clockSamples = {}
local CLOCK_MAX_AGE = 120

local function captureTiming(url, observedClock)
    local context = clockContext
    if not context or context.url ~= url then return nil, "Jam/sesi server belum tersinkron" end
    local now = observedClock or os.clock()
    local age = now - context.midpoint
    if age < 0 or age > CLOCK_MAX_AGE then return nil, "Acuan jam server kedaluwarsa" end
    local uncertainty = context.uncertainty + age * 0.001 + 0.05
    if uncertainty > 2 then return nil, "Ketidakpastian jam terlalu besar" end
    return {
        captured_at = context.serverTime + age,
        individual_session_id = context.individual or 0,
        group_session_id = context.group or 0,
        context_ticket = context.ticket,
        capture_uncertainty = uncertainty,
    }
end

task.spawn(function()
    while not disposed do
        if masterEnabled and enabled and activeUrl then
            local url = activeUrl
            local sent = os.clock()
            local ok, response = pcall(function()
                local sender = transport()
                if not sender then error("NO_TRANSPORT") end
                return sender({Url = url, Method = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body = HttpService:JSONEncode({type = "timing_context"})})
            end)
            local received = os.clock()
            local code = ok and type(response) == "table" and tonumber(response.StatusCode or response.Status) or nil
            if code == 200 and type(response.Body) == "string" then
                local parsed, context = pcall(function() return HttpService:JSONDecode(response.Body) end)
                local rtt = received - sent
                if parsed and type(context) == "table" and context.protocol == "DNA_CLOCK_CONTEXT_V1"
                    and type(context.server_time) == "number" and type(context.context_ticket) == "string"
                    and rtt >= 0 and rtt <= 3.5 and activeUrl == url and enabled then
                    local firstSync = not clockContext or clockContext.url ~= url
                    local midpoint = (sent + received) / 2
                    local shift = nil
                    if not firstSync then
                        shift = context.server_time - (clockContext.serverTime + midpoint - clockContext.midpoint)
                    end
                    if firstSync then clockSamples = {} end
                    table.insert(clockSamples, {at = received, rtt = rtt, shift = shift,
                        serverTime = context.server_time})
                    if #clockSamples > 12 then table.remove(clockSamples, 1) end
                    clockContext = {url = url, serverTime = context.server_time,
                        midpoint = (sent + received) / 2, uncertainty = rtt / 2,
                        ticket = context.context_ticket,
                        individual = tonumber(context.individual_session_id),
                        group = tonumber(context.group_session_id)}
                    if firstSync then setStatus("Acuan jam/sesi diterima. Siap uji tangkapan BARU; kiriman ditahan lama tidak dicoba ulang.") end
                end
            end
        end
        task.wait(2)
    end
end)

-- Freeze context on callback entry, before parsing/diagnostics/disk work.
-- Never substitute a later context for evidence missing at capture.
local function freezeCapture()
    local observedClock=os.clock()
    local url=activeUrl
    local timing,problem=captureTiming(url,observedClock)
    return {url=url,timing=timing,problem=problem,observedClock=observedClock,
        observedUTC=DateTime.now().UnixTimestampMillis}
end
-- Passive diagnostics only. Never promotes a message to a catch or retries it.
local hybridDiag={handlerErrors=0,lastHandlerError='Tidak ada',remoteSelf=0,remoteOther=0,selfUnknown=0,selfWrongRoute=0,
    selfMappingBlocked=0,chatSelf=0,chatOther=0,selfToSender=0,lastSelf='Belum ada',samples={}}
local function probeValue(v,depth)
    local t=typeof(v)
    if t=="number" then return (v==v and math.abs(v)<math.huge) and v or "nonfinite" end
    if t=="boolean" then return v end
    if t=="nil" then return "nil" end
    if t=="Instance" then
        if v:IsA("Player") then return {type=t,user_id=v.UserId,name=v.Name,is_self=v==player} end
        return {type=t,class=v.ClassName,is_self_character=v==player.Character}
    end
    if t~="table" or depth>1 then return {type=t} end
    local out={type=t,fields={}};local n=0
    for k,x in pairs(v) do
        n=n+1;if n>24 then out.truncated=true;break end
        local key=tostring(k):sub(1,48)
        local allowed=key=="VariantId" or key=="Shiny" or key=="Weight" or key=="UserId" or key=="PlayerId" or key=="OwnerId" or key=="Player" or key=="Character" or key=="FishId" or key=="ItemId" or key=="Attributes"
        if allowed then
            out.fields[key]=type(x)=="string" and x:sub(1,100) or probeValue(x,depth+1)
        else out.fields[key]={type=typeof(x)} end
    end
    return out
end
local function observerSample(remote,...)
    local a,b,c,d,e=...
    local count=select('#',...)
    local anonymous=count>=5 and type(a)=='string' and type(b)=='table' and type(c)=='number' and type(d)=='number' and type(e)=='table'
    local identified=count>=4 and typeof(a)=='Instance' and a:IsA('Player') and typeof(b)=='Vector3' and type(c)=='string' and type(d)=='table'
    if anonymous or identified then
        local name=anonymous and a or c
        local base=trim(name)
        for _=1,8 do
            if classifyFish(base)~='Unknown' then break end
            local rest=base:match('^%S+%s+(.+)$')
            if not rest then break end
            base=rest
        end
        if classifyFish(base)~='Unknown' then
            -- Preview reader only: never calls sendCatch/postContent or edits the ledger.
            local meta=anonymous and b or d
            local variant=type(meta.VariantId)=='string' and meta.VariantId:sub(1,100) or nil
            local shiny=type(meta.Shiny)=='boolean' and meta.Shiny or nil
            local shinyKnown=type(meta.Shiny)=='boolean'
            local preview={at=DateTime.now().UnixTimestampMillis,fish=base,rarity=classifyFish(base),mutation=variant,
                mutation_state=variant and 'EXPLICIT_VARIANT' or 'NO_VARIANT_FIELD',
                shiny=shiny,shiny_known=shinyKnown,big_state='UNKNOWN',
                route=anonymous and 'NO_PLAYER_ARGUMENT' or 'EXPLICIT_PLAYER',
                ownership=anonymous and 'SELF_CANDIDATE_NOT_CONFIRMED_BY_PAYLOAD' or 'EXPLICIT_PLAYER',
                observer_user_id=player.UserId,delivery='PREVIEW_ONLY_NOT_QUEUED',
                source=type(meta.Attributes)=='table' and type(meta.Attributes.Source)=='string' and meta.Attributes.Source:sub(1,80) or nil}
            if shinyKnown then preview.shiny=meta.Shiny end
            if identified then preview.owner={user_id=a.UserId,username=a.Name,display_name=a.DisplayName} end
            hybridDiag.previews=hybridDiag.previews or {}
            local previews=hybridDiag.previews
            previews[#previews+1]=preview
            if #previews>60 then table.remove(previews,1) end
            hybridDiag.previewTotal=(hybridDiag.previewTotal or 0)+1
            hybridDiag.probes=hybridDiag.probes or {}
            local list=hybridDiag.probes
            list[#list+1]={at=DateTime.now().UnixTimestampMillis,n=count,route=anonymous and 'NO_PLAYER_ARGUMENT' or 'EXPLICIT_PLAYER',remote=remote.Name,fish=base,rarity=classifyFish(base),observer_user_id=player.UserId,args={probeValue(a,0),probeValue(b,0),probeValue(c,0),probeValue(d,0),probeValue(e,0)}}
            if #list>24 then table.remove(list,1) end
        end
    end
    local n=select('#',...)
    local kinds,fish={},{}
    local selfArg=false
    for i=1,math.min(n,8) do
        local value=select(i,...)
        local kind=typeof(value)
        if kind=='Instance' then
            kind=kind..':'..value.ClassName
            local actor=value:IsA('Player') and value or (value:IsA('Model') and Players:GetPlayerFromCharacter(value))
            if actor then
                kind=kind..' name='..actor.Name..' display='..actor.DisplayName..' uid='..tostring(actor.UserId)..' self='..tostring(actor==player)
            end
            if value==player or value==player.Character then selfArg=true end
        elseif type(value)=='string' then
            local tail=trim(value:gsub('<[^>]->',''))
            -- Catalog suffix is diagnostic evidence ONLY, never used for delivery.
            for _=1,8 do
                if classifyFish(tail)~='Unknown' then fish[#fish+1]=tail:sub(1,100);break end
                local rest=tail:match('^%S+%s+(.+)$')
                if not rest then break end
                tail=rest
            end
        elseif type(value)=='table' then
            local fields={}
            for _,key in ipairs({'Weight','Shiny','VariantId','FishId','ItemId','Player','Character','Attributes'}) do
                if value[key]~=nil then fields[#fields+1]=key..':'..typeof(value[key]) end
            end
            kind=kind..'{'..table.concat(fields,',')..'}'
        end
        kinds[#kinds+1]=tostring(i)..'='..kind
    end
    hybridDiag.lastShape=remote.Name.." | n="..n.." | "..table.concat(kinds,"; ")
    hybridDiag.shapes=hybridDiag.shapes or {}
    local shapes=hybridDiag.shapes
    shapes[#shapes+1]={at=DateTime.now().UnixTimestampMillis,shape=hybridDiag.lastShape}
    if #shapes>80 then table.remove(shapes,1) end
    if #fish==0 and not selfArg then return end
    local entry=remote.Name..' | n='..n..' | '..table.concat(kinds,'; ')
        ..' | argPemantau='..tostring(selfArg)..' | katalog='..table.concat(fish,', ')
    local samples=hybridDiag.samples
    samples[#samples+1]=entry
    if #samples>12 then table.remove(samples,1) end
end

-- s73 manual archive UI. No HTTP, replay, file deletion, score or capture changes.
-- Confirmation is a read-only snapshot; Cancel performs no queue/file writes.
do
    local archiveButton = Instance.new('TextButton')
    archiveButton.Size = UDim2.new(1,-12,0,40)
    archiveButton.BackgroundColor3 = Color3.fromRGB(32,99,116)
    archiveButton.TextColor3 = Color3.new(1,1,1)
    archiveButton.TextSize = 16
    archiveButton.Text = 'Arsipkan antrean tertahan'
    ordered(archiveButton)
    local archiveStatus = label('Arsip manual s73: matikan koneksi dan kirim sebelum mengarsipkan. Pending tidak ikut diarsipkan.')
    local dialog, busy
    local function closeDialog()
        if dialog then dialog:Destroy();dialog=nil end
    end
    archiveButton.Activated:Connect(licenseGuard.guard(function()
        if disposed or busy or dialog then return end
        if masterEnabled or enabled then
            archiveStatus.Text='Matikan Koneksi utama dan kirim dulu. Tidak ada antrean yang diubah.'
            return
        end
        local snapshot, sequence, rejectedCount, pendingCount
        lockLedger()
        local inspected = pcall(function()
            if not ledgerLoaded or not storageHealthy then return end
            snapshot={};sequence=ledger.sequence;rejectedCount=0;pendingCount=0
            for i,job in ipairs(ledger.jobs) do
                snapshot[i]={ref=job,id=job.id,state=job.state}
                if job.state=='rejected' then rejectedCount=rejectedCount+1 end
                if job.state=='pending' then pendingCount=pendingCount+1 end
            end
        end)
        unlockLedger()
        if not inspected or not snapshot then
            archiveStatus.Text='Penyimpanan belum siap atau bermasalah. Tidak ada perubahan; jangan hapus file atau tutup logger.'
            return
        end
        if rejectedCount==0 then
            archiveStatus.Text='Tidak ada entri tertahan untuk diarsipkan. '..tostring(pendingCount)..' entri pending tetap disimpan.'
            return
        end
        dialog=Instance.new('Frame')
        dialog.Name='DNA_ConfirmArchive'
        dialog.Size=UDim2.fromOffset(370,270)
        dialog.Position=UDim2.new(0.5,-185,0.5,-135)
        dialog.BackgroundColor3=Color3.fromRGB(18,34,47)
        dialog.BorderSizePixel=2
        dialog.BorderColor3=Color3.fromRGB(62,166,175)
        dialog.ZIndex=100
        dialog.Active=true
        dialog.Parent=gui
        local description=Instance.new('TextLabel')
        description.Size=UDim2.new(1,-28,0,194)
        description.Position=UDim2.fromOffset(14,12)
        description.BackgroundTransparency=1
        description.TextColor3=Color3.new(1,1,1)
        description.TextSize=16
        description.TextWrapped=true
        description.TextXAlignment=Enum.TextXAlignment.Left
        description.TextYAlignment=Enum.TextYAlignment.Top
        description.ZIndex=101
        description.Text='Arsipkan '..tostring(rejectedCount)..' entri tertahan?\n\nTermasuk entri tersimpan yang perlu tinjau. Salinan arsip lokal akan diverifikasi sebelum dikeluarkan dari antrean aktif.\n\n'..tostring(pendingCount)..' entri pending tetap disimpan. Tidak mengubah poin/rekap dan tidak mengirim ulang arsip.'
        description.Parent=dialog
        local confirm=Instance.new('TextButton')
        confirm.Size=UDim2.fromOffset(160,42)
        confirm.Position=UDim2.fromOffset(14,215)
        confirm.BackgroundColor3=Color3.fromRGB(35,112,78)
        confirm.TextColor3=Color3.new(1,1,1)
        confirm.TextSize=16
        confirm.Text='OK, arsipkan'
        confirm.ZIndex=101
        confirm.Parent=dialog
        local cancel=confirm:Clone()
        cancel.Position=UDim2.fromOffset(195,215)
        cancel.BackgroundColor3=Color3.fromRGB(113,62,64)
        cancel.Text='Batal'
        cancel.Parent=dialog
        cancel.Activated:Connect(licenseGuard.guard(function()
            if busy then return end
            closeDialog()
            archiveStatus.Text='Pengarsipan dibatalkan. Antrean dan file tidak diubah oleh tombol ini.'
        end))
        confirm.Activated:Connect(licenseGuard.guard(function()
            if busy or disposed then return end
            busy=true
            confirm.Text='Memverifikasi...'
            local saved=false
            local message
            lockLedger()
            local processed=pcall(function()
                if disposed or masterEnabled or enabled then
                    message='Koneksi/kirim berubah. Pengarsipan tidak dijalankan.';return
                end
                if not storageHealthy or not ledgerLoaded then
                    message='Penyimpanan berubah/bermasalah. Pengarsipan tidak dijalankan.';return
                end
                if ledger.sequence~=sequence or #ledger.jobs~=#snapshot then
                    message='Antrean berubah. Klik tombol arsip lagi untuk konfirmasi jumlah terbaru.';return
                end
                for i,old in ipairs(snapshot) do
                    local job=ledger.jobs[i]
                    if job~=old.ref or job.id~=old.id or job.state~=old.state then
                        message='Isi antrean berubah. Minta konfirmasi baru dengan tombol arsip.';return
                    end
                end
                saved=persistLedger(true)
                if saved then
                    message=tostring(rejectedCount)..' entri diarsipkan dan salinannya diverifikasi. Pending tetap disimpan. Arsip tidak dikirim ulang.'
                else
                    message='Pengarsipan/snapshot gagal. Entri tetap di memori; jangan tutup logger. '..storageNotice
                end
            end)
            unlockLedger()
            if not processed then
                message='Operasi arsip gagal. Jangan tutup logger/hapus file; periksa status penyimpanan.'
            end
            closeDialog()
            busy=false
            archiveStatus.Text=message or 'Pengarsipan tidak dijalankan.'
            if not disposed then showLedger(saved and 'Arsip manual selesai' or 'Arsip manual belum selesai') end
        end))
    end))
end

-- s74 snapshot only: no HTTP, no queue edits, no URL/token export.
do
    local petCopy=Instance.new('TextButton')
    petCopy.Size=UDim2.new(1,-12,0,36)
    petCopy.BackgroundColor3=Color3.fromRGB(32,90,84)
    petCopy.TextColor3=Color3.new(1,1,1)
    petCopy.TextSize=14
    petCopy.Text='Salin jejak pet Common-Epic (s74)'
    ordered(petCopy)
    petCopy.Activated:Connect(licenseGuard.guard(function()
        lockLedger()
        local pending,held,stored=countJobs()
        local timing,problem=captureTiming(activeUrl)
        local snapshot={format='DNA_S74_PET_TRACE_V1',rows=petTrace.rows,counts=petTrace.counts,
            observer_user_id=player.UserId,connection_on=masterEnabled,send_on=enabled,
            selected_low_rarities={Common=selectedRarities.Common,Uncommon=selectedRarities.Uncommon,Rare=selectedRarities.Rare,Epic=selectedRarities.Epic},
            current_clock_ready=timing~=nil,current_clock_problem=problem,
            recent_clock_samples=clockSamples,storage_ok=storageHealthy,
            pending=pending,held=held,stored_review=stored,server_ack_total=ledger.confirmed,
            scope='NEW Common-Epic PetFishing observations only. Older queue entries are not retroactively classified. No replay or scoring changes.'}
        local ok,text=pcall(function() return HttpService:JSONEncode(snapshot) end)
        unlockLedger()
        if not ok then petCopy.Text='Gagal menyusun jejak';return end
        local copier=type(setclipboard)=='function' and setclipboard or type(toclipboard)=='function' and toclipboard or nil
        if copier then
            local copied=pcall(copier,text)
            petCopy.Text=copied and 'Jejak pet tersalin (s74)' or 'Gagal menyalin jejak'
        else
            print('DNA_S74_PET_TRACE_BEGIN\n'..text..'\nDNA_S74_PET_TRACE_END')
            petCopy.Text='Jejak dicetak di console'
        end
    end))
end

-- Integrated diagnostics: reads the in-memory outbox under its existing lock.
-- This button makes NO HTTP requests and does not write/change queued jobs.
do
    local inspectButton = Instance.new("TextButton")
    inspectButton.Size = UDim2.new(1, -12, 0, 36)
    inspectButton.BackgroundColor3 = Color3.fromRGB(45, 65, 95)
    inspectButton.TextColor3 = Color3.new(1, 1, 1)
    inspectButton.TextSize = 14
    inspectButton.Text = "Periksa antrean / Perbarui laporan"
    ordered(inspectButton)

    local hideButton = Instance.new("TextButton")
    hideButton.Size = UDim2.new(1, -12, 0, 30)
    hideButton.BackgroundColor3 = Color3.fromRGB(45, 49, 61)
    hideButton.TextColor3 = Color3.new(1, 1, 1)
    hideButton.TextSize = 14
    hideButton.Text = "Sembunyikan laporan antrean"
    ordered(hideButton)
    hideButton.Visible = false

    local details = label("")
    details.Visible = false

    inspectButton.Activated:Connect(licenseGuard.guard(function()
        local lines = {"DIAGNOSTIK PEMANTAU s51m - BACA SAJA"}
        table.insert(lines,"Pemantau: "..player.Name.." -> "..player.DisplayName)
        table.insert(lines,"Error pembaca="..hybridDiag.handlerErrors.." | Terakhir="..hybridDiag.lastHandlerError)
        table.insert(lines,"Remote cocok format: diri="..hybridDiag.remoteSelf.."; orang lain="..hybridDiag.remoteOther)
        table.insert(lines,"Diri: katalog tak dikenal="..hybridDiag.selfUnknown.."; beda jalur rarity="..hybridDiag.selfWrongRoute.."; nama ambigu="..hybridDiag.selfMappingBlocked)
        table.insert(lines,"Obtained cocok: diri="..hybridDiag.chatSelf.."; orang lain="..hybridDiag.chatOther)
        table.insert(lines,"Diteruskan ke fungsi pengirim untuk diri="..hybridDiag.selfToSender.." (bukan konfirmasi tersimpan)")
        table.insert(lines,"Pesan diri terakhir: "..hybridDiag.lastSelf)
        table.insert(lines,"Bentuk 12 pesan terakhir yang punya nama katalog/argumen pemantau, bukan otomatis tangkapan:")
        for _,sample in ipairs(hybridDiag.samples) do table.insert(lines,sample) end
        if #hybridDiag.samples==0 then table.insert(lines,"Belum ada sampel relevan sejak logger ini dijalankan.") end
        table.insert(lines,"--- RINGKASAN ANTREAN ---")
        lockLedger()
        if not ledgerLoaded then
            table.insert(lines, "Antrean belum selesai dimuat. Tunggu lalu periksa lagi. Jangan hapus file.")
        else
            local pending, held, stored = countJobs()
            table.insert(lines, "Menunggu: " .. pending .. " | Ditahan: " .. held
                .. " | Tersimpan perlu tinjau: " .. stored .. " | Konfirmasi server: " .. tostring(ledger.confirmed))
            table.insert(lines, "Konfirmasi server bukan otomatis berarti masuk skor.")
            table.insert(lines, storageHealthy and "Status penyimpanan logger: file OK"
                or ("Status penyimpanan logger: " .. storageNotice))
            local counts = {}
            for _, job in ipairs(ledger.jobs) do
                if job.state == "rejected" then
                    local reason = (storedForReview(job) and "[SUDAH TERSIMPAN] " or "[DITAHAN] ") .. safeReason(job.reason or "Tanpa alasan")
                    counts[reason] = (counts[reason] or 0) + 1
                end
            end
            local sorted = {}
            for reason, count in pairs(counts) do
                table.insert(sorted, {reason = reason, count = count})
            end
            table.sort(sorted, function(a, b)
                if a.count == b.count then return a.reason < b.reason end
                return a.count > b.count
            end)
            for _, item in ipairs(sorted) do
                table.insert(lines, item.count .. " kiriman: " .. item.reason)
            end
            if held == 0 then table.insert(lines, "Tidak ada kiriman ditahan pada antrean ini.") end
            -- Integrated identity diagnostic: memory only, under the same ledger lock.
            -- No HTTP, file writes, queue mutations or retries.
            do
                table.insert(lines, "IDENTITAS PEMAIN SAAT INI (username -> nama rekap/display)")
                local roster = Players:GetPlayers()
                table.sort(roster, function(a,b) return a.Name:lower() < b.Name:lower() end)
                for i=1,math.min(#roster,40) do
                    local p=roster[i]
                    table.insert(lines, p.Name.." -> "..p.DisplayName.." | UserId "..tostring(p.UserId))
                end
                if #roster>40 then table.insert(lines, "Hanya 40 identitas pertama ditampilkan.") end
                local grouped={}
                for _,job in ipairs(ledger.jobs) do
                    local payload=type(job.payload)=="table" and job.payload or {}
                    local name=type(payload.nama_pemain)=="string" and payload.nama_pemain or "(tanpa nama)"
                    local state=tostring(job.state or "?")
                    local reason=safeReason(job.reason or (state=="pending" and "Menunggu pengiriman" or "Tanpa alasan"))
                    local key=name.."\n"..state.."\n"..reason
                    if not grouped[key] then grouped[key]={name=name,state=state,reason=reason,count=0} end
                    grouped[key].count=grouped[key].count+1
                end
                local rows={}
                for _,row in pairs(grouped) do table.insert(rows,row) end
                table.sort(rows,function(a,b)
                    if a.name~=b.name then return a.name<b.name end
                    if a.state~=b.state then return a.state<b.state end
                    return a.reason<b.reason
                end)
                table.insert(lines, "ANTREAN PER NAMA — nama persis dari payload, bukan penggantian identitas")
                for i=1,math.min(#rows,60) do
                    local row=rows[i]
                    table.insert(lines,tostring(row.count).." x ["..row.name.."] "..row.state.." | "..row.reason)
                end
                if #rows>60 then table.insert(lines,"Hanya 60 kelompok nama/status pertama ditampilkan.") end
                if #rows==0 then table.insert(lines,"Tidak ada entri pada antrean ini.") end
                if activeUrl and masterEnabled and enabled then
                    local timing,problem=captureTiming(activeUrl)
                    table.insert(lines,timing and "Acuan jam saat diperiksa: SIAP" or ("Acuan jam saat diperiksa: "..tostring(problem)))
                    table.insert(lines,"s51n: RTT / geser estimasi (detik)")
                    for _,s in ipairs(clockSamples) do
                        table.insert(lines,string.format("%.3f / %+.3f",s.rtt,s.shift or 0))
                    end
                else
                    table.insert(lines,"Acuan jam: aktifkan koneksi dan kirim untuk sinkronisasi; diagnostik ini tidak melakukan request.")
                end
                table.insert(lines,"Kiriman rejected lama tidak otomatis diperbaiki/dicoba ulang. Diagnostik tidak mengubah antrean.")
            end
        end
        unlockLedger()
        details.Text = table.concat(lines, "\n\n")
        details.Visible = true
        hideButton.Visible = true
    end))

    hideButton.Activated:Connect(licenseGuard.guard(function()
        details.Visible = false
        hideButton.Visible = false
    end))
end

local function postContent(url, content, isTest, catchPayload, captureEvidence)
    if disposed or (not masterEnabled and not isTest) then
        setDeliveryStatus("Koneksi utama OFF; belum merekam tangkapan baru.")
        return
    end
    local destination = destinationOf(url)
    if not destination then
        captureFailures = captureFailures + (isTest and 0 or 1)
        setDeliveryStatus("Gunakan URL DNA /api/hooks/nomor/token. Token jangan dibagikan.")
        return
    end
    if isTest then
        task.spawn(function()
            local ok, response = pcall(function()
                local sender = transport()
                if not sender then error("NO_TRANSPORT") end
                return sender({Url = url, Method = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body = HttpService:JSONEncode({content = content})})
            end)
            local code = ok and type(response) == "table"
                and tonumber(response.StatusCode or response.Status) or nil
            showLedger("Tes HTTP " .. tostring(code or "gagal") .. "; bukan bukti tangkapan tersimpan")
        end)
        return
    end
    if type(catchPayload) ~= "table" then
        captureFailures = captureFailures + 1
        showLedger("Payload tidak valid; belum diantrekan")
        return
    end
    catchPayload.event_id = catchPayload.event_id or HttpService:GenerateGUID(false)
    local timing,timingProblem
    if captureEvidence then
        timing=captureEvidence.timing
        timingProblem=captureEvidence.problem
        if captureEvidence.url~=url then
            captureFailures=captureFailures+1
            showLedger("URL changed during capture; report NOT rerouted. Keep one destination during test.")
            return
        end
    else
        timing,timingProblem=captureTiming(url)
    end
    if timing then catchPayload.delivery_timing = timing end
    lockLedger()
    if disposed then unlockLedger(); return end
    local ready = ensureLedger()
    if ready then
        for _, existing in ipairs(ledger.jobs) do
            if existing.destination == destination and existing.id == catchPayload.event_id then
                showLedger("Pesan sumber sama; sudah ada di antrean, tidak ditambah lagi")
                unlockLedger()
                return
            end
        end
    end
    if not ready or #ledger.jobs >= OUTBOX_LIMIT then
        captureFailures = captureFailures + 1
        showLedger(ready and "BATAS antrean tercapai; tangkapan ini belum disimpan" or "FILE gagal; tangkapan ini belum disimpan")
        unlockLedger()
        return
    end
    table.insert(ledger.jobs, {
        id = catchPayload.event_id, destination = destination,
        payload = catchPayload, state = timing and "pending" or "rejected", attempts = 0, readyAt = 0,
        reason = timingProblem, captured_local_utc = (captureEvidence and captureEvidence.observedUTC or DateTime.now().UnixTimestampMillis) / 1000,
    })
    local saved = persistLedger()
    petTrace.byEvent(catchPayload.event_id,not saved and 'FILE_SAVE_FAILED' or timing and 'SAVED_PENDING' or 'HELD_NO_CAPTURE_CONTEXT',timingProblem)
    showLedger(saved and (timing and "Tangkapan + sesi asal disimpan" or ("DITAHAN: " .. tostring(timingProblem))) or "Tangkapan baru masih di memori; jangan tutup")
    unlockLedger()
end

-- One worker, with network outside the file lock.
task.spawn(function()
    lockLedger()
    ensureLedger()
    showLedger("Outbox diperiksa; aktifkan koneksi dan kirim untuk melanjutkan")
    unlockLedger()
    while not disposed do
        local jobs = {}
        local requestUrl = nil
        if masterEnabled and enabled and activeUrl then
            lockLedger()
            if ensureLedger() then
                local destination = destinationOf(activeUrl)
                requestUrl = activeUrl
                for _, job in ipairs(ledger.jobs) do
                    if job.state == "pending" and job.destination == destination
                        and (tonumber(job.readyAt) or 0) <= os.time() and #jobs < batchLimit then
                        table.insert(jobs, job)
                    end
                end
            end
            unlockLedger()
        end
        if #jobs == 0 then
            task.wait(0.2)
        else
            local catches = {}
            for _, job in ipairs(jobs) do table.insert(catches, job.payload) end
            local ok, response = pcall(function()
                local sender = transport()
                if not sender then error("NO_TRANSPORT") end
                return sender({Url = requestUrl, Method = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body = HttpService:JSONEncode({protocol = "DNA_DELIVERY_V2", catches = catches})})
            end)
            local code = ok and type(response) == "table"
                and tonumber(response.StatusCode or response.Status) or nil
            local decoded = nil
            if ok and type(response) == "table" and type(response.Body) == "string" then
                local parsed, value = pcall(function() return HttpService:JSONDecode(response.Body) end)
                if parsed and type(value) == "table" then decoded = value end
            end
            lockLedger()
            local resultsById = {}
            local protocolOK = code and code >= 200 and code < 300 and decoded
                and decoded.protocol == "DNA_DELIVERY_V2" and type(decoded.results) == "table"
            if protocolOK then
                -- Duplicate response IDs invalidate that ID's acknowledgement.
                for _, result in ipairs(decoded.results) do
                    if type(result) == "table" and type(result.event_id) == "string" then
                        if resultsById[result.event_id] ~= nil then
                            resultsById[result.event_id] = false
                        else
                            resultsById[result.event_id] = result
                        end
                    end
                end
            end
            local completed = {}
            local lastReason = ""
            for _, job in ipairs(jobs) do
                local result = protocolOK and resultsById[job.id] or nil
                if result and (result.status == "accepted" or result.status == "duplicate") then
                    ledger.confirmed = ledger.confirmed + 1
                    local timed = result.timing
                    if type(timed) == "table" and (timed.individual_decision == "COUNT" or timed.group_decision == "COUNT") then
                        petTrace.byEvent(job.id,'SERVER_COUNT',tostring(timed.individual_decision)..'/'..tostring(timed.group_decision))
                        completed[job.id] = true
                    else
                        job.state = "rejected" -- backward-compatible disk schema; never auto-retry this receipt
                        job.receipt_status = "stored_unscored"
                        job.server_timing = result.timing
                        job.reason = safeReason("Tersimpan server; perlu diperiksa: " .. tostring(type(timed) == "table" and timed.individual_decision or "NO_TIMING_ACK") .. "/" .. tostring(type(timed) == "table" and timed.group_decision or "NO_TIMING_ACK"))
                        petTrace.byEvent(job.id,'SERVER_STORED_NO_SCORE',job.reason)
                        ledger.rejected = ledger.rejected + 1
                        lastReason = job.reason
                    end
                elseif result and (result.status == "rejected" or result.status == "ignored") then
                    -- Keep rejected payloads for audit/correction. Never count them as scored.
                    job.state = "rejected"
                    job.reason = safeReason(result.error or result.code)
                    petTrace.byEvent(job.id,'SERVER_REJECTED_OR_IGNORED',job.reason)
                    ledger.rejected = ledger.rejected + 1
                    lastReason = job.reason
                else
                    job.attempts = (tonumber(job.attempts) or 0) + 1
                    job.readyAt = os.time() + math.min(30, 2 ^ math.min(job.attempts, 5)) + math.random(0, 2)
                    if result then lastReason = safeReason(result.error or result.code) end
                end
            end
            for i = #ledger.jobs, 1, -1 do
                if completed[ledger.jobs[i].id] then table.remove(ledger.jobs, i) end
            end
            local saved = persistLedger()
            if not saved then
                showLedger("Konfirmasi belum tersimpan ke file; HTTP dijeda sampai file pulih")
            elseif not protocolOK then
                showLedger("HTTP " .. tostring(code or "gagal koneksi") .. "; perlu server V2; antrean dipertahankan")
            else
                showLedger(lastReason ~= "" and ("Ditahan: " .. lastReason) or "Hasil tiap tangkapan diproses")
            end
            unlockLedger()
        end
    end
end)

testButton.Activated:Connect(licenseGuard.guard(function()
    local url, err = readUrl()

    if not url then
        setStatus(err)
        return
    end

    postContent(
        url,
        "[TEST] Fish Catch Logger: tes koneksi, bukan tangkapan ikan.",
        true
    )
end))

toggleButton.Activated:Connect(licenseGuard.guard(function()
    if not masterEnabled then
        setStatus("Aktifkan koneksi utama dulu.")
        return
    end

    if enabled then
        stoppedGeneration = stoppedGeneration + 1
        enabled = false
        activeUrl = nil
        updateSendButton(false)

        setStatus(
            "Pengiriman berikutnya dinonaktifkan. "
            .. "Request yang berjalan tidak dibatalkan."
        )
        return
    end

    local url, err = readUrl()

    if not url then
        setStatus(err)
        return
    end

    if not transport() then
        setStatus("Fungsi HTTP request tidak tersedia.")
        return
    end

    activeUrl = url
    enabled = true
    updateSendButton(true)
    setStatus("Otomatis aktif untuk pesan baru yang berhasil dibaca.")
end))

urlBox:GetPropertyChangedSignal("Text"):Connect(function()
    stoppedGeneration = stoppedGeneration + 1
    enabled = false
    activeUrl = nil
    updateSendButton(false)
end)

local function sendCatch(catch, message)
    if disposed or not masterEnabled then
        return
    end

    if catch.player_name==player.DisplayName or catch.player_name==player.Name then
        hybridDiag.selfToSender=hybridDiag.selfToSender+1
        hybridDiag.lastSelf=catch.player_name.." | "..catch.fish_name.." | "..classifyFish(catch.fish_name)
    end
    local petRow=petTrace.begin(catch)
    local rarityCategory = classifyFish(catch.fish_name)
    recordCatchDiagnostic(catch, message, rarityCategory)

    if isGlobalAlertsMessage(message) then
        skippedGlobalAlerts = skippedGlobalAlerts + 1
        setStatus("UJI PELANGGAN: Global Alerts dilewati; " .. skippedGlobalAlerts
            .. " pesan. Pesan biasa tetap diproses. Antrean lama tidak diubah.")
        return
    end

    if rarityCategory ~= "Unknown"
        and not selectedRarities[rarityCategory] then
        petTrace.step(petRow,'FILTER_OFF',rarityCategory)
        setStatus(
            "Tangkapan dilewati oleh filter rarity: " .. rarityCategory
        )
        return
    end

    lastLabel.Text = catch.player_name
        .. " | " .. catch.fish_name
        .. " | " .. rarityCategory
        .. " | mutasi: " .. (catch.mutation or "-")
        .. " | Big: " .. (catch.big==nil and "unknown" or tostring(catch.big))
        .. " | Shiny: " .. tostring(catch.shiny==true)
        .. " | " .. catch.rarity_raw

    if enabled and activeUrl then
        local eventId = sourceEventId(message)
        if not eventId then
            missingSourceIds = missingSourceIds + 1
            -- Preserve catches when the game does not provide a usable source ID.
            -- This fallback cannot protect against repeated source notifications.
            setStatus("PERINGATAN: ID pesan sumber tidak tersedia; perlindungan sumber tidak berlaku untuk tangkapan ini.")
        end
        local payload = makeCatchPayload(catch, rarityCategory, eventId)
        petTrace.bind(payload,catch)
        postContent(activeUrl, catch.raw_message, false, payload, catch._dna_capture)
    else
        petTrace.step(petRow,'SEND_OFF')
        setStatus("Tangkapan terbaca. Pengiriman otomatis masih OFF.")
    end
end

if _G[connectionKey] then
    pcall(function()
        _G[connectionKey]:Disconnect()
    end)

    _G[connectionKey] = nil
end

local function disconnectListener()
    if connection then
        local old = connection
        connection = nil
        old:Disconnect()

        if _G[connectionKey] == old then
            _G[connectionKey] = nil
        end
    end
end

local function stopMain()
    masterEnabled = false
    stoppedGeneration = stoppedGeneration + 1
    enabled = false
    activeUrl = nil

    disconnectListener()

    masterButton.Text = "Koneksi utama: OFF"
    masterButton.BackgroundColor3 = Color3.fromRGB(130, 52, 52)
    updateSendButton(false)

    setStatus(
        "OFF: listener terputus. "
        .. "Request yang sudah terkirim tidak dapat ditarik."
    )
end

-- Catch callback failures for diagnosis without guessing a player or retrying a catch.
local function protectedIncoming(callback)
    return function(...)
        local arguments=table.pack(...)
        local ok,problem=xpcall(function()
            callback(table.unpack(arguments,1,arguments.n))
        end,function(problem) return tostring(problem) end)
        if not ok then
            hybridDiag.handlerErrors=hybridDiag.handlerErrors+1
            hybridDiag.lastHandlerError=safeReason(problem)
            warn("DNA capture callback error: "..hybridDiag.lastHandlerError)
        end
    end
end
-- Hybrid capture adapter: routes copied from supplied V33, delivery remains R10.
-- Remote observations get a GUID once, retained across outbox retries. Identical
-- remote notifications can still represent duplicates; no name/time heuristics.
local exportStatus=label("s60: diagnosis belum disimpan")
exportStatus.LayoutOrder=-3
local exportButton=Instance.new("TextButton")
exportButton.Size=UDim2.new(1,-12,0,36)
exportButton.Text="Simpan diagnostik s60"
ordered(exportButton)
exportButton.LayoutOrder=-4
exportButton.Activated:Connect(licenseGuard.guard(function()
    local name="DNA_s60_diag_"..HttpService:GenerateGUID(false)..".json"
    local ok=pcall(function()
        writefile(name,HttpService:JSONEncode({version="s60",previews=hybridDiag.previews or {},preview_total=hybridDiag.previewTotal or 0,probes=hybridDiag.probes or {},shapes=hybridDiag.shapes or {},samples=hybridDiag.samples,errors=hybridDiag.handlerErrors}))
    end)
    exportStatus.Text=ok and ("Tersimpan: "..name) or "Gagal menyimpan diagnosis"
end))
local selfCaptureEnabled=false
local selfButton=Instance.new("TextButton")
selfButton.Size=UDim2.new(1,-12,0,50)
selfButton.Text="Tangkapan akun ini: OFF (mode akun ini)"
ordered(selfButton)
selfButton.LayoutOrder=-2
selfButton.Activated:Connect(licenseGuard.guard(function()
    selfCaptureEnabled=not selfCaptureEnabled
    selfButton.Text=selfCaptureEnabled and ("Tangkapan akun ini: ON -> "..player.DisplayName) or "Tangkapan akun ini: OFF (mode akun ini)"
end))
local shadowLabel = label("LOGGER PRODUKSI: Big Common-Epic memakai fungsi nama game; Legendary-Forgotten tetap obtained. Antrean produksi terpisah dari antrean lama dan uji. Satu logger saja.")
shadowLabel.LayoutOrder = -1
local shadow = {self=0, other=0, shape=0, tiers={}, last="Belum ada", dirty=false}
-- s60 detailed results are exported, not rendered in the small panel.
local function startMain()
    if not licenseGuard.canLog() then setStatus("Koneksi ditahan: periksa lisensi script dan aktivasi Langganan web di admin uji.");return end
    if disposed or masterEnabled then return end
    local services = game:GetService('ReplicatedStorage')
    local low = {Common=true,Uncommon=true,Rare=true,Epic=true}
    local high = {Legendary=true,Mythic=true,Secret=true,Forgotten=true}
    local links,seen,messageIds={},{},{}
    local stopped=false
    -- s73: use the observed two-argument GAME name formatter on this remote's
    -- own Metadata. No inventory snapshot lookup, UUID/time/weight matching,
    -- source hooks, guessed thresholds, new events or historical rescoring.
    local officialBigFromEvent
    do
        local formatter
        local catalogs, ambiguous = {}, {}
        local function immediate(fn, ...)
            local args = table.pack(...)
            local co = coroutine.create(function() return fn(table.unpack(args,1,args.n)) end)
            local ok, result = coroutine.resume(co)
            if coroutine.status(co) ~= 'dead' then
                if type(coroutine.close)=='function' then pcall(coroutine.close,co) end
                return false, nil
            end
            return ok, result
        end
        if type(getloadedmodules)=='function' then
            local listed, modules = pcall(getloadedmodules)
            if listed and type(modules)=='table' then
                for _, module in ipairs(modules) do
                    if typeof(module)=='Instance' and module:IsA('ModuleScript') then
                        local path = module:GetFullName()
                        if path=='ReplicatedStorage.Modules.ItemStringUtility' or path:sub(1,24)=='ReplicatedStorage.Items.' then
                            local ok, value = immediate(require,module)
                            if ok and type(value)=='table' then
                                if path=='ReplicatedStorage.Modules.ItemStringUtility' then
                                    local fn=rawget(value,'GetItemName')
                                    if type(fn)=='function' then formatter=fn end
                                else
                                    local data=rawget(value,'Data')
                                    local name=type(data)=='table' and rawget(data,'Name')
                                    if type(name)=='string' and name~='' then
                                        local key=trim(name):lower()
                                        if catalogs[key] and catalogs[key]~=value then ambiguous[key]=true end
                                        catalogs[key]=value
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        officialBigFromEvent=function(base,metadata)
            if type(formatter)~='function' or type(metadata)~='table' then return nil end
            local weight=rawget(metadata,'Weight')
            if type(weight)~='number' or weight~=weight or weight<=0 or weight==math.huge then return nil end
            local key=trim(base):lower()
            local cat=catalogs[key]
            if not cat or ambiguous[key] then return nil end
            -- The getter itself decides Big; there is no copied/guessed weight rule.
            local ok, full=immediate(formatter,{Metadata=metadata},cat)
            if not ok or type(full)~='string' or #full>300 then return nil end
            local remaining=trim(full:gsub('<[^>]->',''))
            local big=false
            for _=1,4 do
                local lower=remaining:lower()
                if lower:sub(1,4)=='big ' then big=true;remaining=trim(remaining:sub(5))
                elseif lower:sub(1,6)=='shiny ' then remaining=trim(remaining:sub(7))
                else break end
            end
            if remaining:lower()~=key then return nil end
            return big, full
        end
    end
    local controller={}
    function controller:Disconnect()
        if stopped then return end
        stopped=true
        for _,link in ipairs(links) do link:Disconnect() end
    end
    local function resolve(name)
        local exact,display={},{}
        for _,p in ipairs(Players:GetPlayers()) do
            if p.Name==name then exact[#exact+1]=p end
            if p.DisplayName==name then display[#display+1]=p end
        end
        if #exact==1 then return exact[1] end
        if #display==1 then return display[1] end
    end
    -- s63: identity transport only; catch reading and tier routing are unchanged.
    -- DisplayName is a label, never the account key.
    local function recapName(p)
        local name=p.Name
        if type(name)~='string' or name=='' then return nil end
        return name
    end
    local function playerOf(value)
        if typeof(value)~='Instance' then return end
        if value:IsA('Player') then return value end
        if value:IsA('Model') then return Players:GetPlayerFromCharacter(value) end
    end
    local function attach(remote)
        if stopped or seen[remote] then return end
        if not (remote:IsA('RemoteEvent') or remote:IsA('UnreliableRemoteEvent')) then return end
        seen[remote]=true
        links[#links+1]=remote.OnClientEvent:Connect(protectedIncoming(function(...)
            if disposed or stopped or not masterEnabled then return end
            local captureEvidence=freezeCapture()
            pcall(observerSample,remote,...)
            local n=select('#',...)
            local a,b,c,d,e=...
            local p=playerOf(a)
            local name,metadata
            -- No weight requirement: catalog identity determines rarity, never weight.
            if p and n>=4 and typeof(b)=='Vector3' and type(c)=='string' and type(d)=='table' then
                name,metadata=c,d
            elseif n>=5 and type(a)=='string' and typeof(c)=='Vector3' and type(d)=='string' and type(e)=='table' then
                p=playerOf(b);name,metadata=d,e
            end
            if not p and selfCaptureEnabled and n>=5 and type(a)=='string' and type(b)=='table' and type(c)=='number' and type(d)=='number' and type(e)=='table' then
                p=player;name=a;metadata=b
            end
            if not p or not name then
                shadow.shape=shadow.shape+1;shadow.dirty=true
                return
            end
            if p==player then hybridDiag.remoteSelf=hybridDiag.remoteSelf+1
            else hybridDiag.remoteOther=hybridDiag.remoteOther+1 end
            local base=trim(name)
            local big,shiny,mutation
            for _=1,6 do
                if classifyFish(base)~='Unknown' then break end
                local lower=base:lower()
                if lower:sub(1,4)=='big ' then
                    big=true;base=trim(base:sub(5))
                elseif lower:sub(1,6)=='shiny ' then
                    shiny=true;base=trim(base:sub(7))
                else
                    local matched=false
                    for _,variant in ipairs(MUTATIONS) do
                        local prefix=variant:lower()..' '
                        if lower:sub(1,#prefix)==prefix then
                            mutation=variant;base=trim(base:sub(#prefix+1));matched=true;break
                        end
                    end
                    if not matched then break end
                end
            end
            local tier=classifyFish(base)
            if p==player then
                shadow.self=shadow.self+1
                shadow.tiers[tier]=(shadow.tiers[tier] or 0)+1
                shadow.last=base.." | "..tier.." | Shiny metadata="..tostring(metadata.Shiny).." | mutasi awalan="..tostring(mutation or "tidak terbaca")
            else shadow.other=shadow.other+1 end
            shadow.dirty=true
            if not low[tier] then
                if p==player then
                    if tier=='Unknown' then hybridDiag.selfUnknown=hybridDiag.selfUnknown+1
                    else hybridDiag.selfWrongRoute=hybridDiag.selfWrongRoute+1 end
                end
                return
            end
            if type(metadata.VariantId)=='string' and metadata.VariantId~='' then
                mutation=metadata.VariantId
            end
            if type(metadata.Shiny)=='boolean' then shiny=metadata.Shiny end
            -- Preserve explicit prefix evidence. Otherwise ask the native getter
            -- using metadata carried by THIS event. Failure leaves Big unknown.
            local officialBig,officialName=officialBigFromEvent(base,metadata)
            if big==nil and officialBig~=nil then big=officialBig end
            local mappedName=recapName(p)
            if not mappedName then
                if p==player then hybridDiag.selfMappingBlocked=hybridDiag.selfMappingBlocked+1 end
                return
            end
            local petEvidence=nil
            if type(metadata.Attributes)=='table' and metadata.Attributes.Source=='PetFishing' then
                petEvidence={source='PetFishing',
                    pet_id=type(metadata.Attributes.PetId)=='number' and metadata.Attributes.PetId or nil,
                    pet_uuid=type(metadata.Attributes.PetUUID)=='string' and metadata.Attributes.PetUUID:sub(1,100) or nil}
            end
            local catch={_dna_pet=petEvidence,_dna_capture=captureEvidence,player_name=mappedName,player_username=p.Name,roblox_user_id=p.UserId,player_display_name=p.DisplayName,fish_name=base,mutation=mutation,
                big=big,shiny=shiny,rarity_raw=tier,
                raw_message='Hybrid V33 remote observation: '..base..(officialName and (' | Native game name: '..officialName) or '')}
            local message={MessageId='remote-'..HttpService:GenerateGUID(false),
                Text=catch.raw_message,TextChannel={Name='V33 remoteLow'}}
            sendCatch(catch,message)
        end))
    end
    local ok,problem=pcall(function()
        links[#links+1]=TextChatService.MessageReceived:Connect(protectedIncoming(function(message)
            if disposed or stopped or not masterEnabled then return end
            local captureEvidence=freezeCapture()
            if isGlobalAlertsMessage(message) then return end
            if type(message.Text)~='string' then return end
            local catch=parseCatch(message.Text)
            if not catch or not high[classifyFish(catch.fish_name)] then return end
            local mid=message.MessageId
            if type(mid)=='string' and mid~='' and messageIds[mid] then return end
            local p=resolve(catch.player_name)
            if not p then
                setStatus('Nama pemain obtained belum cocok/ambigu; laporan tidak dikirim.')
                return
            end
            local mappedName=recapName(p)
            if not mappedName then
                if p==player then hybridDiag.selfMappingBlocked=hybridDiag.selfMappingBlocked+1 end
                return
            end
            if p==player then hybridDiag.chatSelf=hybridDiag.chatSelf+1
            else hybridDiag.chatOther=hybridDiag.chatOther+1 end
            if type(mid)=='string' and mid~='' then messageIds[mid]=true end
            catch._dna_capture=captureEvidence
            catch.player_name=mappedName
            catch.player_username=p.Name
            catch.roblox_user_id=p.UserId
            catch.player_display_name=p.DisplayName
            sendCatch(catch,message)
        end))
        links[#links+1]=services.DescendantAdded:Connect(attach)
        for _,remote in ipairs(services:GetDescendants()) do attach(remote) end
    end)
    if not ok then
        controller:Disconnect()
        setStatus('Listener hybrid gagal. Koneksi tetap OFF.')
        return
    end
    connection=controller
    _G[connectionKey]=controller
    masterEnabled=true
    masterButton.Text='Koneksi utama: ON'
    masterButton.BackgroundColor3=Color3.fromRGB(35,112,78)
    setStatus('Hybrid ON: Common–Epic remote; Legendary–Forgotten obtained. Kirim masih OFF.')
end

masterButton.Activated:Connect(licenseGuard.guard(function()
    if masterEnabled then
        stopMain()
    else
        startMain()
    end
end))

local function shutdownLogger()
    if disposed then return end
    disposed = true
    diagnosticDirty = false -- only optional diagnostics; delivery outbox is not cleared
    stopMain()
end
gui.Destroying:Connect(shutdownLogger)
local function closeLogger()
    shutdownLogger()
    gui:Destroy() -- existing destroy handlers disconnect weather, presence and drag listeners
end

setStatus("Koneksi utama OFF. Aktifkan untuk membaca pesan baru.")

local minimizeButton = Instance.new("TextButton")
minimizeButton.Name = "Minimize"
minimizeButton.Size = UDim2.new(0, 30, 0, 26)
minimizeButton.Position = UDim2.new(1, -72, 0, 6)
minimizeButton.BackgroundColor3 = Color3.fromRGB(55, 92, 150)
minimizeButton.TextColor3 = Color3.new(1, 1, 1)
minimizeButton.TextSize = 20
minimizeButton.Text = "-"
minimizeButton.ZIndex = 5
minimizeButton.Parent = frame

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseLogger"
closeButton.Size = UDim2.fromOffset(30,26)
closeButton.Position = UDim2.new(1,-36,0,6)
closeButton.BackgroundColor3 = Color3.fromRGB(155,48,55)
closeButton.TextColor3 = Color3.new(1,1,1)
closeButton.Font = Enum.Font.SourceSansBold
closeButton.TextSize = 23
closeButton.Text = "×"
closeButton.ZIndex = 6
closeButton.Parent = frame
closeButton.Activated:Connect(licenseGuard.guard(closeLogger))

local restoreButton = Instance.new("TextButton")
restoreButton.Name = "Restore"
restoreButton.Size = UDim2.fromOffset(44, 44)
restoreButton.Position = UDim2.new(0, 10, 0.5, -22)
restoreButton.BackgroundColor3 = Color3.fromRGB(14, 65, 68)
restoreButton.BackgroundTransparency = 0.08
restoreButton.BorderSizePixel = 0
restoreButton.TextColor3 = Color3.fromRGB(240, 248, 250)
restoreButton.Font = Enum.Font.SourceSansBold
restoreButton.TextSize = 28
restoreButton.Text = "🐼"
restoreButton.ZIndex = 10
restoreButton.Visible = false
restoreButton.Parent = gui

local pandaCorner = Instance.new("UICorner")
pandaCorner.CornerRadius = UDim.new(1, 0)
pandaCorner.Parent = restoreButton

local pandaOutline = Instance.new("UIStroke")
pandaOutline.Color = Color3.fromRGB(210, 214, 225)
pandaOutline.Thickness = 1
pandaOutline.Parent = restoreButton

minimizeButton.Activated:Connect(licenseGuard.guard(function()
    frame.Visible = false
    restoreButton.Visible = true
    urlBox:ReleaseFocus()
end))

-- UI-only drag support. Keep the original panel's centered starting position.
local pandaDrag = nil
local pandaSuppressRestoreUntil = 0
local pandaInput = game:GetService("UserInputService")
local pandaDragLinks = {}
local function pandaConnect(signal, callback)
    table.insert(pandaDragLinks, signal:Connect(callback))
end
local function pandaDragHandle(handle, target)
    handle.Active = true
    pandaConnect(handle.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        pandaDrag = {input=input, target=target, start=input.Position,
            position=target.Position, moved=false}
    end)
end
-- Drag handled by the unified hub header.
pandaDragHandle(restoreButton, restoreButton)
pandaConnect(pandaInput.InputChanged, function(input)
    local drag = pandaDrag
    if not drag then return end
    if drag.input.UserInputType == Enum.UserInputType.Touch then
        if input ~= drag.input then return end
    elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    local delta = input.Position - drag.start
    if not drag.moved and delta.Magnitude < 6 then return end
    drag.moved = true
    local position = drag.position
    drag.target.Position = UDim2.new(position.X.Scale, position.X.Offset + delta.X,
        position.Y.Scale, position.Y.Offset + delta.Y)
end)
pandaConnect(pandaInput.InputEnded, function(input)
    local drag = pandaDrag
    if not drag then return end
    if input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1) then
        if drag.moved and drag.target == restoreButton then
            pandaSuppressRestoreUntil = os.clock() + 0.25
        end
        pandaDrag = nil
    end
end)
pandaConnect(pandaInput.WindowFocusReleased, function()
    pandaDrag = nil
end)
gui.Destroying:Connect(function()
    pandaDrag = nil
    for _, connection in ipairs(pandaDragLinks) do connection:Disconnect() end
end)
restoreButton.Activated:Connect(licenseGuard.guard(function()
    if (pandaDrag and pandaDrag.moved) or os.clock() < pandaSuppressRestoreUntil then return end
    frame.Visible = true
    restoreButton.Visible = false
end))

-- Presence reports only. No key presses, clicks, movement, or anti-idle.
do
    local sourceId = "server:" .. tostring(game.JobId)
    if game.JobId == "" then sourceId = "client:" .. HttpService:GenerateGUID(false) end
    local dirty = true
    local lastAttempt = -100
    local wasReady = false
    local urlBefore = nil
    local presenceLabel = Instance.new("TextLabel")
    presenceLabel.BackgroundTransparency = 1
    presenceLabel.TextColor3 = Color3.fromRGB(166, 190, 210)
    presenceLabel.TextSize = 13
    presenceLabel.Font = Enum.Font.SourceSans
    presenceLabel.TextWrapped = true
    presenceLabel.Size = UDim2.new(1, -12, 0, 40)
    presenceLabel.Text = "Status pemain: OFF (aktifkan koneksi dan kirim)."
    ordered(presenceLabel)

    local joined = Players.PlayerAdded:Connect(function() dirty = true end)
    local left = Players.PlayerRemoving:Connect(function() dirty = true end)
    local displayConnections = {}
    local function watch(p)
        if displayConnections[p] then return end
        displayConnections[p] = p:GetPropertyChangedSignal("DisplayName"):Connect(function() dirty = true end)
    end
    for _, p in ipairs(Players:GetPlayers()) do watch(p) end
    local watchJoined = Players.PlayerAdded:Connect(watch)
    local watchLeft = Players.PlayerRemoving:Connect(function(p)
        local connection = displayConnections[p]
        if connection then connection:Disconnect(); displayConnections[p] = nil end
    end)
    gui.Destroying:Connect(function()
        joined:Disconnect(); left:Disconnect(); watchJoined:Disconnect(); watchLeft:Disconnect()
        for _, connection in pairs(displayConnections) do connection:Disconnect() end
    end)

    task.spawn(function()
        while not disposed do
            task.wait(0.5)
            if disposed then break end
            local ready = masterEnabled and enabled and activeUrl ~= nil
            if ready and (not wasReady or urlBefore ~= activeUrl) then dirty = true end
            wasReady = ready
            if not ready then
                presenceLabel.Text = "Status pemain: OFF; laporan lama kedaluwarsa dalam 45 detik."
            elseif (dirty and os.clock() - lastAttempt >= 2) or os.clock() - lastAttempt >= 15 then
                lastAttempt = os.clock()
                dirty = false
                local url = activeUrl
                urlBefore = url
                local roster, seen, identities = {}, {}, {}
                for _, p in ipairs(Players:GetPlayers()) do
                    table.insert(identities, {roblox_user_id=p.UserId, username=p.Name})
                    for _, name in ipairs({p.Name}) do
                        if type(name) == "string" and name ~= "" and not seen[name] then
                            seen[name] = true
                            table.insert(roster, name)
                        end
                    end
                end
                local ok, response = pcall(function()
                    local sender = transport()
                    if not sender then error("Transport tidak tersedia") end
                    return sender({Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"},
                        Body = HttpService:JSONEncode({type = "presence", source_id = sourceId, players = roster, player_identities = identities})})
                end)
                if disposed then break end
                if ready and enabled and masterEnabled and activeUrl == url then
                    local code = ok and type(response) == "table" and tonumber(response.StatusCode or response.Status) or nil
                    local parsed, report = false, nil
                    if code == 200 and type(response.Body) == "string" then
                        parsed, report = pcall(function() return HttpService:JSONDecode(response.Body) end)
                    end
                    if parsed and type(report) == "table" and report.presence == true then
                        presenceLabel.Text = "Status pemain: laporan server diterima; pembaruan tiap 15 detik."
                    else
                        presenceLabel.Text = "Status pemain: laporan gagal; akan dicoba lagi. Tangkapan memakai antrean terpisah."
                    end
                end
            end
        end
    end)
end

minimizeButton.Visible=false
closeButton.Visible=false
restoreButton.Visible=false
gui.Parent = playerGui
hub.stopLogger=stopMain
hub.loggerBusy=function() return masterEnabled or enabled or sending end
hub.setLoggerView=function(value) gui.Enabled=value end
hub.setLoggerURL=function(value)
 if masterEnabled or enabled or sending or not licenseGuard.isLoggerURL(value) then return false end
 urlBox.Text=value;return true
end
hub.canCloseLogger=function()
    local pending=countJobs()
    if sending or pending>0 or not storageHealthy then
        return false,"Logger: tunggu Menunggu 0, pengiriman selesai, dan File OK sebelum menutup panel."
    end
    return true
end
hub.closeLogger=closeLogger
hub.screen.Destroying:Connect(function() if gui.Parent then closeLogger() end end)

-- Unified observer lives in the connection panel; no separate diagnostic window.
do
-- DNA R9: Aurora + Meteor; shared direct-weld observer for all players.
do
    local diagnosticEnv=getgenv and getgenv() or _G
    if type(diagnosticEnv.DNA_MeteorTextStop)=='function' then
        pcall(diagnosticEnv.DNA_MeteorTextStop)
    end
end
-- Local diagnostic only. Does not identify weather type, send HTTP, or alter scoring.
local Players=game:GetService('Players')
local W=game:GetService('Workspace')
local host=gui
local gui=playerGui
local screen=host
for _,name in ipairs({'DNA_EFFECT_R4','DNA_WEATHER_R5','DNA_WEATHER_R6','DNA_WEATHER_R7'}) do
    local previous=playerGui:FindFirstChild(name)
    if previous then previous:Destroy() end
end
label('Cuaca R9 • Aurora + Meteor • pemantauan berkelanjutan')
local button=Instance.new('TextButton'); button.Size=UDim2.new(1,-12,0,85)
button.TextWrapped=true; button.BackgroundColor3=Color3.fromRGB(45,60,85)
button.TextColor3=Color3.new(1,1,1); button.TextSize=13
ordered(button)
button.Text='Cuaca R9: Aurora + Meteor\nMemantau selama logger dipakai. Semua pemain.\nKlik untuk menghentikan pengamat saja.'
local active=true; local links={}; local tracked=setmetatable({},{__mode='k'})
local queue={}; local head,tail=1,0; local eventNumber=0; local records=0
local function record(kind,text)
    if tail-head>=500 then return end -- bounded console backlog, not lifetime cap
    records=records+1; tail=tail+1
    queue[tail]='[DNA R9] '..os.date('!%Y-%m-%dT%H:%M:%SZ')..' | '..kind..' | '..tostring(text):gsub('[\r\n]',' '):sub(1,1500)
end
-- Temporal correlation is not an authoritative game activation event.
-- Separate state/30-minute locks: Meteor never consumes Aurora's window.
local recentOwners={}
local weatherStates={
    {key='AURORA',label='Aurora Borealis',short='Aurora',payloadType='aurora_activation_candidate',lastAccepted=-10000,lastNoticeAt=-10000},
    {key='METEOR',label='Meteor Shower',short='Meteor',payloadType='meteor_activation_candidate',lastAccepted=-10000,lastNoticeAt=-10000}
}
local pendingAurora={} -- Shared weather delivery only; catch outbox is unchanged.
local function enqueueWeather(state,entry)
    if not licenseGuard.allowed() then return end
    if state.sentNotice==state.at then return end
    local username=entry.text:match('username=([^;]+)')
    local display=entry.text:match('display=([^;]+)')
    if not username or not display then record('WEB_ERROR','Unable to read captured identity'); return end
    if #pendingAurora>=10 then record('WEB_ERROR','Weather delivery queue full'); return end
    state.sentNotice=state.at
    table.insert(pendingAurora,{payload={type=state.payloadType,event_id=HttpService:GenerateGUID(false),username=username,display_name=display,roblox_user_id=entry.id,captured_at=state.epoch,weather=state.label,evidence='weld+event-label'},attemptAt=0,weatherName=state.short})
    record('WEB_QUEUED','Kandidat '..state.short..' '..username..'; menunggu koneksi utama dan kirim ON')
end
local function correlate(state,final)
    if not state.at then return end
    local owners={}; local n=0; local only=nil
    for _,entry in ipairs(recentOwners) do
        if math.abs(entry.time-state.at)<=8 then
            if not owners[entry.id] then owners[entry.id]=true; n=n+1; only=entry end
        end
    end
    local competing=false
    for _,other in ipairs(weatherStates) do
        if other~=state and other.lastLabelAt and math.abs(other.lastLabelAt-state.at)<=8 then competing=true end
    end
    if n==1 and not competing then
        if final then enqueueWeather(state,only) end
        record(state.key..'_CANDIDATE_NOT_CONFIRMED',only.text..'; reason=effect linked within 8 seconds of weather label; NOT authoritative; notice='..state.noticeText)
        if screen.Parent then button.Text='R9 kandidat '..state.short..', BELUM terkonfirmasi\n'..only.id..'\nKlik untuk berhenti' end
    else
        record(state.key..'_UNRESOLVED','linkedPlayersInWindow='..n..'; competingWeather='..tostring(competing)..'; no automatic player attribution')
        if screen.Parent then button.Text='R9 '..state.short..': pemilik belum pasti\nPeriksa log/koreksi manual. Klik untuk berhenti' end
    end
end
local function log(kind,text)
    record(kind,text)
    if kind=='OWNER_LINK' and not text:find('existing=true',1,true) then
        local id=text:match('userId=(%d+)')
        if id then
            table.insert(recentOwners,{id=id,time=os.clock(),text=text})
            if #recentOwners>100 then table.remove(recentOwners,1) end
            for _,state in ipairs(weatherStates) do
                if state.at and os.clock()-state.at<=8 then correlate(state) end
            end
        end
    end
end
local function playerFor(part)
    if not part then return nil end
    for _,p in ipairs(Players:GetPlayers()) do
        if p.Character and part:IsDescendantOf(p.Character) then return p end
    end
end
local function inspect(root,reason)
    if not active or tracked[root] then return end
    eventNumber=eventNumber+1
    local state={number=eventNumber, joints={}, last='',initial=reason=='EXISTING'}; tracked[root]=state
    local function evaluate()
        if not active then return end
        local owners={}; local evidence={}
        for joint in pairs(state.joints) do
            local ok=pcall(function()
                if not joint:IsDescendantOf(root) then return end
                local a,b=joint.Part0,joint.Part1
                local other=nil
                if a and (a==root or a:IsDescendantOf(root)) then other=b
                elseif b and (b==root or b:IsDescendantOf(root)) then other=a end
                local player=playerFor(other)
                if player then
                    owners[player.UserId]=player
                    table.insert(evidence,joint:GetFullName()..' -> '..other:GetFullName())
                end
            end)
            if not ok then log('READ_WARNING','event='..state.number..'; joint unreadable') end
        end
        local count=0; local found=nil
        for _,p in pairs(owners) do count=count+1; found=p end
        local signature=count==1 and tostring(found.UserId) or ('unresolved:'..count)
        if signature==state.last then return end; state.last=signature
        if count==1 then
            local text='event='..state.number..'; username='..found.Name..'; display='..found.DisplayName..'; userId='..found.UserId..'; weatherType=UNKNOWN; existing='..tostring(state.initial)..'; evidence='..table.concat(evidence,'; ')
            log('OWNER_LINK',text)
            button.Text='R7: efek tersambung ke '..found.Name..' ('..found.DisplayName..')\nJenis cuaca UNKNOWN. Klik untuk berhenti.'
        else
            log('OWNER_UNRESOLVED','event='..state.number..'; linkedPlayers='..count..'; weatherType=UNKNOWN')
        end
    end
    local function add(o)
        if not (o:IsA('WeldConstraint') or o:IsA('JointInstance')) or state.joints[o] then return end
        state.joints[o]=true
        table.insert(links,o:GetPropertyChangedSignal('Part0'):Connect(evaluate))
        table.insert(links,o:GetPropertyChangedSignal('Part1'):Connect(evaluate))
        table.insert(links,o.AncestryChanged:Connect(evaluate))
        evaluate()
    end
    log('WEATHER_OBJECT','event='..state.number..'; reason='..reason..'; path='..root:GetFullName())
    table.insert(links,root.DescendantAdded:Connect(function(o) task.defer(function() if active then add(o) end end) end))
    for _,o in ipairs(root:GetDescendants()) do add(o) end
    evaluate()
    -- Recheck endpoints that may be assigned after the object is parented.
    for _,delay in ipairs({0.1,0.5,1,2}) do task.delay(delay,evaluate) end
end
local function safeInspect(o,reason)
    if active and o.Name=='Weather Potion' then
        local ok,err=pcall(inspect,o,reason)
        if not ok then log('ERROR',err) end
    end
end
table.insert(links,W.DescendantAdded:Connect(function(o)
    if o.Name=='Weather Potion' then task.defer(function() safeInspect(o,'NEW') end) end
end))
local textSeen=setmetatable({},{__mode='k'})
local function checkText(text,source)
    if not active then return end
    text=tostring(text):gsub('<[^>]+>',''):gsub('[\r\n]',' ')
    local normalized=text:lower():match('^%s*(.-)%s*$')
    -- Accept only the exact observed notification path AND observed label.
    -- A label alone (including a purchase notice) is never enough: require weld correlation.
    local expected='Players.'..Players.LocalPlayer.Name..'.PlayerGui.Text Notifications.Frame.EventTile.TextFrame.Label'
    if source~=expected then return end
    local state=nil
    for _,candidate in ipairs(weatherStates) do
        if normalized==candidate.label:lower() then state=candidate; break end
    end
    if not state then return end
    local now=os.clock()
    if now-state.lastNoticeAt<12 then return end
    state.lastNoticeAt=now; state.lastLabelAt=now
    log(state.key..'_EVENT_LABEL',source..' | '..text)
    if now-state.lastAccepted<1800 then return end -- merchant-reported per-weather window
    state.lastAccepted=now
    state.at=now; state.epoch=os.time(); state.noticeText=text
    log(state.key..'_START_TEXT',source..' | '..text)
    correlate(state)
    local thisNotice=state.at
    task.delay(8.2,function() if active and state.at==thisNotice then correlate(state,true) end end)
end
local function watchText(o)
    if textSeen[o] or o:IsDescendantOf(host) then return end
    if not (o:IsA('TextLabel') or o:IsA('TextButton') or o:IsA('TextBox')) then return end
    textSeen[o]=true
    -- Ignore initial text: it may be an old announcement. Observe changes only.
    table.insert(links,o:GetPropertyChangedSignal('Text'):Connect(function()
        checkText(o.Text,o:GetFullName())
    end))
end
for _,o in ipairs(gui:GetDescendants()) do watchText(o) end
 table.insert(links,gui.DescendantAdded:Connect(function(o)
    task.defer(function()
        if not active or not o.Parent or o:IsDescendantOf(host) then return end
        watchText(o)
        if o:IsA('TextLabel') or o:IsA('TextButton') then checkText(o.Text,o:GetFullName()) end
    end)
end))
local chat=game:GetService('TextChatService')
table.insert(links,chat.MessageReceived:Connect(function(message)
    -- Player-authored chat cannot establish a weather announcement.
    if message.TextSource==nil then checkText(message.Text,'SYSTEM_CHAT') end
end))
log('START','Aurora + Meteor. All players. Direct weld ownership + exact observed weather labels. Temporal candidates ONLY, not authoritative activation. No scoring changes. No observer timeout. Per-weather duration/lock=1800sec. Web delivery requires connection+send ON.')
local folder=W:FindFirstChild('CosmeticFolder')
if folder then for _,o in ipairs(folder:GetDescendants()) do safeInspect(o,'EXISTING') end end
local function stop()
    if not active then return end
    log('STOP','weatherObjects='..eventNumber..'; records='..records..'; pengamatan dihentikan manual atau logger ditutup')
    active=false
    for _,c in ipairs(links) do c:Disconnect() end
end
hub.stopWeather=stop
button.Activated:Connect(licenseGuard.guard(function()
    stop(); button.Text='Pengamatan dihentikan. Koneksi rekap tetap berjalan.\nMuat ulang logger untuk sesi pengamatan baru.'; button.Active=false
end))
screen.Destroying:Connect(stop)
task.spawn(function()
    while active and not disposed do
        task.wait(60)
        if disposed or not active then break end
        for i=#links,1,-1 do
            if not links[i].Connected then table.remove(links,i) end
        end
    end
end)
-- No ten-minute timeout. This worker lives until the shared logger GUI is destroyed.
task.spawn(function()
    while not disposed and screen.Parent do
        task.wait(2)
        if disposed or not screen.Parent then break end
        for i=#pendingAurora,1,-1 do
            local job=pendingAurora[i]
            if os.time()-job.payload.captured_at>120 then
                record('WEB_EXPIRED','Kandidat tidak terkirim dalam 120 detik; periksa koneksi. Tidak dikirim sebagai aktivasi baru.')
                table.remove(pendingAurora,i)
            elseif masterEnabled and enabled and activeUrl and os.clock()-job.attemptAt>=5 then
                job.attemptAt=os.clock()
                local url=activeUrl
                local ok,response=pcall(function()
                    local sender=transport(); if not sender then error('Transport tidak tersedia') end
                    return sender({Url=url,Method='POST',Headers={['Content-Type']='application/json'},Body=HttpService:JSONEncode(job.payload)})
                end)
                local decoded,body=false,nil
                if ok and type(response)=='table' and tonumber(response.StatusCode or response.Status)==200 and type(response.Body)=='string' then
                    decoded,body=pcall(function() return HttpService:JSONDecode(response.Body) end)
                end
                if decoded and type(body)=='table' and ((job.payload.type=='aurora_activation_candidate' and body.aurora_received) or (job.payload.type=='meteor_activation_candidate' and body.meteor_received)) then
                    record('WEB_ACCEPTED',job.weatherName..': '..(body.player_name and ('Nama rekap='..body.player_name..'; conflict='..tostring(body.conflict)) or 'Nama belum cocok/duplikat; periksa penanda cuaca di web'))
                    if screen.Parent then button.Text=job.weatherName..': laporan diterima web\n'..tostring(body.player_name or 'Periksa penanda cuaca di web')..'\nPemantauan tetap aktif. Klik untuk berhenti.' end
                    table.remove(pendingAurora,i)
                else record('WEB_RETRY','Laporan belum diterima; coba lagi. Antrean tangkapan tidak diubah.') end
            end
        end
    end
end)
task.spawn(function()
    while not disposed and (active or head<=tail) do
        for _=1,10 do
            if head>tail then break end
            print(queue[head]); queue[head]=nil; head=head+1
        end
        if head>tail then queue={}; head=1; tail=0 end
        task.wait(0.1)
    end
end)

end

end
open.Text="BUKA LOGGER PRODUKSI"
info.Text="Logger PRODUKSI. Siapkan URL melalui AKUN / LISENSI terlebih dahulu. Antrean uji terpisah; koneksi dan kirim harus dinyalakan manual."
open.Activated:Connect(licenseGuard.guard(function()
    if loaded then return end
    if playerGui:FindFirstChild("FishCatchLoggerPanel") or _G.__FishCatchLoggerConnection then hub.log("LOGGER","Logger lain masih ada; tidak diganti otomatis.");return end
    loaded=true;hub.loggerLoading=true
    local ok,err=pcall(runLogger,loggerPage)
    hub.loggerLoading=false
    if ok then info.Visible=false;open.Visible=false;hub.log("LOGGER","Kontrol uji dimuat. Koneksi dan kirim masih OFF; periksa tujuan HTTPS dan File OK sebelum menyalakan manual.")
    else hub.log("ERROR LOGGER","Kontrol logger uji belum berhasil dimuat; jangan jalankan ulang sebelum memeriksa antrean.");info.Text="Gagal memuat logger. Periksa Log tanpa membuang antrean." end
end))
end
do
local speedPage=pages["Ranking Speed"]
local info=label(speedPage,"Ranking tempo sesi berdasarkan animasi yang teramati, bukan bukti jumlah tangkapan atau penggunaan skrip. Mulai manual; ganti menu dan minimize tidak mereset data.",12,110)
local open=make("TextButton",{Text="MULAI PENGAMATAN",Position=UDim2.fromOffset(8,135),Size=UDim2.fromOffset(240,38),BackgroundColor3=purple,TextColor3=white,Font=Enum.Font.Gotham,TextSize=14},speedPage)
local loaded=false
local function runSpeed(host)
-- DNA Tempo S02: observed fishing animation ranking. Separate from R8. No HTTP or scoring.
-- Animation matched 10 actual catches near and far on one test account, not universally verified.
local Players=game:GetService('Players')
local gui=Players.LocalPlayer:WaitForChild('PlayerGui')
assert(not gui:FindFirstChild('DNA_TEMPO_S02'),'Daftar tempo sudah terbuka')
local screen=Instance.new('Frame');screen.Name='DNA_TEMPO_S02';screen.Size=UDim2.fromScale(1,1);screen.BackgroundTransparency=1;screen.Parent=host
local frame=Instance.new('Frame');frame.Size=UDim2.fromOffset(520,390);frame.Position=UDim2.new(0,15,0,90)
frame.BackgroundColor3=Color3.fromRGB(22,28,39);frame.Parent=screen
local function button(text,x,y,w)
 local b=Instance.new('TextButton');b.Text=text;b.Size=UDim2.fromOffset(w,30);b.Position=UDim2.fromOffset(x,y);b.TextSize=13;b.Parent=frame;return b
end
local minimize=button('Tempo Sesi | minimize',5,5,330)
local reset=button('Reset data',340,5,100)
local close=button('Tutup',445,5,70)
local note=Instance.new('TextLabel');note.Size=UDim2.new(1,-14,0,62);note.Position=UDim2.fromOffset(7,40)
note.BackgroundTransparency=1;note.TextColor3=Color3.fromRGB(225,235,245);note.TextSize=13;note.TextWrapped=true
note.Text='Peringkat sepanjang sesi, tidak hilang setelah 30 detik. Minimal 10 kejadian dan 9 selang valid. Data lama tetap terlihat saat pemain jeda/keluar. Bukan bukti script.';note.Parent=frame
local scroll=Instance.new('ScrollingFrame');scroll.Size=UDim2.new(1,-14,1,-115);scroll.Position=UDim2.fromOffset(7,108)
scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=12;scroll.ScrollBarImageColor3=Color3.fromRGB(100,200,255);scroll.AutomaticCanvasSize=Enum.AutomaticSize.None;scroll.ScrollingDirection=Enum.ScrollingDirection.Y;scroll.ScrollingEnabled=true;scroll.Active=true;scroll.CanvasSize=UDim2.new();scroll.Parent=frame
local output=Instance.new('TextLabel');output.Size=UDim2.new(1,-20,0,1);output.AutomaticSize=Enum.AutomaticSize.None
output.BackgroundTransparency=1;output.TextColor3=Color3.fromRGB(230,240,250);output.Font=Enum.Font.Code;output.TextSize=13
output.TextWrapped=true;output.TextXAlignment=Enum.TextXAlignment.Left;output.TextYAlignment=Enum.TextYAlignment.Top;output.Parent=scroll
local TextService=game:GetService('TextService')
local footer=Instance.new('TextLabel');footer.BackgroundTransparency=1;footer.TextColor3=Color3.fromRGB(130,215,255)
footer.Text='Scroll di dalam daftar untuk melihat peringkat berikutnya';footer.TextSize=12;footer.TextWrapped=true;footer.Parent=frame
local function fitPanel()
 local camera=workspace.CurrentCamera
 local viewport=camera and camera.ViewportSize or Vector2.new(800,600)
 local width, height = 430,380
 frame.Position=UDim2.fromOffset(0,0);frame.Size=UDim2.fromScale(1,1)
 minimize.Size=UDim2.new(1,-190,0,30)
 reset.Position=UDim2.new(1,-175,0,5);reset.Size=UDim2.fromOffset(100,30)
 close.Position=UDim2.new(1,-70,0,5);close.Size=UDim2.fromOffset(65,30)
 local noteHeight=math.ceil(TextService:GetTextSize(note.Text,note.TextSize,note.Font,Vector2.new(width-14,1000000)).Y)+10
 note.Size=UDim2.new(1,-14,0,noteHeight)
 local top=40+noteHeight+6
 scroll.Position=UDim2.fromOffset(7,top);scroll.Size=UDim2.new(1,-14,1,-top-35)
 footer.Position=UDim2.new(0,7,1,-32);footer.Size=UDim2.new(1,-14,0,30)
 -- Explicit measurement avoids relying on AutomaticCanvasSize + AutomaticSize interaction.
 local textWidth=math.max(80,width-34)
 local textHeight=math.ceil(TextService:GetTextSize(output.Text,output.TextSize,output.Font,Vector2.new(textWidth,1000000)).Y)+30
 output.Size=UDim2.new(1,-20,0,textHeight)
 scroll.CanvasSize=UDim2.fromOffset(0,textHeight)
 local oldY=scroll.CanvasPosition.Y
 scroll.CanvasPosition=Vector2.new(0,math.max(0,math.min(oldY,textHeight-math.max(1,height-top-35))))
end
local restore=Instance.new('TextButton');restore.Size=UDim2.fromOffset(145,35);restore.Position=frame.Position;restore.Text='Buka Tempo Mancing';restore.Visible=false;restore.Parent=screen
minimize.Text='Ranking Speed | sesi ini'
minimize.Active=false
restore.Visible=false
restore.Activated:Connect(licenseGuard.guard(function()frame.Visible=true;restore.Visible=false end))
local active=true;local states={};local globalLinks={};local animationId='117319000848286'
local function disconnect(list)for _,c in ipairs(list)do c:Disconnect()end end
local function newSegment(state)
 state.segmentCount=0;state.previous=nil
end
local function median(values)
 if #values==0 then return nil end
 local sorted={};for _,v in ipairs(values)do table.insert(sorted,v)end;table.sort(sorted)
 local mid=math.floor(#sorted/2)+1
 if #sorted%2==1 then return sorted[mid]end
 return (sorted[mid-1]+sorted[mid])/2
end
local function unavailable(state)
 if state.available then state.breaks=state.breaks+1;newSegment(state)end
 state.available=false;state.animator=nil
end
local function bindCharacter(state,character)
 disconnect(state.characterLinks);state.characterLinks={}
 if state.available then state.breaks=state.breaks+1 end
 newSegment(state);state.available=false;state.animator=nil;state.character=character
 local function attach(animator)
  if not active or state.character~=character or state.animator==animator then return end
  if state.animationLink then state.animationLink:Disconnect()end
  if state.available then state.breaks=state.breaks+1;newSegment(state)end
  state.animator=animator;state.available=true
  state.animationLink=animator.AnimationPlayed:Connect(function(track)
   if not active or not state.available or state.animator~=animator then return end
   local anim=track.Animation;local id=anim and anim.AnimationId:match('%d+')
   if id~=animationId then return end
   local now=os.clock();state.total=state.total+1;state.segmentCount=state.segmentCount+1
   if state.previous then
    table.insert(state.gaps,now-state.previous)
    state.medianDirty=true
   end
   state.previous=now;state.last=now
  end)
 end
 for _,o in ipairs(character:GetDescendants())do if o:IsA('Animator')then attach(o);break end end
 table.insert(state.characterLinks,character.DescendantAdded:Connect(function(o)if o:IsA('Animator')then attach(o)end end))
 table.insert(state.characterLinks,character.AncestryChanged:Connect(function()
  if not character:IsDescendantOf(workspace)then unavailable(state)end
 end))
end
local function add(player)
 local state=states[player.UserId]
 if state and state.present then return end
 if state then
  state.player=player;state.present=true;state.links={};state.characterLinks={}
 else
  state={player=player,present=true,total=0,segmentCount=0,gaps={},breaks=0,available=false,characterLinks={},links={},medianDirty=true}
 end
 states[player.UserId]=state
 table.insert(state.links,player.CharacterAdded:Connect(function(c)bindCharacter(state,c)end))
 table.insert(state.links,player.CharacterRemoving:Connect(function()unavailable(state)end))
 if player.Character then bindCharacter(state,player.Character)end
end
for _,p in ipairs(Players:GetPlayers())do add(p)end
table.insert(globalLinks,Players.PlayerAdded:Connect(add))
table.insert(globalLinks,Players.PlayerRemoving:Connect(function(p)
 local s=states[p.UserId];if not s then return end
 disconnect(s.links);disconnect(s.characterLinks);if s.animationLink then s.animationLink:Disconnect()end
 unavailable(s);s.present=false;s.character=nil;s.links={};s.characterLinks={}
end))
local function render()
 local ranked,pending={},{};local now=os.clock()
 for _,s in pairs(states)do
  local valid=s.character and s.character:IsDescendantOf(workspace) and s.animator and s.animator:IsDescendantOf(s.character)
  if s.available and not valid then unavailable(s)end
  -- Reacquire an existing animator after streaming/reappearance without requiring respawn.
  if s.present and not s.available and s.player.Character and s.player.Character:IsDescendantOf(workspace)then
   local a=s.player.Character:FindFirstChildWhichIsA('Animator',true)
   if a then bindCharacter(s,s.player.Character)end
  end
  if s.medianDirty then s.cachedMedian=median(s.gaps);s.medianDirty=false end
  local m=s.cachedMedian
  local row={s=s,m=m}
  if s.total>=10 and #s.gaps>=9 and m and m>0 then table.insert(ranked,row)
  else table.insert(pending,row)end
 end
 table.sort(ranked,function(a,b)if a.m==b.m then return a.s.player.Name<b.s.player.Name end;return a.m<b.m end)
 table.sort(pending,function(a,b)return a.s.player.Name<b.s.player.Name end)
 local lines={'URUTAN TERCEPAT | median seluruh selang sesi',''}
 for i,r in ipairs(ranked)do
  local s=r.s
  local status=not s.present and 'keluar server' or not s.available and 'pengamatan terputus' or s.last and now-s.last>30 and 'tidak ada kejadian >30 dtk' or 'kejadian terbaru tersedia'
  table.insert(lines,string.format('%d. %s (@%s)\n   %.3f dtk/siklus | %.1f siklus/menit* | total %d | selang %d | putus %d\n   %s',i,s.player.DisplayName,s.player.Name,r.m,60/r.m,s.total,#s.gaps,s.breaks,status))
 end
 if #ranked==0 then table.insert(lines,'Menunggu minimal 10 kejadian dan 9 selang valid per pemain.')end
 table.insert(lines,'\nBELUM MASUK PERINGKAT')
 for _,r in ipairs(pending)do
  local s=r.s;local reason='data belum cukup '..s.total..'/10; selang '..#s.gaps..'/9'
  if not s.present then reason=reason..'; keluar server' elseif not s.available then reason=reason..'; pengamatan terputus' end
  table.insert(lines,s.player.DisplayName..' (@'..s.player.Name..') | '..reason..' | total '..s.total..' | putus '..s.breaks)
 end
 table.insert(lines,'\n*60 / median selang, bukan jumlah tangkapan aktual satu menit. Jeda saat karakter tetap terpantau ikut memengaruhi tempo. Selang melintasi putus pengamatan tidak dihitung. Data yang tidak diterima tanpa putus karakter bisa terlewat. Data sesi tidak disimpan ke disk.')
 output.Text=table.concat(lines,'\n')
 fitPanel()
end
reset.Activated:Connect(licenseGuard.guard(function()
 for _,s in pairs(states)do s.total=0;s.breaks=0;s.last=nil;s.gaps={};s.cachedMedian=nil;s.medianDirty=true;newSegment(s)end
 render()
end))
local function stop()
 if not active then return end;active=false;disconnect(globalLinks)
 for _,s in pairs(states)do disconnect(s.links);disconnect(s.characterLinks);if s.animationLink then s.animationLink:Disconnect()end end
end
close.Text='STOP'
close.Activated:Connect(licenseGuard.guard(function()stop();close.Text='STOPPED' end))
hub.stopSpeed=function() stop();close.Text='STOPPED' end
hub.screen.Destroying:Connect(function() if screen.Parent then screen:Destroy() end end)
screen.Destroying:Connect(stop)
task.spawn(function()while active do render();task.wait(1)end end)

end
open.Activated:Connect(licenseGuard.guard(function()
    if loaded then return end
    loaded=true
    local ok,err=pcall(runSpeed,speedPage)
    if ok then info.Visible=false;open.Visible=false;hub.log("SPEED","Pengamatan dimulai. STOP menghentikan pengamatan, data sesi tetap ditampilkan.")
    else hub.log("ERROR SPEED",tostring(err)) end
end))
end



return {
 isOpen=function() return screen.Parent~=nil end,
 canClose=function() if hub.loggerLoading then return false,"Logger masih dimuat. Tunggu, jangan tutup panel." end if hub.canCloseLogger then return hub.canCloseLogger() end return true end,
 stopLogger=function() if hub.stopLogger then pcall(hub.stopLogger) end end,
 canSetupLogger=function() return not hub.loggerLoading and (not hub.loggerBusy or not hub.loggerBusy()) end,
 setLoggerURL=function(value) if hub.setLoggerURL then return hub.setLoggerURL(value) end return true end,
 suspend=function() stopModules();hub.alive=false;if hub.setLoggerView then hub.setLoggerView(false) end;if screen.Parent then screen.Enabled=false end end,
 resume=function() hub.alive=true;if hub.setLoggerView then hub.setLoggerView(true) end;if screen.Parent then screen.Enabled=true end end,
 finalize=function()
  if hub.canCloseLogger then local ok=hub.canCloseLogger();if not ok then return false end end
  stopModules();hub.alive=false
  if hub.closeLogger then pcall(hub.closeLogger) end
  for _,connection in ipairs(dragConnections) do pcall(function() connection:Disconnect() end) end
  if screen.Parent then screen:Destroy() end
  return true
 end
}

end

-- DNA by Panda | LOGIN + REGISTER WEB DNA PRODUKSI v3
-- Production endpoint: https://dna-panda.duckdns.org over HTTPS.
-- Requires the production DNA license API over HTTPS.
-- Use ONLY prototype accounts/passwords. Executor code and memory are not secret storage.
-- Production logger. Session token stays in RAM; old and test queues are never imported.
-- One global account session: a new login here replaces this account's web/client login.
-- Password display is masked, then cleared. Session bearer is kept only in local Lua memory.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local JSON=game:GetService("HttpService")
local player=Players.LocalPlayer
local gui=player and player:WaitForChild("PlayerGui",10)
if not gui then warn("[DNA LOGIN UJI] PlayerGui belum siap.");return end
if gui:FindFirstChild("DNA_License_Login_Test") then
 warn("[DNA LOGIN UJI] Panel login uji sudah terbuka. Tutup lewat X sebelum membuka lagi.");return
end
local BASE="https://dna-panda.duckdns.org"
local APP="DNA_WEB_SCRIPT_LOGGER_PROD_V1"
local screen=Instance.new("ScreenGui")
screen.Name="DNA_License_Login_Test";screen.ResetOnSpawn=false;screen.DisplayOrder=121
screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;screen.Parent=gui
local panel=Instance.new("Frame")
panel.Size=UDim2.fromOffset(380,560);panel.Position=UDim2.fromOffset(18,45)
panel.BackgroundColor3=Color3.fromRGB(29,24,40);panel.BorderSizePixel=0;panel.Parent=screen
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=panel
local scale=Instance.new("UIScale")
local camera=workspace.CurrentCamera
scale.Scale=camera and math.min(0.9,(camera.ViewportSize.X-36)/380,(camera.ViewportSize.Y-80)/560) or 0.75
scale.Parent=panel
local function label(value,x,y,w,h,size)
 local o=Instance.new("TextLabel");o.Text=value;o.Position=UDim2.fromOffset(x,y);o.Size=UDim2.fromOffset(w,h)
 o.BackgroundTransparency=1;o.TextColor3=Color3.fromRGB(241,233,250);o.TextSize=size or 12;o.Font=Enum.Font.Gotham
 o.TextWrapped=true;o.TextXAlignment=Enum.TextXAlignment.Left;o.TextYAlignment=Enum.TextYAlignment.Top;o.Parent=panel;return o
end
local function box(placeholder,x,y,w)
 local o=Instance.new("TextBox");o.PlaceholderText=placeholder;o.Text="";o.ClearTextOnFocus=false
 o.Position=UDim2.fromOffset(x,y);o.Size=UDim2.fromOffset(w,32);o.BackgroundColor3=Color3.fromRGB(47,37,61)
 o.TextColor3=Color3.new(1,1,1);o.PlaceholderColor3=Color3.fromRGB(174,164,188)
 o.TextXAlignment=Enum.TextXAlignment.Left;o.Font=Enum.Font.Code;o.TextSize=13;o.BorderSizePixel=0;o.Parent=panel
 local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,8);pad.PaddingRight=UDim.new(0,8);pad.Parent=o
 return o
end
local function button(value,x,y,w)
 local o=Instance.new("TextButton");o.Text=value;o.Position=UDim2.fromOffset(x,y);o.Size=UDim2.fromOffset(w,32)
 o.BackgroundColor3=Color3.fromRGB(109,66,165);o.TextColor3=Color3.new(1,1,1);o.Font=Enum.Font.GothamBold
 o.TextSize=12;o.BorderSizePixel=0;o.Parent=panel;return o
end
local title=label("DNA by Panda | Web DNA Produksi",12,10,324,28,14)
title.Font=Enum.Font.GothamBold;title.Active=true
local closeButton=button("X",340,8,28);closeButton.Size=UDim2.fromOffset(28,26)
closeButton.BackgroundColor3=Color3.fromRGB(132,41,61)
label("PRODUKSI. Pakai email akun salinan Web DNA.",12,42,356,20)
local userBox=box("Email akun salinan Web DNA uji",12,68,356)
userBox.Text=""
local passwordBox=box("",12,108,244)
local showPasswordButton=button("TAMPILKAN",264,108,104)
passwordBox.TextTransparency=1
local passwordMask=Instance.new("TextLabel")
passwordMask.Position=UDim2.fromOffset(8,0);passwordMask.Size=UDim2.new(1,-16,1,0)
passwordMask.BackgroundTransparency=1;passwordMask.Text="Password akun uji"
passwordMask.TextColor3=Color3.fromRGB(174,164,188);passwordMask.Font=Enum.Font.Code;passwordMask.TextSize=13
passwordMask.TextXAlignment=Enum.TextXAlignment.Left;passwordMask.TextTruncate=Enum.TextTruncate.AtEnd
-- Keep the editable TextBox above its visual mask so clicks reach the input.
passwordMask.Position=passwordBox.Position;passwordMask.Size=passwordBox.Size
passwordMask.BackgroundColor3=passwordBox.BackgroundColor3;passwordMask.BorderSizePixel=0
passwordMask.ZIndex=passwordBox.ZIndex;passwordMask.Active=false;passwordMask.Selectable=false
passwordMask.Parent=panel
local maskPadding=Instance.new("UIPadding");maskPadding.PaddingLeft=UDim.new(0,8);maskPadding.PaddingRight=UDim.new(0,8);maskPadding.Parent=passwordMask
passwordBox.ZIndex=passwordMask.ZIndex+1
local confirmBox=box("",12,148,356)
confirmBox.TextTransparency=1
local confirmMask=passwordMask:Clone();confirmMask.Text="Ulangi password (khusus REGISTER)"
confirmMask.Position=confirmBox.Position;confirmMask.Size=confirmBox.Size;confirmMask.Parent=panel
confirmBox.ZIndex=confirmMask.ZIndex+1
local loginButton=button("LOGIN",12,190,110)
local registerButton=button("REGISTER",134,190,110)
local logoutButton=button("LOGOUT",256,190,112)
local rememberButton=button("INGAT SAYA: OFF",12,228,356)
local accountLabel=label("Belum login.",12,266,356,40)
local codeBox=box("Kode aktivasi BARU dari admin (opsional)",12,309,356)
local claimButton=button("KLAIM SEKALI",12,350,172)
local refreshButton=button("PERIKSA AKSES",196,350,172)
local featureButton=button("BUKA DNA GABUNGAN UJI",12,391,356)
local setupLoggerButton=button("SIAPKAN URL LOGGER UJI",12,431,356)
local statusLabel=label("Server lokal harus tetap berjalan. Login akan menggantikan sesi akun yang sama di tempat lain.",12,471,356,49)
label("Ingat saya menyimpan token di perangkat. Hanya perangkat pribadi. LOGOUT menghapusnya.",12,528,356,27,10)
local alive,busy=true,false
local generation=0
local token,account,license=nil,nil,nil
local networkFault=false
local passwordShown=false
local links={}
local function connect(signal,fn)
 local c=signal:Connect(fn);links[#links+1]=c
end
local function show(text)
 if alive and screen.Parent then statusLabel.Text=text end
end
local function updatePasswordMasks()
 for _,item in ipairs({{passwordBox,passwordMask,"Password akun uji"},{confirmBox,confirmMask,"Ulangi password (khusus REGISTER)"}}) do
  local field,mask,placeholder=item[1],item[2],item[3]
  local length=utf8.len(field.Text) or #field.Text
  if length>256 then field.Text="";length=0;show("Password maksimum 256 karakter.") end
  field.TextTransparency=passwordShown and 0 or 1
  field.BackgroundTransparency=(not passwordShown or length==0) and 1 or 0
  mask.Visible=not passwordShown or length==0
  mask.Text=length>0 and string.rep("*",length) or placeholder
  mask.TextColor3=length>0 and Color3.new(1,1,1) or Color3.fromRGB(174,164,188)
 end
 showPasswordButton.Text=passwordShown and "SEMBUNYIKAN" or "TAMPILKAN"
end
local function clearPasswords()
 passwordShown=false;passwordBox.Text="";confirmBox.Text="";updatePasswordMasks()
end
local function findRequest()
 if type(request)=="function" then return request end
 if type(http_request)=="function" then return http_request end
 if type(syn)=="table" and type(syn.request)=="function" then return syn.request end
 if type(http)=="table" and type(http.request)=="function" then return http.request end
 if type(fluxus)=="table" and type(fluxus.request)=="function" then return fluxus.request end
end
local function api(path,method,data,bearer)
 local send=findRequest()
 if not send then return 0,{error="Fungsi HTTP request tidak tersedia."} end
 local headers={Accept="application/json"}
 local options={Url=BASE..path,Method=method,Headers=headers,Timeout=8}
 if data then
  headers["Content-Type"]="application/json"
  local encoded,body=pcall(function() return JSON:JSONEncode(data) end)
  if not encoded then return 0,{error="Format permintaan lokal tidak valid."} end
  options.Body=body
 end
 if bearer then headers.Authorization="Bearer "..bearer end
 local ok,response=pcall(send,options)
 if not ok or type(response)~="table" then
  -- Do not display executor exceptions: some adapters include the request body in errors.
  return 0,{error="Permintaan jaringan gagal. Detail rahasia tidak ditampilkan."}
 end
 local code=tonumber(response.StatusCode or response.Status or response.status_code or response.status) or 0
 local raw=response.Body or response.body
 if type(raw)~="string" or #raw>65536 then return 0,{error="Respons server tidak dikenali."} end
 local decoded,value=pcall(function() return JSON:JSONDecode(raw) end)
 if not decoded or type(value)~="table" then return 0,{error="Respons bukan JSON salinan Web DNA. Periksa koneksi HTTPS ke web DNA."} end
 return code,value
end
local remember=false
local remembered=nil
local cachePath="dna_remember_prod_r"..tostring(player.UserId)..".json"
local function forgetRemembered()
 remembered=nil
 if type(delfile)=="function" then pcall(delfile,cachePath) end
 if type(writefile)=="function" then pcall(writefile,cachePath,"{}") end
end
local function saveRemembered()
 if not remember or not token or not account then return false end
 local data={app=APP,email=account.username,token=token,roblox=player.UserId}
 local ok=pcall(function() writefile(cachePath,JSON:JSONEncode(data)) end)
 if ok then remembered=data end
 return ok
end
if type(readfile)=="function" and type(writefile)=="function" then
 local ok,data=pcall(function()
  local raw=readfile(cachePath)
  if #raw>4096 then return nil end
  return JSON:JSONDecode(raw)
 end)
 if ok and type(data)=="table" and data.app==APP and data.roblox==player.UserId and type(data.email)=="string" and #data.email<=254 and type(data.token)=="string" and #data.token>=20 and #data.token<=128 then
  remembered=data;remember=true;userBox.Text=data.email
  rememberButton.Text="INGAT SAYA: ON"
 end
end
local function clearSession(preserveRemembered)
 if not preserveRemembered then forgetRemembered() end
 licenseGuard.retire();licenseGuard.lastConfirmed=0;panel.Visible=true
 token=nil;account=nil;license=nil;networkFault=false
 clearPasswords();codeBox.Text=""
end
local function date(value)
 if type(value)~="number" then return "-" end
 local ok,result=pcall(os.date,"%d/%m/%Y %H:%M:%S",value)
 return ok and result or "-"
end
local function render()
 if not alive or not screen.Parent then return end
 local logged=token~=nil
 userBox.TextEditable=not logged and not busy
 passwordBox.TextEditable=not logged and not busy
 confirmBox.TextEditable=not logged and not busy
 codeBox.TextEditable=logged and not busy
 local function enable(o,value)
  value=value==true
  o.Active=value;o.AutoButtonColor=value;o.TextTransparency=value and 0 or 0.55
 end
 enable(loginButton,not logged and not busy)
 enable(registerButton,not logged and not busy)
 enable(showPasswordButton,not logged and not busy)
 enable(logoutButton,logged and not busy)
 enable(claimButton,logged and not busy and account and (account.role=="user" or account.role=="admin") and license and license.active~=true)
 enable(refreshButton,logged and not busy)
 enable(featureButton,logged and not busy)
 enable(setupLoggerButton,logged and not busy and license and license.active==true)
 if not logged then accountLabel.Text="BELUM LOGIN\nGunakan email dan password akun WEB DNA PRODUKSI."
 else
  local allowed=license and license.active==true and not networkFault
  accountLabel.Text="Akun: "..tostring(account and account.username or "-").."\nStatus: "..tostring(license and license.status or "belum diperiksa").." | Akses: "..(allowed and "AKTIF" or "TERKUNCI").."\nBerakhir: "..date(license and license.expires_at)
 end
end
local function failure(code,data)
 if code==401 then
  clearSession()
  show("Sesi tidak berlaku atau digantikan login lain. Login kembali jika diperlukan.")
 else
  if code==0 or code>=500 then
   if os.clock()-licenseGuard.lastConfirmed>30 then networkFault=true end
   show("Koneksi sementara terganggu. Login tetap disimpan; akses dijeda jika konfirmasi terakhir melewati 30 detik.")
   return
  end
  networkFault=true
  show(type(data.error)=="string" and data.error or ("Permintaan ditolak, HTTP "..tostring(code)))
 end
end
local function install(data)
 if data.app~=APP or type(data.account)~="table" or type(data.license)~="table" or type(data.account.username)~="string" or type(data.account.id)~="number" or data.account.id<1 or data.account.id%1~=0 or type(data.account.web_active)~="boolean" or type(data.license.active)~="boolean" then
  networkFault=true;show("Respons status tidak cocok. Fitur contoh tetap terkunci.");return false
 end
 local wasActive=license and license.active==true
 local wasWebActive=account and account.web_active==true
 account=data.account;license=data.license;networkFault=false;licenseGuard.lastConfirmed=os.clock()
 if wasWebActive and account.web_active~=true then
  local held=licenseGuard.hooks or licenseGuard.retained;if held then pcall(held.stopLogger) end
  show("Akses web nonaktif. Logger dihentikan; antrean tetap disimpan. Fitur script mengikuti lisensi terpisah.")
 end
 if wasActive and license.active~=true then show("Akses berubah menjadi "..tostring(license.status)..". Akses TERKUNCI; pesan izin sebelumnya tidak berlaku.") end
 return true
end
local function run(fn)
 if not alive or busy or not screen.Parent then return end
 busy=true;generation=generation+1
 local mine=generation
 render()
 task.delay(10,function()
  if alive and busy and generation==mine then
   if os.clock()-licenseGuard.lastConfirmed>30 then networkFault=true end
   show("Respons masih menunggu. Login tidak dihapus. Akses dijeda setelah 30 detik tanpa konfirmasi server.");render()
  end
 end)
 task.spawn(function()
  local ok=pcall(fn,function() return alive and screen.Parent and generation==mine end)
  if not alive or generation~=mine then return end
  if not ok then networkFault=true;show("Operasi uji gagal. Informasi rahasia tidak dicetak. Periksa server lokal.") end
  busy=false;render()
 end)
end
local function refresh(current,silent)
 local code,data=api("/api/client/access","GET",nil,token)
 if not current() then return end
 if code==200 then
  if install(data) and not silent then show("Status dibaca langsung dari server prototipe.") end
 else failure(code,data) end
end
connect(passwordBox:GetPropertyChangedSignal("Text"),updatePasswordMasks)
connect(confirmBox:GetPropertyChangedSignal("Text"),updatePasswordMasks)
updatePasswordMasks()
connect(showPasswordButton.Activated,function()
 if token or busy then return end
 passwordShown=not passwordShown;updatePasswordMasks()
end)
connect(rememberButton.Activated,function()
 if busy then return end
 if not remember and (type(writefile)~="function" or type(readfile)~="function") then show("Penyimpanan perangkat tidak tersedia; gunakan login biasa.");return end
 remember=not remember
 rememberButton.Text=remember and "INGAT SAYA: ON" or "INGAT SAYA: OFF"
 if not remember then forgetRemembered() elseif token and account then
  if not saveRemembered() then show("Token gagal disimpan. Login tetap aktif hanya di sesi ini.");return end
 end
 show(remember and "Hanya perangkat pribadi: token tersimpan bisa dipakai orang/script lain yang dapat membaca file. Password tidak disimpan." or "Login tersimpan dihapus dari cache aplikasi.")
end)
local function submit(registering)
 if token or busy then return end
 if not registering and remember and remembered and passwordBox.Text=="" and userBox.Text:lower():match("^%s*(.-)%s*$")==remembered.email then
  local saved=remembered.token
  run(function(current)
   show("Memeriksa sesi tersimpan ke server...")
   local code,data=api("/api/client/access","GET",nil,saved)
   if not current() then return end
   if code==200 then
    if install(data) then
     if account.username~=remembered.email then clearSession();show("Identitas sesi tidak cocok. Login ulang.");return end
     token=saved;show("Login tersimpan berhasil. Akses tetap mengikuti lisensi voucher.")
    end
   elseif code==401 then clearSession();show("Sesi tersimpan berakhir/dicabut. Isi password lalu LOGIN kembali.")
   else failure(code,data) end
  end)
  return
 end
 local name=userBox.Text:gsub("^%s+",""):gsub("%s+$","")
 local password=passwordBox.Text
 if name=="" or password=="" then show("Isi email dan password akun Web DNA produksi.");return end
 if registering then
  local length=utf8.len(password) or #password
  if length<12 or length>256 then show("Password REGISTER harus 12-256 karakter.");return end
  if password~=confirmBox.Text then show("Ulangi password harus sama. Gunakan TAMPILKAN untuk memeriksa.");return end
 end
 clearPasswords()
 run(function(current)
  show("Memastikan identitas server uji sebelum mengirim data akun...")
  local health,info=api("/api/client/health","GET")
  if not current() then password=nil;return end
  if health~=200 or info.app~=APP or info.local_test_only~=false then
   password=nil;networkFault=true;show("Server Web DNA uji belum dikenali. Data akun tidak dikirim. Periksa koneksi HTTPS ke web DNA.");return
  end
  show(registering and "Mendaftarkan akun pengguna uji..." or "Login akun uji...")
  local route=registering and "/api/client/register" or "/api/client/login"
  local code,data=api(route,"POST",{username=name,password=password})
  password=nil
  if not current() then
   if not registering and code==200 and type(data.token)=="string" then api("/api/client/logout","POST",{},data.token) end
   return
  end
  if registering then
   if code==201 then
    networkFault=false
    show("REGISTER berhasil. Isi password lagi lalu LOGIN. Lisensi script belum aktif; akses web terpisah menunggu admin.")
   else failure(code,data) end
   return -- Registration grants neither an admin role nor automatic activation/login.
  end
  if code~=200 then failure(code,data);return end
  if type(data.token)~="string" or #data.token<20 or #data.token>128 then networkFault=true;show("Token login tidak valid. Fitur tidak dibuka.");return end
  token=data.token;data.token=nil
  if install(data) then
   if remember and not saveRemembered() then show("Login berhasil tetapi token gagal disimpan di perangkat.");return end
   if not remember then forgetRemembered() end
   show("Login berhasil. "..(license.active==true and "Lisensi AKTIF. Tekan BUKA DNA GABUNGAN UJI." or "Lisensi belum aktif / sudah habis / dicabut. Klaim kode BARU bila disediakan admin.")) end
 end)
end
connect(loginButton.Activated,function() submit(false) end)
connect(registerButton.Activated,function() submit(true) end)
updatePasswordMasks()
connect(refreshButton.Activated,function()
 if not token then return end
 run(function(current) refresh(current,false) end)
end)
connect(claimButton.Activated,function()
 if not token or busy or not account or (account.role~="user" and account.role~="admin") or not license or license.active==true then return end
 local raw=codeBox.Text:gsub("^%s+",""):gsub("%s+$","")
 if raw=="" then show("Masukkan kode BARU dari admin. Jangan gunakan kode yang sudah diklaim.");return end
 codeBox.Text=""
 run(function(current)
  show("Mengirim klaim sekali untuk akun yang sedang login...")
  local code,data=api("/api/client/claim","POST",{code=raw},token)
  raw=nil
  if not current() then return end
  if code~=200 then failure(code,data);return end
  if type(data.active)~="boolean" then networkFault=true;show("Klaim belum dapat dikonfirmasi. Periksa akses sebelum mencoba lagi.");return end
  license=data;networkFault=false;show("Klaim berhasil. Masa aktif dimulai saat server menerima klaim.")
 end)
end)
connect(featureButton.Activated,function()
 if not token then return end
 run(function(current)
  local code,data=api("/api/client/feature","GET",nil,token)
  if not current() then return end
  if code==200 and data.app==APP and data.allowed==true then
   networkFault=false;licenseGuard.lastConfirmed=os.clock()
   if not licenseGuard.authorized() then show("Status lisensi perlu diperiksa sebelum membuka panel.");return end
   if licenseGuard.hooks and licenseGuard.hooks.isOpen() then panel.Visible=false;return end
   if licenseGuard.retained and licenseGuard.retained.isOpen() then
    if licenseGuard.owner~=account.id then show("Panel/antrean tersimpan milik akun lain. Login akun asal dahulu; antrean tidak dipindah atau dibuang.");return end
    licenseGuard.hooks=licenseGuard.retained;licenseGuard.retained=nil;licenseGuard.paused=false
    licenseGuard.hooks.resume();panel.Visible=false;show("Panel dipulihkan. Koneksi dan kirim tetap OFF; mulai manual setelah memeriksa antrean.");return
   end
   if gui:FindFirstChild("DNAUnifiedHub") or gui:FindFirstChild("FishCatchLoggerPanel") or gui:FindFirstChild("DNA_TEMPO_S02") or _G.__FishCatchLoggerConnection then show("Panel lama masih ada. Jangan diganti otomatis. Periksa Menunggu 0 dan File OK, lalu tutup manual.");return end
   licenseGuard.owner=account.id;licenseGuard.paused=false
   licenseGuard.namespace="dna_hub_license_prod_v1_u"..tostring(account.id).."_r"..tostring(player.UserId).."_"
   local ok,hooks=pcall(runLicensedHub,licenseGuard)
   if not ok or type(hooks)~="table" then
    local partial=gui:FindFirstChild("DNAUnifiedHub");if partial then partial:Destroy() end
    show("Panel gabungan uji belum berhasil dimuat. Tidak ada logger yang dijalankan.");return
   end
   licenseGuard.hooks=hooks
   if not licenseGuard.allowed() then licenseGuard.retire();show("Akses berubah saat panel dimuat. Panel ditutup.");return end
   panel.Visible=false;show("Panel uji dibuka. Gunakan SIAPKAN URL LOGGER dan periksa File OK; koneksi/kirim masih manual.")
  else failure(code,data) end
 end)
end)
connect(logoutButton.Activated,function()
 if not token or busy then return end
 run(function(current)
  local saved=token
  local code,data=api("/api/client/logout","POST",{},saved)
  if not current() then return end
  if code==200 or code==401 then clearSession();show("Logout uji selesai.") else failure(code,data) end
 end)
end)
local dragging,startPosition,origin,dragInput=false,nil,nil,nil
connect(title.InputBegan,function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true;startPosition=input.Position;origin=panel.Position;dragInput=input end
end)
connect(UIS.InputChanged,function(input)
 if not alive or not screen.Parent or not dragging then return end
 if input.UserInputType~=Enum.UserInputType.MouseMovement and input~=dragInput then return end
 local d=input.Position-startPosition
 panel.Position=UDim2.new(origin.X.Scale,origin.X.Offset+d.X,origin.Y.Scale,origin.Y.Offset+d.Y)
end)
connect(UIS.InputEnded,function(input)
 if input==dragInput or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false;dragInput=nil end
end)
connect(UIS.WindowFocusReleased,function() dragging=false;dragInput=nil end)
local function close()
 if not alive then return end
 local held=licenseGuard.hooks or licenseGuard.retained
 if held and held.isOpen() then
  local ok,reason=held.canClose();if not ok then panel.Visible=true;show(reason or "Antrean belum aman ditutup. Login/aktifkan kembali akun asal; jangan buang antrean.");return end
  held.finalize();licenseGuard.hooks=nil;licenseGuard.retained=nil;licenseGuard.owner=nil
 end
 alive=false;generation=generation+1
 local saved=token
 local preserve=remember and remembered and remembered.token==saved
 clearSession(preserve)
 for _,c in ipairs(links) do c:Disconnect() end
 if screen.Parent then screen:Destroy() end
 if saved and not preserve then task.spawn(function() api("/api/client/logout","POST",{},saved) end) end
end
connect(closeButton.Activated,close)
task.spawn(function()
 while alive and screen.Parent do
  task.wait(5)
  if alive and screen.Parent and token and not busy then run(function(current) refresh(current,true) end) end
 end
 if alive then close() end
end)
render()

-- Session bearer is inserted at send time; never stored in URL/outbox/settings.
local function heldHub() return licenseGuard.hooks or licenseGuard.retained end
local function sameHeldOwner()
 local held=heldHub()
 return account and (not held or licenseGuard.owner==account.id)
end
function licenseGuard.isLoggerURL(url)
 if type(url)~="string" or #url>2048 or not account or not sameHeldOwner() then return false end
 local uid,key=url:match("^https://dna%-panda%.duckdns%.org/api/hooks/(%d+)/([A-Za-z0-9_%-]+)$")
 return uid==tostring(account.id) and type(key)=="string" and #key>=20
end
function licenseGuard.isLoggerDestination(destination)
 if type(destination)~="string" or not account or not sameHeldOwner() then return false end
 return destination==BASE.."/api/hooks/"..tostring(account.id)
end
function licenseGuard.canLog()
 return licenseGuard.allowed() and account and account.web_active==true and sameHeldOwner()
end
local function inspectAfterDeliveryRejection(expectedToken)
 task.spawn(function()
  local code,data=api("/api/client/access","GET",nil,expectedToken)
  if not alive or token~=expectedToken then return end
  if code==200 then install(data)
  elseif code==401 then clearSession();show("Sesi script tidak berlaku. Koneksi dihentikan; antrean tetap disimpan.")
  elseif code==0 or code>=500 then networkFault=true;show("Koneksi pemeriksaan akses gagal. Kiriman ditahan; antrean tetap disimpan.") end
  render()
 end)
end
function licenseGuard.send(options)
 if not licenseGuard.canLog() then error("DNA_LOGGER_ACCESS_LOCKED") end
 if type(options)~="table" or options.Method~="POST" or not licenseGuard.isLoggerURL(options.Url) then error("DNA_LOGGER_TEST_DESTINATION_REFUSED") end
 local send=findRequest()
 if not send then error("DNA_LOGGER_NO_TRANSPORT") end
 local session=token
 local headers={Accept="application/json",["Content-Type"]="application/json",["X-DNA-Script-Session"]=session}
 local ok,response=pcall(send,{Url=options.Url,Method="POST",Headers=headers,Body=options.Body,Timeout=8,FollowRedirects=false})
 if not ok or type(response)~="table" then error("DNA_LOGGER_NETWORK_UNCONFIRMED") end
 local status=tonumber(response.StatusCode or response.Status or response.status_code or response.status) or 0
 if status==401 or status==403 then
  local held=heldHub();if held then pcall(held.stopLogger) end
  if alive and token==session then
   panel.Visible=true;show("Pengiriman ditolak server. Koneksi logger OFF; antrean tetap disimpan. Memeriksa sesi, lisensi, dan akses web...")
   inspectAfterDeliveryRejection(session)
  end
 elseif status==0 or status>=500 then
  local held=heldHub();if held then pcall(held.stopLogger) end
  if alive and token==session then networkFault=true;panel.Visible=true;show("Pengiriman belum dikonfirmasi. Koneksi OFF, antrean disimpan; periksa koneksi sebelum mulai manual.");render() end
 end
 -- A late successful durable ACK is still returned to the existing outbox worker.
 -- Do not discard it merely because the session changed while the request was in flight.
 return response
end

local setupConfirmUntil=0
local setupExpectedToken=nil
local setupRotate=false
local setupOwnerId=nil
connect(setupLoggerButton.Activated,function()
 if not token or busy or not account or not license or license.active~=true then return end
 if setupOwnerId~=account.id then setupOwnerId=account.id;setupRotate=false;setupConfirmUntil=0;setupExpectedToken=nil end
 if not sameHeldOwner() then show("Antrean panel tersimpan milik akun lain. Login akun asal dahulu; tidak dipindahkan.");return end
 local held=heldHub()
 if held and not held.canSetupLogger() then show("Matikan koneksi utama dan kirim, lalu tunggu pengiriman selesai sebelum menyiapkan URL.");return end
 if setupExpectedToken~=token or os.clock()>setupConfirmUntil then
  setupExpectedToken=token;setupConfirmUntil=os.clock()+15
  setupLoggerButton.Text=setupRotate and "YA, ROTASI KUNCI URL UJI" or "YA, BUAT URL LOGGER UJI"
  show(setupRotate and "Rotasi akan membuat URL lama tidak berlaku. Antrean tidak dihapus. Klik tombol yang sama lagi dalam 15 detik hanya jika URL tersimpan memang hilang." or "Buat koneksi webhook PRODUKSI untuk akun ini? Tidak menyalakan logger atau memutar ulang antrean. Klik tombol yang sama lagi dalam 15 detik.")
  task.delay(15,function()
   if alive and os.clock()>=setupConfirmUntil and not busy then setupLoggerButton.Text=setupRotate and "ROTASI KUNCI URL UJI" or "SIAPKAN URL LOGGER UJI" end
  end)
  return
 end
 setupConfirmUntil=0
 local rotate=setupRotate
 run(function(current)
  local code,data=api("/api/client/logger-setup","POST",{confirm=true,rotate=rotate},token)
  if not current() then return end
  setupLoggerButton.Text="SIAPKAN URL LOGGER UJI"
  if code==409 then
   setupRotate=true;setupExpectedToken=nil;setupLoggerButton.Text="ROTASI KUNCI URL UJI"
   show("URL logger sudah ada. Buka logger untuk memakai URL uji tersimpan. Jika URL hilang, tombol ROTASI meminta konfirmasi terpisah; jangan rotasi saat mengirim.");return
  end
  if code~=200 then failure(code,data);return end
  if data.app~=APP or data.account_id~=account.id or type(data.path)~="string" then networkFault=true;show("Respons URL tidak cocok; logger tetap OFF.");return end
  local url=BASE..data.path
  if not licenseGuard.isLoggerURL(url) then networkFault=true;show("Tujuan URL bukan akun uji ini; tidak digunakan.");return end
  setupRotate=false;setupExpectedToken=nil;licenseGuard.loggerURL=url
  held=heldHub()
  if held then
   local installed=held.setLoggerURL(url)
   if not installed then show("URL uji dibuat, tetapi belum dipasang karena logger sedang sibuk. Matikan koneksi dan periksa URL sebelum mengirim.");return end
  end
  show("URL logger uji siap untuk akun ini. Buka DNA GABUNGAN UJI, lalu Logger DNA. Koneksi utama dan kirim tetap OFF sampai kamu aktifkan manual.")
 end)
end)

guardValid=function()
 return alive and screen.Parent~=nil and token~=nil and account~=nil and license~=nil and license.active==true and not networkFault and os.clock()-licenseGuard.lastConfirmed<=30
end
local accountToggle=Instance.new("TextButton")
accountToggle.Name="DNAAccountBadge";accountToggle.Text="DNA";accountToggle.Size=UDim2.fromOffset(44,34);accountToggle.Position=UDim2.new(1,-64,0,68)
accountToggle.BackgroundColor3=Color3.fromRGB(109,66,165);accountToggle.TextColor3=Color3.new(1,1,1);accountToggle.Font=Enum.Font.GothamBold;accountToggle.TextSize=14;accountToggle.Parent=screen
local badgeCorner=Instance.new("UICorner");badgeCorner.CornerRadius=UDim.new(0,8);badgeCorner.Parent=accountToggle
connect(accountToggle.Activated,function() panel.Visible=not panel.Visible end)
task.spawn(function()
 while alive and screen.Parent do
  task.wait(0.25)
  if licenseGuard.hooks then
   if not licenseGuard.hooks.isOpen() then
    licenseGuard.hooks=nil;panel.Visible=true;show("Panel gabungan ditutup. Akun masih login; LOGOUT untuk mengakhiri sesi.")
   elseif not licenseGuard.allowed() then
    licenseGuard.retire();panel.Visible=true
    if token and license and license.active==true then
     show("AKTIVITAS DIJEDA, bukan logout. Konfirmasi akses belum tersedia. Login dan antrean tetap disimpan. Setelah koneksi pulih, periksa status lalu buka fitur kembali; koneksi/kirim mulai manual.")
    else
     show("AKSES TERKUNCI. Sesi atau lisensi tidak berlaku. Aktivitas dihentikan; antrean tetap disimpan. Periksa akun asal.")
    end
   end
  end
 end
 licenseGuard.retire()
end)
