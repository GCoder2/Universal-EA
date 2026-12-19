-- ==== UEA HARDENING ====
if not task then
    local t = {}
    t.wait = wait
    t.spawn = spawn or function(f, ...)
        local co, args = coroutine.create(f), table.pack(...)
        coroutine.resume(co, table.unpack(args, 1, args.n))
        return co
    end
    t.delay = function(d, f, ...)
        local args = table.pack(...)
        return t.spawn(function() t.wait(d); f(table.unpack(args, 1, args.n)) end)
    end
    t.defer = function(f, ...) return t.spawn(f, ...) end
    task = t
end
if not warn then warn = function(...) print("[WARN]", ...) end end
if not typeof then
    typeof = function(v)
        if type(v) == "userdata" then
            if pcall(function() return v.X + v.Y + v.Z end) then return "Vector3" end
            if pcall(function() return v.Position end) then return "CFrame" end
        end
        return type(v)
    end
end
if not getgenv then getgenv = function() return _G end end
-- ==== /UEA HARDENING ====

local src = [==[
-- UNIVERSAL EA V20 — WALL SHOOT + AUTO PLAY + AI LEARNING
-- RightShift menü | Insert gizle | Sol tık aim / ESP kilidi

local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local UIS         = game:GetService("UserInputService")
local Workspace   = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Pathfinding = game:GetService("PathfindingService")
local VIM         = game:GetService("VirtualInputManager")
local Stats       = game:GetService("Stats")

local LP  = Players.LocalPlayer
local PG  = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10) or LP
local ENV = (getgenv and getgenv()) or _G

local RENDER_ID = "UEA20_Render"
local AIM_ID    = "UEA20_Aim"

local function API(name)
    local ok, fn = pcall(function() return ENV[name] end)
    if ok and type(fn) == "function" then return fn end
    ok, fn = pcall(function() return _G[name] end)
    if ok and type(fn) == "function" then return fn end
    return nil
end

local function NC(fn)
    local w = API("newcclosure")
    if w then local ok, r = pcall(w, fn); if ok then return r end end
    return fn
end

for _, key in ipairs({"UniversalEA_Cleanup","UniversalESP_Aimbot_Cleanup"}) do
    local fn = ENV[key]
    if type(fn) == "function" then pcall(fn) end
end
pcall(function() RunService:UnbindFromRenderStep(RENDER_ID) end)
pcall(function() RunService:UnbindFromRenderStep(AIM_ID) end)

local function WipeOldGUIs()
    for _, parent in ipairs({PG, game:GetService("CoreGui")}) do
        for _, ch in ipairs(parent:GetChildren()) do
            if ch:IsA("ScreenGui") and (ch.Name:match("^UniversalEA") or ch.Name:match("^UEA_")) then
                ch:Destroy()
            end
        end
    end
end
WipeOldGUIs()

-- ============================ CONFIG ============================

local DEFAULTS = {
    ESP=true, Box=true, Names=true, Distance=true, Health=true, Tracers=true,
    FilledBox=false, BoxStyle="FULL", OffscreenArrow=true,
    Skeleton=false, HeadDot=false, Snapline=false, HighlightLocked=true, HealthColorBox=true, TextScale=true,
    TeamCheck=true, TeamMode="AUTO", MaxDistance=2000,
    Aimbot=true, Smoothness=0, FOV=300, ShowFOV=true, VisibleCheck=true,
    AimPart="Head", AimOffset=0, HitboxExpand=0,
    AimPriority="CROSSHAIR", AutoAimPart=false, Humanize=0.15, TriggerBot=false, TriggerDelay=60,
    ESPClickLock=true, AimMethod="CAMERA", MouseSensitivity=1, LockBoxPadding=6,
    Prediction=false, ProjectileSpeed=1000, GravityCompensation=0, PredictionStrength=0,
    Scan360=true, RearDefense=true, RearDistance=35, RearAngle=110, RearCooldown=0.8,
    RearSnap=true, HorizontalRearCheck=true, VerticalFilter=true, LocalCameraSnap=true,
    FloorDetection=true, SameFloorPriority=true, StairDetection=true,
    MaxVerticalDifference=12, MaxVerticalAngle=45,
    TargetStability=true, TargetSwitchMargin=20,
    WallShoot=false, WallShootMode="BOTH", WallShootDepth=40, WallShootIndicator=true,
    WallDetection=true, WallInfo=true, WallMaterial=true, WallThickness=true,
    PenetrationIndicator=true, PenetrationLimit=4, MinWallDistance=1.5,
    WallSamples=4, WallVisibleRatio=0.35, WallMinThickness=0, WallTransparencyLimit=1,
    WallIgnoreDecor=false, WallSpherecast=true, WallMaterialCost=true, WallWhitelist=false,
    RakNetReceiveHook=false, RakNetSendHook=false, RakNetModify=false, RakNetFilterMode="OFF",
    Godmode=false, GodmodeMethod="HEARTBEAT", GodmodeStrength="SAFE", GodmodeMaxHealth=1000000,
    AutoFire=false, AutoFireRange=35, FireDelay=180, AimAlignment=2,
    AutoFireFloorCheck=true, AutoFireWallCheck=true,
    FireSnap=false, FireMethod="MOUSE", FireHold=60,
    GamepadEnabled=true, GamepadDeadzone=0.18, GamepadSensitivity=2.6,
    GamepadFireThreshold=0.6, GamepadMenuNav=true, GamepadVibration=true,
    StealthGUI=true, KeepProps=false, BypassThrottle=0, BypassBlockKick=false,
    AutoLoadLast=false,
    AutoPlay=false, APMode="SAVAS", APWalk=true, APJump=true, APFire=true, APAim=true,
    APReload=true, APPickup=false, APPickupMode="ESYA", APEquip=true, APRespawn=true,
    AntiAFK=true, APRange=300, APAttackRange=60, APStopDistance=18, APRepath=0.5,
    APReloadInterval=2.5, APPickupRange=25, APFloorCheck=true, APWallCheck=true,
    APWallMode="SERT", APSwitchMargin=25, APSwitchTime=1.5, APManualOverride=true,
    APWanderFallback=true,
    APStrafe=true, APStrafeSpeed=16, APKiteDist=14, APBurst=3, APBurstPause=0.3,
    APRetreat=false, APRetreatHP=30, APLead=0.8, APPeek=true, APPeekDist=10,
    APCombatMove=true, APStrafePattern="SIDE", APDodge=true, APCover=false, APCoverHP=40,
    APLootPriority=true,
    AILearn=true, AILearnStrength=1, AILearnSave=true,
}

local LIMITS = {
    Smoothness={0,1}, FOV={30,500}, MaxDistance={100,5000}, AimOffset={-5,15},
    ProjectileSpeed={50,1500}, GravityCompensation={0,2}, PredictionStrength={0,2},
    RearDistance={5,150}, RearAngle={90,180}, RearCooldown={0.1,5},
    MaxVerticalDifference={0,50}, MaxVerticalAngle={5,85}, TargetSwitchMargin={0,100},
    PenetrationLimit={0,20}, AutoFireRange={5,150}, FireDelay={50,500},
    AimAlignment={0.5,10}, MouseSensitivity={0.1,5}, LockBoxPadding={0,30},
    GamepadDeadzone={0,0.9}, GamepadSensitivity={0.1,10}, GamepadFireThreshold={0.1,0.95},
    MinWallDistance={0,15}, FireHold={20,300}, BypassThrottle={0,2000}, HitboxExpand={0,3},
    WallShootDepth={5,200}, Humanize={0,1}, TriggerDelay={0,300},
    WallSamples={1,6}, WallVisibleRatio={0.05,1}, WallMinThickness={0,2}, WallTransparencyLimit={0.5,1},
    APRange={20,1000}, APAttackRange={5,250}, APStopDistance={3,80}, APRepath={0.1,2},
    APReloadInterval={0.5,10}, APPickupRange={5,80}, APSwitchMargin={0,200}, APSwitchTime={0.2,5},
    APStrafeSpeed={0,30}, APKiteDist={5,60}, APBurst={0,10}, APBurstPause={0.05,1.5},
    APRetreatHP={5,90}, APLead={0,2}, APPeekDist={3,25}, APCoverHP={5,90},
    AILearnStrength={0,3},
}

local C = table.clone(DEFAULTS)

local COLORS = {
    Accent=Color3.fromRGB(155,100,255), Background=Color3.fromRGB(17,17,25),
    Sidebar=Color3.fromRGB(23,23,34), Surface=Color3.fromRGB(35,35,49),
    Hover=Color3.fromRGB(67,47,103), Text=Color3.fromRGB(245,245,250),
    Muted=Color3.fromRGB(160,160,175), Green=Color3.fromRGB(70,255,120),
    Yellow=Color3.fromRGB(255,195,65), Red=Color3.fromRGB(255,85,85),
    Cyan=Color3.fromRGB(80,220,255), Dark=Color3.fromRGB(12,12,18),
}

local S = {
    Running=true, Connections={}, Visuals={}, WallCache={}, FloorCache={},
    TeamCache={}, TeamModeCache={Time=-100,Mode="OFF"}, Refresh={},
    PendingClick=false, PendingAim=nil, PropCache={},
    LastTarget=nil, LastRearTarget=nil, LastRearScan=0, LastRearSnap=-100,
    LastFire=-100, FireBusy=false, FireCount=0,
    FireStatus="Auto Fire: KAPALI", RearStatus="Arka tarayıcı: hazır",
    RakNetLib=nil, RakNetLibName="", RakNetHooks=false, RakNetHookStatus="Hooks: pasif",
    RakNetLog={}, RakNetStats={}, RakNetFilter={}, RakNetLastRecv=nil,
    GodmodeOverrides=0, GodmodeDrops=0, GodmodeLog={}, GodmodeHooked=false,
    KickLog={}, ThrottleMap={}, ExcludeCache={Time=-100,List={}},
    LockedPlayer=nil, LockLostReason="", GuiHidden=false,
    LastDebugPrint=-100, DebugLog={}, DiedConns={},
    RenderErrors=0, InRay=false, NoWallPass=false, LastHitPos=nil, WallHits=0,
    RemoteRewrites=0, PlayerList={}, LearnDirty=false, LearnLastSave=-100,
    Fps=0, LastFrame=0, LastProfile="",
}

local AP = {
    Active=false, Driving=false, Walking=false, Target=nil, Path=nil, Index=1, PathBusy=false,
    LastPath=-100, LastPathPos=nil, LastJump=-100, LastAttack=-100, LastShot=-100,
    LastReload=-100, LastPickup=-100, LastEquip=-100, LastRespawn=-100, LastAFK=-100, LastWander=-100,
    StuckPos=nil, StuckSince=0, DeadSince=nil, WanderPos=nil,
    ChasePlayer=nil, ChaseSince=0, ManualUntil=0, PauseReason="",
    StrafeDir=1, StrafeFlip=0, BurstLeft=nil, BurstEnd=0,
    LastSelect=-100, RecoverUntil=0, RecoverDir=nil,
    Watch=nil, PeekStart=nil, PatternPhase=0, LastDodge=-100,
    Prompts={}, Status="Auto Play: KAPALI",
}

local UI = { Tabs={}, TabButtons={}, PanelLocked={} }
local CAPS, LOCKED = {}, {}

local MAX_LOG = 60
local HEALTH_DISC = 0x05
local DAMAGE_IDS = {[0x83]=true,[0x85]=true}
local AIM_FALLBACK = {"Head","UpperTorso","Torso","HumanoidRootPart"}
local AIM_STACK = {"Head","UpperTorso","Torso","LowerTorso","HumanoidRootPart"}
local TEAM_STATS = {"Team","Takim","Side","Faction","Squad","Clan"}
local TEAM_ATTRS = {"Team","TeamName","Side","Faction"}
local PICK_WORDS = {"pick","take","collect","al","ye","eat","loot","topla","use","open"}
local PICK_BEST = {"ammo","med","health","can","armor","zirh","ammo","gun","silah","key","anahtar"}
local RESPAWN_WORDS = {"respawn","spawn","yeniden","canlan","revive","play again"}
local WEAPON_WORDS = {"gun","pistol","rifle","sword","knife","silah","tufek","tüfek","bow","shotgun","smg","sniper","axe","blade"}
local MOVE_KEYS = {[Enum.KeyCode.W]=true,[Enum.KeyCode.A]=true,[Enum.KeyCode.S]=true,[Enum.KeyCode.D]=true,
    [Enum.KeyCode.Space]=true,[Enum.KeyCode.LeftShift]=true,[Enum.KeyCode.Up]=true,
    [Enum.KeyCode.Down]=true,[Enum.KeyCode.Left]=true,[Enum.KeyCode.Right]=true}
local SAMPLE_DIRS = {Vector3.new(1,0,0), Vector3.new(-1,0,0), Vector3.new(0,0,1),
    Vector3.new(0,0,-1), Vector3.new(0,1,0), Vector3.new(0,-1,0)}
local BONES_R15 = {{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
local BONES_R6 = {{"Head","Torso"},{"Torso","Left Arm"},{"Left Arm","Left Leg"},
    {"Torso","Right Arm"},{"Right Arm","Right Leg"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local MAT_COST = {
    Plastic=1, SmoothPlastic=1, Wood=1, WoodPlanks=1, Fabric=1, Cardboard=1, Grass=0.8,
    Sand=0.6, Ground=0.9, LeafyGrass=0.7, Mud=0.8, Snow=0.7, Glass=0.3, ForceField=0.4,
    Brick=1.6, Sandstone=1.6, Concrete=2, Cobblestone=1.8, Slate=2, Rock=2.2, Basalt=2.2,
    Limestone=1.8, Granite=2.4, Marble=2.4, Iron=1.8, Aluminum=2, Metal=2.6,
    CorrodedMetal=2.4, DiamondPlate=2.6,
}
local RAK_KEYS = {
    recv={"add_receive_hook","addreceivehook","addReceiveHook","hook_receive","on_receive"},
    send={"add_send_hook","addsendhook","addSendHook","hook_send","on_send"},
    unrecv={"remove_receive_hook","removereceivehook","removeReceiveHook"},
    unsend={"remove_send_hook","removesendhook","removeSendHook"},
    push={"send","send_packet","sendPacket"},
    schema={"get_schema","get_network_schema","getSchema"},
}
local GP = {Connected=false, UserInput=nil, Firing=false, MenuIndex=1,
            LastNav=-100, Status="Gamepad: Bağlı değil", RBWasDown=false, StartWasDown=false}

-- ============================ HELPERS ============================

local function On(sig, fn)
    local c = sig:Connect(fn); table.insert(S.Connections, c); return c
end

local function New(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end

local function Corner(p, r) return New("UICorner", {CornerRadius=UDim.new(0, r or 7)}, p) end
local function Stroke(p, c, t) return New("UIStroke", {Color=c or COLORS.Accent, Thickness=t or 1}, p) end

local function Probe()
    CAPS.fileapi    = API("writefile") and API("readfile") and API("isfile") and true or false
    CAPS.folders    = API("makefolder") and API("isfolder") and true or false
    CAPS.gethui     = (API("gethui") or API("get_hidden_gui")) and true or false
    CAPS.hookmm     = API("hookmetamethod") and true or false
    CAPS.getconn    = API("getconnections") and true or false
    CAPS.mouserel   = API("mousemoverel") and true or false
    CAPS.mousepress = (API("mouse1press") and API("mouse1release")) and true or false
    CAPS.mouseclick = API("mouse1click") and true or false
    CAPS.mouse      = CAPS.mouseclick or CAPS.mousepress
    CAPS.clipboard  = API("setclipboard") and true or false
    CAPS.raycast    = type(Workspace.Raycast) == "function"
    CAPS.spherecast = type(Workspace.Spherecast) == "function"
    CAPS.gamepad    = type(UIS.GetGamepadState) == "function"
    CAPS.raknet     = false
    CAPS.executor   = "bilinmiyor"
    local id = API("identifyexecutor")
    if id then local ok, n = pcall(id); if ok and type(n) == "string" then CAPS.executor = n end end
end

local function LockTab(name, reason)
    if LOCKED[name] then return end
    LOCKED[name] = reason
    local b = UI.TabButtons[name]
    if b then b.Text = name.." [KİLİTLİ]"; b.TextColor3 = COLORS.Red; b.BackgroundColor3 = COLORS.Dark end
    local panel = UI.Tabs[name]
    if panel and not UI.PanelLocked[name] then
        UI.PanelLocked[name] = true
        local ban = New("TextLabel", {Size=UDim2.new(1,-10,0,48), BackgroundColor3=Color3.fromRGB(58,22,26),
            BorderSizePixel=0, Text="DESTEKLENMİYOR\n"..reason, TextColor3=COLORS.Red,
            Font=Enum.Font.GothamMedium, TextSize=11, TextWrapped=true, LayoutOrder=-1}, panel)
        Corner(ban, 7)
        for _, d in ipairs(panel:GetDescendants()) do
            if d:IsA("TextButton") then d.Active=false; d.Selectable=false; d.AutoButtonColor=false; d.TextTransparency=0.5
            elseif d:IsA("TextBox") then d.Active=false; d.TextTransparency=0.5 end
        end
    end
end

local function RakFn(slot)
    if not S.RakNetLib then return nil end
    for _, n in ipairs(RAK_KEYS[slot] or {}) do
        local ok, f = pcall(rawget, S.RakNetLib, n)
        if ok and type(f) == "function" then return f, n end
    end
    return nil
end

local function ProbeRakNet()
    if CAPS.raknet then return end
    for _, env in ipairs({ENV, _G}) do
        if type(env) == "table" then
            for _, nm in ipairs({"raknet","Raknet","RakNet"}) do
                local ok, v = pcall(rawget, env, nm)
                if ok and (type(v) == "table" or type(v) == "userdata") then
                    S.RakNetLib, S.RakNetLibName = v, nm
                    local surf = {}
                    for _, slot in ipairs({"recv","send","push","schema"}) do
                        local _, f = RakFn(slot)
                        if f then table.insert(surf, slot.."="..f) end
                    end
                    CAPS.raknetSurface = surf
                    CAPS.raknetRecv = RakFn("recv") ~= nil
                    CAPS.raknet = CAPS.raknetRecv
                    if CAPS.raknet then
                        LOCKED.RakNet = nil
                        local b = UI.TabButtons.RakNet
                        if b then b.Text = "RakNet"; b.TextColor3 = COLORS.Muted; b.BackgroundColor3 = COLORS.Sidebar end
                    else
                        LockTab("RakNet", "Kütüphane var ama hook yok. Yüzey: "
                            ..(#surf > 0 and table.concat(surf, ", ") or "boş"))
                    end
                    return
                end
            end
        end
    end
end

-- ============================ TEAM ============================

local function TeamIdentity(p)
    if p.Team then return "N:"..p.Team.Name end
    local ls = p:FindFirstChild("leaderstats")
    if ls then
        for _, n in ipairs(TEAM_STATS) do
            local st = ls:FindFirstChild(n)
            if st and (st:IsA("StringValue") or st:IsA("IntValue") or st:IsA("NumberValue")) then
                return "L:"..tostring(st.Value)
            end
        end
    end
    for _, a in ipairs(TEAM_ATTRS) do
        local v = p:GetAttribute(a)
        if v ~= nil then return "A:"..tostring(v) end
        local ch = p.Character
        if ch then local cv = ch:GetAttribute(a); if cv ~= nil then return "C:"..tostring(cv) end end
    end
    return nil
end

local function CachedTeam(p)
    local now = os.clock()
    local c = S.TeamCache[p]
    if c and now - c.Time < 1 then return c.Value end
    local v = TeamIdentity(p)
    S.TeamCache[p] = {Time=now, Value=v}
    return v
end

local function ResolveTeamMode()
    if C.TeamMode == "OFF" then return "OFF" end
    if C.TeamMode == "STRICT" then return "STRICT" end
    local now = os.clock()
    if now - S.TeamModeCache.Time < 2 then return S.TeamModeCache.Mode end
    local seen, count, total, same = {}, 0, 0, 0
    local mine = CachedTeam(LP)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            total = total + 1
            local id = CachedTeam(p)
            if id then
                if not seen[id] then seen[id] = true; count = count + 1 end
                if id == mine then same = same + 1 end
            end
        end
    end
    local mode = "STRICT"
    if count <= 1 then mode = "OFF" elseif total > 2 and same / total > 0.7 then mode = "OFF" end
    S.TeamModeCache.Time, S.TeamModeCache.Mode = now, mode
    return mode
end

local function IsEnemy(p)
    if p == LP then return false end
    if not C.TeamCheck then return true end
    if ResolveTeamMode() == "OFF" then return true end
    local a, b = CachedTeam(LP), CachedTeam(p)
    if a == nil or b == nil then return true end
    return a ~= b
end

-- ============================ DATA ============================

local function GetLocalHumanoid()
    local ch = LP.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function MyRoot()
    local ch = LP.Character
    return ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
end

local function GetData(p)
    local ch = p.Character
    if not ch then return nil end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    if hum.Health <= 0 and hum:GetState() == Enum.HumanoidStateType.Dead then return nil end
    local root = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
    if not root then
        for _, x in ipairs(ch:GetDescendants()) do
            if x:IsA("BasePart") then root = x; break end
        end
    end
    if not root then return nil end
    return ch, hum, root
end

local function GetAimPart(ch, root)
    local w = ch:FindFirstChild(C.AimPart)
    if w and w:IsA("BasePart") then return w end
    for _, n in ipairs(AIM_FALLBACK) do
        local x = ch:FindFirstChild(n)
        if x and x:IsA("BasePart") then return x end
    end
    return root
end

-- ============================ RAYCAST ============================

local function RayParams(ex)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances = ex
    p.IgnoreWater = true
    return p
end

local function CameraExcludes(cam)
    local now = os.clock()
    if now - S.ExcludeCache.Time < 0.5 then return S.ExcludeCache.List end
    local list = {cam}
    if LP.Character then table.insert(list, LP.Character) end
    for _, o in ipairs(Workspace:GetChildren()) do
        if o:IsA("Model") and o ~= LP.Character then
            local n = o.Name:lower()
            if n:find("view") or n:find("arm") or n:find("fps") or n:find("hand")
                or n:find("weapon") or n:find("camera") then
                table.insert(list, o)
            end
        end
    end
    S.ExcludeCache.Time, S.ExcludeCache.List = now, list
    return list
end

local function CastRay(org, dir, params)
    if CAPS.spherecast and C.WallSpherecast then
        local ok, r = pcall(Workspace.Spherecast, Workspace, org, 0.4, dir, params)
        if ok then return r end
    end
    local ok, r = pcall(Workspace.Raycast, Workspace, org, dir, params)
    if ok then return r end
    return nil
end

local EMPTY_WALL = {Blocked=false, Material="Yok", Thickness=0, Known=true}

local function WallCost(inst)
    if not C.WallMaterialCost then return 1 end
    return MAT_COST[inst.Material.Name] or 1.2
end

local function AnalyzeWall(ch, cam, pos)
    local org = cam.CFrame.Position
    local dir = pos - org
    if dir.Magnitude < 0.05 then return EMPTY_WALL end
    local ex = CameraExcludes(cam)
    local hit, th
    S.NoWallPass = true
    local okLoop = pcall(function()
        local localEx = {}
        for _, v in ipairs(ex) do table.insert(localEx, v) end
        for _ = 1, 5 do
            hit = CastRay(org, dir, RayParams(localEx))
            if not hit then break end
            local inst = hit.Instance
            if inst:IsDescendantOf(ch) then hit = nil; break end
            local tr = math.max(inst.Transparency, inst.LocalTransparencyModifier)
            if tr >= C.WallTransparencyLimit then
                table.insert(localEx, inst); hit = nil; continue
            end
            if (hit.Position - org).Magnitude < C.MinWallDistance then
                table.insert(localEx, inst); hit = nil; continue
            end
            if C.WallIgnoreDecor and not inst.CanCollide then
                table.insert(localEx, inst); hit = nil; continue
            end
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Include
            rp.FilterDescendantsInstances = {inst}
            local rev = Workspace:Raycast(pos, -dir, rp)
            if rev then
                local f, b = (hit.Position-org).Magnitude, (rev.Position-org).Magnitude
                if b > f then th = b - f end
            end
            if th and th * WallCost(inst) < C.WallMinThickness then
                table.insert(localEx, inst); hit = nil; th = nil; continue
            end
            break
        end
    end)
    S.NoWallPass = false
    if not okLoop or not hit then return EMPTY_WALL end
    local inst = hit.Instance
    return {Blocked=true, Material=inst.Material.Name, Thickness=th, Known=th ~= nil,
        Cost=WallCost(inst)}
end

local function BuildSamples(ch, aimPart)
    local parts, seen = {}, {}
    local function add(p)
        if p and p:IsA("BasePart") and not seen[p] then
            seen[p] = true; table.insert(parts, p)
        end
    end
    add(aimPart)
    add(ch:FindFirstChild("Head"))
    add(ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"))
    add(ch:FindFirstChild("HumanoidRootPart"))
    local n = math.clamp(math.floor(C.WallSamples), 1, 6)
    local list = {}
    for _, p in ipairs(parts) do
        table.insert(list, {Part=p, Pos=p.Position})
        if n > 1 then
            local ext = math.min(p.Size.X, p.Size.Y, p.Size.Z) * 0.45
            for i = 1, math.min(n - 1, #SAMPLE_DIRS) do
                table.insert(list, {Part=p, Pos=p.Position + SAMPLE_DIRS[i] * ext})
            end
        end
    end
    if #list == 0 and aimPart then table.insert(list, {Part=aimPart, Pos=aimPart.Position}) end
    return list
end

local function WallScan(p, ch, aimPart, cam)
    local now = os.clock()
    local c = S.WallCache[p]
    if c and c.Part == aimPart and now - c.Time < 0.12 then return c.Data end
    local samples = BuildSamples(ch, aimPart)
    local total, clear, worst = 0, 0, nil
    for _, s in ipairs(samples) do
        total = total + 1
        local info = AnalyzeWall(ch, cam, s.Pos)
        if not info.Blocked then
            clear = clear + 1
        elseif not worst or (info.Thickness or 0) > (worst.Thickness or 0) then
            worst = info
        end
    end
    local ratio = total > 0 and (clear / total) or 0
    local data = {Blocked = ratio < C.WallVisibleRatio, Ratio = ratio,
        Clear = clear, Total = total,
        Material = worst and worst.Material or "Yok",
        Thickness = worst and worst.Thickness or nil,
        Cost = worst and worst.Cost or 1,
        Known = worst and worst.Known or true}
    S.WallCache[p] = {Part=aimPart, Time=now, Data=data}
    return data
end

local function IsVisible(p, ch, part, cam)
    if C.APWallMode == "KAPALI" then return true end
    local d = WallScan(p, ch, part, cam)
    if C.APWallMode == "SERT" then return not d.Blocked end
    return d.Ratio > 0
end

local function WallColor(i)
    if not i.Blocked then return COLORS.Green end
    if i.Known and (i.Thickness or 0) * (i.Cost or 1) <= C.PenetrationLimit then return COLORS.Yellow end
    return COLORS.Red
end
local function WallText(i)
    if not i.Blocked then return string.format("AÇIK %d/%d", i.Clear or 0, i.Total or 0) end
    local t = string.format("BLOKE %d/%d", (i.Total or 0) - (i.Clear or 0), i.Total or 0)
    if C.WallMaterial then t = t.." | "..i.Material.." x"..string.format("%.1f", i.Cost or 1) end
    if C.WallThickness then t = t..(i.Known and string.format(" | %.1f", i.Thickness) or " | ?") end
    return t
end

-- ============================ WALL SHOOT ============================

local function Dot3(a, b)
    return a.X*b.X + a.Y*b.Y + a.Z*b.Z
end

local function BestWallTarget()
    local p = S.LockedPlayer
    if p and p.Parent then return p end
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local org, look = cam.CFrame.Position, cam.CFrame.LookVector
    local best, bestAng = nil, 9
    for _, pl in ipairs(S.PlayerList) do
        if pl ~= LP and pl.Parent then
            local ch = pl.Character
            if ch then
                local part = ch.Head or ch.UpperTorso or ch.Torso or ch.HumanoidRootPart
                if part then
                    local d = part.Position - org
                    local m = d.Magnitude
                    if m > 2 and m < 250 then
                        local ang = math.deg(math.acos(math.clamp(Dot3(d.Unit, look), -1, 1)))
                        if ang < bestAng then bestAng, best = ang, pl end
                    end
                end
            end
        end
    end
    return best
end

local function WallTargetPos()
    local p = BestWallTarget()
    if not p then return nil end
    local ch = p.Character
    if not ch then return nil end
    local part = ch.Head or ch.UpperTorso or ch.Torso or ch.HumanoidRootPart
    if not part then return nil end
    return part.Position + Vector3.new(0, C.AimOffset, 0)
end

local function WallPass(org, dir, params)
    if typeof(org) ~= "Vector3" or typeof(dir) ~= "Vector3" then return nil end
    if dir.Magnitude < 1 then return nil end
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    if (org - cam.CFrame.Position).Magnitude > 25 then return nil end
    if Dot3(dir.Unit, cam.CFrame.LookVector) < 0.85 then return nil end
    local target = WallTargetPos()
    if not target then return nil end
    local toT = target - org
    if toT.Magnitude < 1 then return nil end
    if Dot3(toT.Unit, dir.Unit) < 0.97 then return nil end

    local ex = {}
    if typeof(params) == "RaycastParams" then
        local okL, list = pcall(function() return params.FilterDescendantsInstances end)
        if okL and type(list) == "table" then
            for _, v in ipairs(list) do table.insert(ex, v) end
        end
    end

    local hit, cost = nil, 0
    S.InRay = true
    local okLoop = pcall(function()
        for _ = 1, 6 do
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = ex
            rp.IgnoreWater = true
            hit = Workspace:Raycast(org, dir, rp)
            if not hit then break end
            if hit.Instance.Transparency >= 0.9 then table.insert(ex, hit.Instance); continue end
            local anc, isChar = hit.Instance:FindFirstAncestorOfClass("Model"), false
            while anc do
                if anc:FindFirstChildOfClass("Humanoid") then isChar = true; break end
                anc = anc:FindFirstAncestorOfClass("Model")
            end
            if isChar then break end
            if C.WallWhitelist and not MAT_COST[hit.Instance.Material.Name] then
                table.insert(ex, hit.Instance); continue
            end
            cost = (hit.Position - org).Magnitude * WallCost(hit.Instance)
            if cost > C.WallShootDepth then break end
            if cost <= C.WallShootDepth and hit then S.LastHitPos = hit.Position end
            table.insert(ex, hit.Instance)
        end
    end)
    S.InRay = false
    if not okLoop then return nil end
    if hit and cost <= C.WallShootDepth then
        local anc = hit.Instance:FindFirstAncestorOfClass("Model")
        while anc do
            if anc:FindFirstChildOfClass("Humanoid") then
                S.WallHits = S.WallHits + 1
                return hit
            end
            anc = anc:FindFirstAncestorOfClass("Model")
        end
    end
    return nil
end

local function RewriteArgs(...)
    local p = BestWallTarget()
    if not p then return ... end
    local ch = p.Character
    if not ch then return ... end
    local part = ch.Head or ch.UpperTorso or ch.Torso or ch.HumanoidRootPart
    if not part then return ... end
    local cam = Workspace.CurrentCamera
    if not cam then return ... end
    local org, look = cam.CFrame.Position, cam.CFrame.LookVector
    local target = part.Position + Vector3.new(0, C.AimOffset, 0)
    local toT = target - org
    local dist = toT.Magnitude
    if dist < 2 then return ... end
    local dirT = toT.Unit

    local packed = table.pack(...)
    local changed = false
    for i = 1, packed.n do
        local v = packed[i]
        if typeof(v) == "Vector3" then
            local m = v.Magnitude
            if m > 0.1 and m < 1.5 then
                if Dot3(v.Unit, look) > 0.9 then
                    packed[i] = dirT; changed = true
                end
            elseif m > 0.5 then
                local rel = v - org
                local rm = rel.Magnitude
                if rm > 0.5 and rm < dist + 6 and Dot3(rel.Unit, look) > 0.97 then
                    packed[i] = target; changed = true
                end
            end
        end
    end
    if not changed then return ... end
    S.RemoteRewrites = S.RemoteRewrites + 1
    return table.unpack(packed, 1, packed.n)
end

-- ============================ FLOOR ============================

local function FloorInfo(p, ch, root)
    local now = os.clock()
    local c = S.FloorCache[p]
    if c and c.Char == ch and now - c.Time < 0.25 then return c.Info end
    local hit = Workspace:Raycast(root.Position + Vector3.new(0,1,0), Vector3.new(0,-20,0), RayParams({ch}))
    local info = {Found=hit ~= nil, Y=hit and hit.Position.Y or root.Position.Y - 3,
        Normal=hit and hit.Normal or Vector3.new(0,1,0),
        IsSlope=hit and hit.Normal.Y < 0.96 and hit.Normal.Y > 0.5 or false}
    S.FloorCache[p] = {Char=ch, Time=now, Info=info}
    return info
end

local function VerticalAngle(a, b)
    local d = b - a
    return math.deg(math.atan2(math.abs(d.Y), math.max(Vector3.new(d.X,0,d.Z).Magnitude, 0.001)))
end

local function FloorCheck(p, ch, root)
    local mc, mr = LP.Character, MyRoot()
    if not mc or not mr then return false, 999, false end
    local mf, tf = FloorInfo(LP, mc, mr), FloorInfo(p, ch, root)
    local slope = C.StairDetection and (mf.IsSlope or tf.IsSlope)
    local diff = math.abs(root.Position.Y - mr.Position.Y)
    if C.FloorDetection and mf.Found and tf.Found then diff = math.abs(tf.Y - mf.Y) end
    local allow = C.MaxVerticalDifference + (slope and 3 or 0)
    local ok = true
    if C.FloorDetection or C.VerticalFilter then ok = diff <= allow end
    if VerticalAngle(mr.Position, root.Position) > C.MaxVerticalAngle then ok = false end
    return ok, diff, slope
end

local function HorizontalAngle(cam, pos)
    local look = cam.CFrame.LookVector
    local d = pos - cam.CFrame.Position
    local f, t = Vector3.new(look.X,0,look.Z), Vector3.new(d.X,0,d.Z)
    if f.Magnitude < 0.001 or t.Magnitude < 0.001 then return nil end
    return math.deg(math.acos(math.clamp(f.Unit:Dot(t.Unit), -1, 1)))
end

local function Predict(part, root, cam)
    local pos = part.Position + Vector3.new(0, C.AimOffset, 0)
    if not C.Prediction then return pos end
    local tt = (pos - cam.CFrame.Position).Magnitude / math.max(C.ProjectileSpeed, 1)
    pos = pos + root.AssemblyLinearVelocity * tt * C.PredictionStrength
    return pos + Vector3.new(0, 0.5 * Workspace.Gravity * tt * tt * C.GravityCompensation, 0)
end

-- ============================ TARGETING ============================

local function EnemyFacing(t, mr)
    if not mr then return 180 end
    local d = mr.Position - t.Root.Position
    if d.Magnitude < 0.1 then return 180 end
    return math.deg(math.acos(math.clamp(t.Root.CFrame.LookVector:Dot(d.Unit), -1, 1)))
end

local function BestVisiblePart(ch, root, cam)
    if not C.AutoAimPart then return GetAimPart(ch, root) end
    local ex = CameraExcludes(cam)
    for _, n in ipairs(AIM_STACK) do
        local x = ch:FindFirstChild(n)
        if x and x:IsA("BasePart") then
            local dir = x.Position - cam.CFrame.Position
            if not Workspace:Raycast(cam.CFrame.Position, dir, RayParams(ex)) then return x end
        end
    end
    return GetAimPart(ch, root)
end

local function ValidateTarget(p, cam, needFloor, needWall)
    if not IsEnemy(p) then return nil end
    local ch, hum, root = GetData(p)
    if not ch then return nil end
    local part = BestVisiblePart(ch, root, cam)
    local fOk, fDiff, slope = FloorCheck(p, ch, root)
    if needFloor and not fOk then return nil end
    local vis = true
    if needWall then vis = IsVisible(p, ch, part, cam) end
    local mr = MyRoot()
    return {Player=p, Character=ch, Root=root, Part=part, Position=Predict(part, root, cam),
        Distance = mr and (root.Position-mr.Position).Magnitude or (root.Position-cam.CFrame.Position).Magnitude,
        FloorDifference=fDiff, SameFloor=fOk, Slope=slope, Visible=vis}
end

local function FindTarget(cam, forFire)
    local center = cam.ViewportSize / 2
    local mr = MyRoot()
    local best, bestScore = nil, math.huge
    local needFloor = forFire and C.AutoFireFloorCheck
    local needWall = forFire and (C.AutoFireWallCheck and not C.WallShoot)
        or (C.VisibleCheck and not C.WallShoot)
    for _, p in ipairs(Players:GetPlayers()) do
        local t = ValidateTarget(p, cam, needFloor, needWall)
        if t and (not forFire or t.Distance <= C.AutoFireRange) then
            local score = math.huge
            if C.AimPriority == "DISTANCE" then
                score = t.Distance
            elseif C.AimPriority == "HEALTH" then
                local hum = t.Character:FindFirstChildOfClass("Humanoid")
                score = (hum and hum.MaxHealth > 0 and hum.Health / hum.MaxHealth or 1) * 600 + t.Distance * 0.05
            elseif C.AimPriority == "THREAT" then
                score = (180 - EnemyFacing(t, mr)) * 2 + t.Distance * 0.05
            else
                local sp, on = cam:WorldToViewportPoint(t.Position)
                if on and sp.Z > 0 then
                    local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if sd <= C.FOV + C.HitboxExpand * 10 then score = sd end
                elseif C.Scan360 and not forFire then
                    local d = t.Position - cam.CFrame.Position
                    if d.Magnitude > 0.01 then
                        score = math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(d.Unit), -1, 1))) * 4
                            + t.Distance * 0.1
                    end
                end
            end
            if C.SameFloorPriority and t.SameFloor then score = score - 25 end
            if C.TargetStability and S.LastTarget == p then score = score - C.TargetSwitchMargin end
            if score < bestScore then bestScore, best = score, t end
        end
    end
    if best and not forFire then S.LastTarget = best.Player end
    return best
end

local function FindRearThreat(cam)
    local best, near = nil, C.RearDistance
    for _, p in ipairs(Players:GetPlayers()) do
        local t = ValidateTarget(p, cam, true, not C.WallShoot)
        if t and t.Distance <= near then
            local a = HorizontalAngle(cam, t.Root.Position)
            if a and a >= C.RearAngle then near, t.RearAngle, best = t.Distance, a, t end
        end
    end
    return best
end

-- ============================ CAMERA ============================

local function SnapCamera(cam, pos) cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pos) end

local function AlignmentAngle(cam, pos)
    local d = pos - cam.CFrame.Position
    if d.Magnitude < 0.01 then return 180 end
    return math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(d.Unit), -1, 1)))
end

local function Humanized(pos)
    if C.Humanize <= 0 then return pos end
    local j = C.Humanize * 0.35
    return pos + Vector3.new((math.random()*2-1)*j, (math.random()*2-1)*j, (math.random()*2-1)*j)
end

local function BeginAim(cam, pos, instant)
    if (not C.Aimbot and not C.AutoPlay) or not pos then return end
    local target = Humanized(pos)
    if instant or C.Smoothness <= 0.001 then SnapCamera(cam, target); S.PendingAim = nil
    else S.PendingAim = target end
end

local function UpdateAim(cam)
    if not S.PendingAim then return end
    if not C.Aimbot and not C.AutoPlay then S.PendingAim = nil; return end
    local cur = cam.CFrame
    local want = CFrame.lookAt(cur.Position, S.PendingAim)
    local nxt = cur:Lerp(want, math.clamp(C.Smoothness, 0.02, 1))
    cam.CFrame = nxt
    if math.acos(math.clamp(nxt.LookVector:Dot(want.LookVector), -1, 1)) < 0.002 then S.PendingAim = nil end
end

-- ============================ LOCK ============================

local function ESPRect(p)
    local d = S.Visuals[p]
    if not d or not d.Folder.Visible or not d.Box.Visible then return nil end
    return d.Box.AbsolutePosition, d.Box.AbsoluteSize
end

local function HitTest(pos)
    local pad = C.LockBoxPadding
    for p in pairs(S.Visuals) do
        local bp, bs = ESPRect(p)
        if bp and bs and pos.X >= bp.X-pad and pos.X <= bp.X+bs.X+pad
            and pos.Y >= bp.Y-pad and pos.Y <= bp.Y+bs.Y+pad then
            return p
        end
    end
    return nil
end

local function ClearLock(r) S.LockedPlayer, S.LockLostReason = nil, r or "" end
local function SetLock(p) S.LockedPlayer, S.LockLostReason = p, "" end

local function ValidateLock(cam)
    if not S.LockedPlayer then return nil end
    if not S.LockedPlayer.Parent then ClearLock("Oyuncu ayrıldı"); return nil end
    local t = ValidateTarget(S.LockedPlayer, cam, false, C.VisibleCheck and not C.WallShoot)
    if not t then ClearLock("Hedef kayıp"); return nil end
    return t
end

local function LockViaCamera(cam, t) BeginAim(cam, t.Position, C.Smoothness <= 0.001) end

local function LockViaMouse(cam, t)
    local rel = API("mousemoverel")
    if not rel then return end
    local vp = cam.ViewportSize
    local sp, on = cam:WorldToViewportPoint(t.Position)
    if not on or sp.Z <= 0 then return end
    local d = Vector2.new(sp.X, sp.Y) - Vector2.new(vp.X/2, vp.Y/2)
    if d.Magnitude <= C.AimAlignment then return end
    local f = C.Smoothness <= 0.001 and 1 or (1 - math.clamp(C.Smoothness, 0, 0.95))
    pcall(rel, math.floor(d.X*C.MouseSensitivity*f), math.floor(d.Y*C.MouseSensitivity*f))
end

local function UpdateLock(cam)
    if not C.Aimbot or not C.ESPClickLock then return end
    if C.AutoPlay then return end
    local t = ValidateLock(cam)
    if not t then return end
    if C.AimMethod == "MOUSEDELTA" and CAPS.mouserel
        and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
        LockViaMouse(cam, t)
    else
        LockViaCamera(cam, t)
    end
end

-- ============================ FIRE ============================

local function EquippedTool()
    local ch = LP.Character
    local t = ch and ch:FindFirstChildOfClass("Tool")
    if t then return t end
    local bp = LP:FindFirstChildOfClass("Backpack")
    return bp and bp:FindFirstChildOfClass("Tool")
end

local function FireOnce(target)
    if S.FireBusy or not S.Running then return false end
    local cam = Workspace.CurrentCamera
    local restore
    if C.FireSnap and target and cam then
        restore = cam.CFrame
        cam.CFrame = CFrame.lookAt(cam.CFrame.Position, target.Position)
    end
    local function back()
        if restore and C.FireSnap then
            task.delay(0.03, function()
                local c = Workspace.CurrentCamera
                if c and restore and not S.LockedPlayer then c.CFrame = restore end
            end)
        end
    end
    if C.FireMethod == "TOOL" or not CAPS.mouse then
        local tool = EquippedTool()
        if not tool then back(); return false end
        local ok = pcall(function() tool:Activate() end)
        back(); return ok
    end
    if CAPS.mousepress then
        local press, rel = API("mouse1press"), API("mouse1release")
        if not pcall(press) then back(); return false end
        S.FireBusy = true
        task.delay(C.FireHold/1000, function() pcall(rel); S.FireBusy = false; back() end)
        return true
    end
    local ok = pcall(API("mouse1click"))
    back(); return ok
end

local function FireGates(cam, target)
    if not target then return false, "Hedef yok" end
    if target.Distance > C.AutoFireRange then return false, "Menzil dışı" end
    if C.AutoFireWallCheck and not C.WallShoot and not target.Visible then return false, "Duvar" end
    if C.AutoFireFloorCheck and not target.SameFloor then return false, "Kat" end
    local a = AlignmentAngle(cam, target.Position)
    if a > C.AimAlignment and not C.FireSnap then return false, string.format("Hizalama %.1f", a) end
    if os.clock() - S.LastFire < C.FireDelay/1000 then return false, "Cooldown" end
    if S.FireBusy then return false, "Meşgul" end
    return true
end

local function UpdateAutoFire(cam)
    if C.AutoPlay then return end
    if not C.AutoFire then S.FireStatus = "Auto Fire: KAPALI"; return end
    if not C.Aimbot then S.FireStatus = "Auto Fire: Aimbot kapalı"; return end
    if UI.Menu and UI.Menu.Visible then S.FireStatus = "Auto Fire: Menü açık"; return end
    if UIS:GetFocusedTextBox() then S.FireStatus = "Auto Fire: Yazı"; return end
    local t = FindTarget(cam, true)
    local ok, why = FireGates(cam, t)
    if not ok then S.FireStatus = "Auto Fire: "..why; return end
    if FireOnce(t) then
        S.LastFire = os.clock(); S.FireCount = S.FireCount + 1
        S.FireStatus = string.format("Auto Fire: #%d | %s", S.FireCount, t.Player.DisplayName)
    else
        S.FireStatus = "Auto Fire: Ateş API yok"
    end
end

local function UpdateTrigger(cam)
    if not C.TriggerBot or C.AutoPlay or C.AutoFire then return end
    if (UI.Menu and UI.Menu.Visible) or UIS:GetFocusedTextBox() then return end
    local mpos = UIS.GetMouseLocation and UIS:GetMouseLocation()
        or (Workspace.CurrentCamera.ViewportSize / 2)
    local best, bestD = nil, 12 + C.AimAlignment
    for _, p in ipairs(Players:GetPlayers()) do
        local t = ValidateTarget(p, cam, C.AutoFireFloorCheck, C.AutoFireWallCheck and not C.WallShoot)
        if t and t.Distance <= C.AutoFireRange then
            local sp, on = cam:WorldToViewportPoint(t.Position)
            if on and sp.Z > 0 then
                local d = (Vector2.new(sp.X, sp.Y) - mpos).Magnitude
                if d < bestD then bestD, best = d, t end
            end
        end
    end
    if not best then return end
    if os.clock() - S.LastFire < C.TriggerDelay/1000 then return end
    if FireOnce(best) then
        S.LastFire = os.clock(); S.FireCount = S.FireCount + 1
        S.FireStatus = "Trigger: "..best.Player.DisplayName
    end
end

-- ============================ AI LEARNING ============================

local AI_DIR = "UniversalEA/ai"
local LEARN_VER = 1

local LSTR = {
    Saved="Kaydedildi", Loaded="Yüklendi", NoFile="Bu oyun için AI dosyası yok", NoApi="Dosya API yok",
    ReadFail="Okuma başarısız", Broken="Bozuk dosya", Version="Sürüm uyuşmuyor",
    Empty="Boş", Invalid="Geçersiz veri", Merged="Birleştirildi",
}

local LEARN_EMPTY = {
    Version = LEARN_VER, PlaceId = 0, GameName = "",
    Global = {Attempts=0, Hits=0, Kills=0, Deaths=0},
    Dist = {}, Weapon = {}, Wall = {}, Burst = {}, Peek = {}, Enemy = {},
}

local function DeepCopy(v)
    if type(v) ~= "table" then return v end
    local o = {}
    for k, x in pairs(v) do o[k] = DeepCopy(x) end
    return o
end

S.Learn = DeepCopy(LEARN_EMPTY)

local function LearnKey()
    local ok, id = pcall(function() return game.PlaceId end)
    return tostring(ok and id or 0)
end

local function LBucket(tbl, key)
    if not key then return nil end
    local b = tbl[key]
    if not b then b = {ok=0, fail=0}; tbl[key] = b end
    return b
end

local function LRate(b)
    if not b then return 0.5 end
    local s, f = b.ok or 0, b.fail or 0
    if s + f < 3 then return 0.5 end
    return (s + 1) / (s + f + 2)
end

local function LBonus(b)
    if not b or not C.AILearn then return 0 end
    local r = LRate(b)
    if r == 0.5 then return 0 end
    return (r - 0.5) * 2 * C.AILearnStrength * 30
end

local function LBin(d)
    return tostring(math.clamp(math.floor(d / 10) * 10, 0, 200))
end

local WCache = {T=-100, V=nil}
local function LWeapon()
    local now = os.clock()
    if now - WCache.T < 0.5 then return WCache.V end
    WCache.T = now
    local v = "other"
    local tool = EquippedTool()
    if tool then
        local n = tool.Name:lower()
        for _, kw in ipairs(WEAPON_WORDS) do
            if n:find(kw, 1, true) then v = kw; break end
        end
    end
    WCache.V = v
    return v
end

local function LWatch(t)
    if not C.AILearn or not t then return end
    local hum = t.Character and t.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if AP.Watch and AP.Watch.UserId == t.Player.UserId then
        AP.Watch.LastHealth = hum.Health
        return
    end
    AP.Watch = {UserId=t.Player.UserId, Name=t.Player.Name, LastHealth=hum.Health,
        Bin=LBin(t.Distance), Weapon=LWeapon(), Burst=math.floor(C.APBurst),
        Wall=C.APWallMode, Fired=0}
end

local function LAttempt(t)
    if not C.AILearn or not t then return end
    LWatch(t)
    local w = AP.Watch
    if not w then return end
    w.Fired = w.Fired + 1
    S.Learn.Global.Attempts = S.Learn.Global.Attempts + 1
    S.LearnDirty = true
end

local function LCredit(hit, kill)
    local w = AP.Watch
    if not w then return end
    local g = S.Learn.Global
    if hit then g.Hits = g.Hits + 1 end
    if kill then g.Kills = g.Kills + 1 end
    local good = hit and "ok" or "fail"
    for _, pair in ipairs({{S.Learn.Dist, w.Bin}, {S.Learn.Burst, tostring(w.Burst)}}) do
        local b = LBucket(pair[1], pair[2])
        if b then b[good] = (b[good] or 0) + 1 end
    end
    local wb = LBucket(S.Learn.Weapon, w.Weapon)
    if wb then wb[good] = (wb[good] or 0) + 1 end
    if kill then
        local eb = LBucket(S.Learn.Enemy, w.Name)
        if eb then eb.ok = eb.ok + 1 end
        local wlb = LBucket(S.Learn.Wall, w.Wall)
        if wlb then wlb.ok = wlb.ok + 1 end
    end
    S.LearnDirty = true
end

local function LTrack(t)
    if not C.AILearn then return end
    local w = AP.Watch
    if not w then return end
    if t and t.Player.UserId == w.UserId then
        local hum = t.Character and t.Character:FindFirstChildOfClass("Humanoid")
        if not hum then AP.Watch = nil; return end
        local hp = hum.Health
        if hp <= 0 then
            LCredit(true, true)
            AP.Watch = nil
        elseif hp < w.LastHealth - 0.5 and os.clock() - AP.LastShot < 1.5 then
            LCredit(true, false)
            w.LastHealth = hp
        else
            w.LastHealth = hp
        end
        return
    end
    if w.Fired >= 3 then
        local p = Players:GetPlayerByUserId(w.UserId)
        local hum = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if not (hum and hum.Health > 0) then LCredit(false, false) end
    end
    AP.Watch = nil
end

local function LDeath()
    if not C.AILearn then return end
    S.Learn.Global.Deaths = S.Learn.Global.Deaths + 1
    local w = AP.Watch
    if w then
        local wb = LBucket(S.Learn.Wall, w.Wall)
        if wb then wb.fail = wb.fail + 1 end
        local eb = LBucket(S.Learn.Enemy, w.Name)
        if eb then eb.fail = eb.fail + 1 end
    end
    AP.Watch = nil
    S.LearnDirty = true
end

local function LPeekStart()
    if not C.AILearn or AP.PeekStart then return end
    AP.PeekStart = os.clock()
end

local function LPeekEnd(ok)
    if not AP.PeekStart then return end
    local b = LBucket(S.Learn.Peek, "peek")
    if b then b[ok and "ok" or "fail"] = (b[ok and "ok" or "fail"] or 0) + 1 end
    AP.PeekStart = nil
    S.LearnDirty = true
end

local function LearnTrim()
    local n = 0
    for _ in pairs(S.Learn.Enemy) do n = n + 1 end
    if n <= 150 then return end
    local list = {}
    for k, v in pairs(S.Learn.Enemy) do
        table.insert(list, {K=k, S=(v.ok or 0) + (v.fail or 0)})
    end
    table.sort(list, function(a, b) return a.S < b.S end)
    for i = 1, math.min(50, #list) do S.Learn.Enemy[list[i].K] = nil end
end

local function LearnSanitize(d)
    if type(d) ~= "table" or tonumber(d.Version or 0) ~= LEARN_VER then return false end
    local out = DeepCopy(LEARN_EMPTY)
    out.PlaceId = tonumber(d.PlaceId) or 0
    out.GameName = tostring(d.GameName or "")
    if type(d.Global) == "table" then
        for k in pairs(LEARN_EMPTY.Global) do
            out.Global[k] = math.clamp(math.floor(tonumber(d.Global[k]) or 0), 0, 1e9)
        end
    end
    for _, name in ipairs({"Dist","Weapon","Wall","Burst","Peek","Enemy"}) do
        local src = d[name]
        if type(src) == "table" then
            local n = 0
            for k, v in pairs(src) do
                if type(v) == "table" and n < 200 then
                    n = n + 1
                    out[name][tostring(k)] = {
                        ok=math.clamp(math.floor(tonumber(v.ok) or 0), 0, 1e9),
                        fail=math.clamp(math.floor(tonumber(v.fail) or 0), 0, 1e9)}
                end
            end
        end
    end
    return true, out
end

local function LearnMerge(dst, src)
    for k in pairs(dst.Global) do dst.Global[k] = dst.Global[k] + (src.Global[k] or 0) end
    for _, name in ipairs({"Dist","Weapon","Wall","Burst","Peek","Enemy"}) do
        for k, v in pairs(src[name]) do
            local b = LBucket(dst[name], k)
            b.ok = b.ok + (v.ok or 0)
            b.fail = b.fail + (v.fail or 0)
        end
    end
    LearnTrim()
end

local function LearnSave()
    if not CAPS.fileapi then return false, LSTR.NoApi end
    pcall(function() API("makefolder")("UniversalEA"); API("makefolder")(AI_DIR) end)
    LearnTrim()
    local payload = DeepCopy(S.Learn)
    payload.PlaceId = tonumber(game.PlaceId) or 0
    payload.GameName = tostring(game.Name)
    local ok, err = pcall(function()
        API("writefile")(AI_DIR.."/"..LearnKey()..".json", HttpService:JSONEncode(payload))
    end)
    if ok then S.LearnDirty = false; return true, LSTR.Saved end
    return false, tostring(err)
end

local function LearnLoad()
    if not CAPS.fileapi then return false, LSTR.NoApi end
    local path = AI_DIR.."/"..LearnKey()..".json"
    local ok, ex = pcall(function() return API("isfile")(path) end)
    if not ok or not ex then return false, LSTR.NoFile end
    local rok, raw = pcall(function() return API("readfile")(path) end)
    if not rok then return false, LSTR.ReadFail end
    local dok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not dok then return false, LSTR.Broken end
    local sok, clean = LearnSanitize(data)
    if not sok then return false, LSTR.Version end
    S.Learn = clean
    S.LearnDirty = false
    return true, LSTR.Loaded
end

local function B64(s, enc)
    local fn = API(enc and "base64_encode" or "base64_decode")
    if fn then local ok, r = pcall(fn, s); if ok and type(r) == "string" then return r end end
    return s
end

local function LearnExport()
    local payload = DeepCopy(S.Learn)
    payload.PlaceId = tonumber(game.PlaceId) or 0
    payload.GameName = tostring(game.Name)
    local ok, json = pcall(function() return HttpService:JSONEncode(payload) end)
    if not ok then return nil end
    return B64(json, true)
end

local function LearnImport(text)
    if type(text) ~= "string" or #text < 10 then return false, LSTR.Empty end
    local dok, data = pcall(function() return HttpService:JSONDecode(B64(text, false)) end)
    if not dok then return false, LSTR.Invalid end
    local sok, clean = LearnSanitize(data)
    if not sok then return false, LSTR.Version end
    LearnMerge(S.Learn, clean)
    S.LearnDirty = true
    return true, LSTR.Merged
end

local function LearnReset()
    S.Learn = DeepCopy(LEARN_EMPTY)
    AP.Watch, AP.PeekStart = nil, nil
    S.LearnDirty = true
end

-- ============================ AUTO PLAY ============================

local function APHumanoid()
    local ch = LP.Character
    if not ch then return nil, nil end
    return ch:FindFirstChildOfClass("Humanoid"), ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
end

local function APStop(hum)
    if hum then pcall(function() hum:Move(Vector3.zero, false) end) end
end

local function APRelease(hum, root)
    if hum and root then pcall(function() hum:MoveTo(root.Position) end) end
end

local function APReset()
    AP.Target, AP.Path, AP.Index, AP.WanderPos = nil, nil, 1, nil
    AP.StuckPos, AP.StuckSince, AP.LastPathPos = nil, 0, nil
    AP.PathBusy, AP.PauseReason, AP.Walking, AP.ChasePlayer = false, "", false, nil
    AP.StrafeDir, AP.StrafeFlip, AP.BurstLeft, AP.BurstEnd = 1, 0, nil, 0
    AP.LastSelect, AP.RecoverUntil, AP.RecoverDir = -100, 0, nil
    AP.Watch, AP.PeekStart, AP.PatternPhase, AP.LastDodge = nil, nil, 0, -100
    AP.Status = "Auto Play: hazır"
end

local function PressKey(kc)
    if not VIM then return false end
    return pcall(function()
        VIM:SendKeyEvent(true, kc, false, game)
        task.wait(0.03)
        VIM:SendKeyEvent(false, kc, false, game)
    end)
end

local function APManual()
    return os.clock() < (AP.ManualUntil or 0)
end

local function APThreatAngle(t, root)
    local d = root.Position - t.Root.Position
    if d.Magnitude < 0.1 then return 180 end
    return math.deg(math.acos(math.clamp(t.Root.CFrame.LookVector:Dot(d.Unit), -1, 1)))
end

local function APScore(t, root)
    local score = 0
    score = score + (1 - math.clamp(t.Distance / math.max(C.APRange, 1), 0, 1)) * 100
    local hum = t.Character and t.Character:FindFirstChildOfClass("Humanoid")
    if hum and hum.MaxHealth > 0 then
        score = score + (1 - math.clamp(hum.Health / hum.MaxHealth, 0, 1)) * 45
    end
    if t.Visible then score = score + 65 end
    if t.SameFloor then score = score + 40 end
    score = score + (1 - math.clamp(APThreatAngle(t, root) / 180, 0, 1)) * 30
    if C.AILearn then
        score = score + LBonus(S.Learn.Dist[LBin(t.Distance)])
        score = score + LBonus(S.Learn.Weapon[LWeapon()])
        score = score + LBonus(S.Learn.Enemy[t.Player.Name])
        score = score + (LRate(S.Learn.Peek.peek) - 0.5) * C.AILearnStrength * 12
    end
    if AP.Target and AP.Target.Player == t.Player then score = score + C.APSwitchMargin end
    return score
end

local function APValidate(p, cam)
    return ValidateTarget(p, cam, C.APFloorCheck, C.APWallMode ~= "KAPALI" and not C.WallShoot)
end

local function APUpdateTarget(cam)
    local now = os.clock()
    if now - AP.LastSelect < 0.18 then return AP.Target end
    AP.LastSelect = now
    local _, root = APHumanoid()
    if not root then return nil end
    local keep
    if AP.Target and AP.Target.Player and AP.Target.Player.Parent then
        keep = APValidate(AP.Target.Player, cam)
    end
    local fresh, freshScore = nil, -math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        local t = APValidate(p, cam)
        if t and t.Distance <= C.APRange then
            local s = APScore(t, root)
            if s > freshScore then freshScore, fresh = s, t end
        end
    end
    if keep and fresh and fresh.Player ~= keep.Player then
        local keepScore = APScore(keep, root)
        local holding = now - (AP.ChaseSince or 0) < C.APSwitchTime
        if keepScore + C.APSwitchMargin >= freshScore and holding then
            AP.Target = keep
            return keep
        end
        AP.ChaseSince, AP.Target, AP.ChasePlayer = now, fresh, fresh.Player
        return fresh
    end
    if fresh then
        if not keep or keep.Player ~= fresh.Player then
            AP.ChaseSince, AP.ChasePlayer = now, fresh.Player
        end
        AP.Target = fresh
        return fresh
    end
    AP.Target = keep
    return keep
end

local function APHasLOS(root, t)
    if not t.Character then return true end
    local org = root.Position + Vector3.new(0, 2, 0)
    local dir = t.Part.Position - org
    if dir.Magnitude < 1 then return true end
    return Workspace:Raycast(org, dir, RayParams({LP.Character, t.Character})) == nil
end

local function APApproachPoint(t, root)
    if not C.APPeek or not t.Part then return t.Root.Position end
    local part = t.Part
    local ex = {LP.Character, t.Character}
    local best, bestDist = nil, math.huge
    for i = 0, 7 do
        local ang = math.rad(i * 45)
        local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * C.APPeekDist
        local cand = part.Position + off
        local gh = Workspace:Raycast(cand + Vector3.new(0, 7, 0), Vector3.new(0, -16, 0), RayParams(ex))
        if gh then
            cand = gh.Position
            local los = Workspace:Raycast(cand + Vector3.new(0, 2.5, 0), part.Position - cand, RayParams(ex))
            if not los then
                local d = (cand - root.Position).Magnitude
                if d < bestDist then bestDist, best = d, cand end
            end
        end
    end
    return best or t.Root.Position
end

local function APFreeDir(root, from)
    local ex = {LP.Character}
    local best, bestScore = nil, -math.huge
    for i = 0, 7 do
        local ang = math.rad(i * 45 + 22.5)
        local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
        local hit = Workspace:Raycast(root.Position + Vector3.new(0, 2, 0), dir * 7, RayParams(ex))
        local free = hit and (hit.Position - root.Position).Magnitude or 7
        local s = free + (from and dir:Dot(from) or 0) * 3
        if s > bestScore then bestScore, best = s, dir end
    end
    return best
end

local function APWanderPoint(root)
    local a = math.random() * math.pi * 2
    local r = 15 + math.random() * 25
    local off = Vector3.new(math.cos(a)*r, 0, math.sin(a)*r)
    local hit = Workspace:Raycast(root.Position + Vector3.new(0,8,0) + off, Vector3.new(0,-20,0), RayParams({LP.Character}))
    if hit then return hit.Position end
    return root.Position + off
end

local function APComputePath(root, dest)
    if AP.PathBusy then return end
    AP.PathBusy = true
    local org = root.Position
    task.spawn(function()
        local ok, path = pcall(function()
            local p = Pathfinding:CreatePath({AgentRadius=2.5, AgentHeight=5, AgentCanJump=true,
                AgentJumpHeight=8, AgentMaxSlope=60, WaypointSpacing=6})
            p:ComputeAsync(org, dest)
            return p
        end)
        if ok and path and path.Status == Enum.PathStatus.Success then
            local wps = path:GetWaypoints()
            AP.Path, AP.Index = wps, math.min(2, #wps)
        else
            AP.Path = nil
        end
        AP.PathBusy = false
    end)
end

local function APJump(hum)
    if os.clock() - (AP.LastJump or -100) < 0.6 then return end
    AP.LastJump = os.clock()
    hum.Jump = true
end

local function APShouldJump(root, hum)
    if not C.APJump then return false end
    local dir = hum.MoveDirection
    if dir.Magnitude < 0.1 then return false end
    local hit = Workspace:Raycast(root.Position, dir.Unit * 5, RayParams({LP.Character}))
    if not hit then return false end
    if hit.Instance.Transparency >= 0.9 then return false end
    local anc = hit.Instance:FindFirstAncestorOfClass("Model")
    while anc do
        if anc:FindFirstChildOfClass("Humanoid") then return false end
        anc = anc:FindFirstAncestorOfClass("Model")
    end
    if hit.Position.Y < root.Position.Y + 0.6 then return false end
    return true
end

local function APDodge(root, hum)
    if not C.APDodge then return false end
    if os.clock() - AP.LastDodge < 0.35 then return false end
    local ok, parts = pcall(function()
        return Workspace:GetPartBoundsInRadius(root.Position, 40, RayParams({LP.Character}))
    end)
    if not ok or not parts then return false end
    for _, part in ipairs(parts) do
        local v = part.AssemblyLinearVelocity
        if v.Magnitude > 45 then
            local rel = root.Position - part.Position
            local m = rel.Magnitude
            if m > 3 and m < 40 and v.Unit:Dot(rel.Unit) > 0.85 then
                local right = Vector3.new(-rel.Unit.Z, 0, rel.Unit.X)
                local dir = right:Dot(v) > 0 and -right or right
                hum:Move(dir * math.min(hum.WalkSpeed, 20), false)
                AP.Driving, AP.LastDodge = true, os.clock()
                return true
            end
        end
    end
    return false
end

local function APCombatMove(t, hum, root, cam)
    if APDodge(root, hum) then return end
    local flat = Vector3.new(t.Root.Position.X - root.Position.X, 0, t.Root.Position.Z - root.Position.Z)
    if flat.Magnitude < 0.1 then APStop(hum); return end
    local dir = flat.Unit
    local right = Vector3.new(-dir.Z, 0, dir.X)
    local move = Vector3.zero
    local hpRatio = hum.Health / math.max(hum.MaxHealth, 1)

    if C.APCover and hpRatio * 100 <= C.APCoverHP then
        move = move - dir * 1.5
    else
        if t.Distance > C.APStopDistance + 5 then move = move + dir end
        if t.Distance < C.APKiteDist then move = move - dir end
        if C.APRetreat and hpRatio * 100 <= C.APRetreatHP then move = move - dir * 1.4 end
    end

    if C.APStrafe then
        local now = os.clock()
        if C.APStrafePattern == "ZIGZAG" then
            if now > (AP.StrafeFlip or 0) then
                AP.PatternPhase = (AP.PatternPhase or 0) + 1
                AP.StrafeFlip = now + 0.45
            end
            if AP.PatternPhase % 2 == 0 then move = move + dir * 0.7 else move = move - dir * 0.7 end
            AP.StrafeDir = AP.PatternPhase % 4 < 2 and 1 or -1
        elseif C.APStrafePattern == "ORBIT" then
            if now > (AP.StrafeFlip or 0) then
                AP.StrafeDir = 1
                AP.StrafeFlip = now + 2.5
            end
            move = move + dir * 0.35
        else
            if now > (AP.StrafeFlip or 0) then
                AP.StrafeDir = math.random() < 0.5 and -1 or 1
                AP.StrafeFlip = now + 0.5 + math.random() * 1.1
            end
        end
        local side = right * (AP.StrafeDir or 1)
        local hit = Workspace:Raycast(root.Position + Vector3.new(0, 2, 0), side * 4, RayParams({LP.Character, t.Character}))
        if hit then
            AP.StrafeDir = -(AP.StrafeDir or 1)
            AP.StrafeFlip = now + 0.8
            side = right * AP.StrafeDir
        end
        move = move + side * 0.9
    end

    if move.Magnitude < 0.05 then APStop(hum); return end
    hum:Move(move.Unit * math.min(hum.WalkSpeed, C.APStrafeSpeed + 6), false)
    AP.Driving = true
    if APShouldJump(root, hum) then APJump(hum) end
end

local function APWalk(t)
    local hum, root = APHumanoid()
    if not hum or not root or hum.Health <= 0 then return end
    local now = os.clock()
    if now < AP.RecoverUntil and AP.RecoverDir then
        hum:Move(AP.RecoverDir * math.min(hum.WalkSpeed, 18), false)
        if APShouldJump(root, hum) then APJump(hum) end
        AP.Driving = true
        return
    end
    local dest
    if t then
        if t.Distance <= C.APStopDistance and APHasLOS(root, t) then
            AP.Walking = false
            return
        end
        if APHasLOS(root, t) then
            dest = t.Root.Position
            LPeekEnd(true)
        else
            dest = APApproachPoint(t, root)
            LPeekStart()
            if AP.PeekStart and now - AP.PeekStart > 3 then LPeekEnd(false) end
        end
    else
        if not AP.WanderPos or (root.Position - AP.WanderPos).Magnitude < 6
            or os.clock() - AP.LastWander > 8 then
            AP.WanderPos, AP.LastWander = APWanderPoint(root), os.clock()
        end
        dest = AP.WanderPos
    end
    if not dest then APStop(hum); return end
    AP.Driving = true

    if not AP.StuckPos or (root.Position - AP.StuckPos).Magnitude > 2.5 then
        AP.StuckPos, AP.StuckSince = root.Position, now
    elseif now - AP.StuckSince > 1.8 then
        AP.RecoverDir = APFreeDir(root, (dest - root.Position).Unit)
        AP.RecoverUntil = now + 0.55
        AP.StuckPos, AP.StuckSince = root.Position, now
        AP.Path, AP.Index, AP.LastPath, AP.LastPathPos = nil, 1, -100, nil
        APJump(hum)
    end

    local moved = AP.LastPathPos and (dest - AP.LastPathPos).Magnitude or 999
    local needPath = now - AP.LastPath >= C.APRepath or not AP.Path or AP.Index > #AP.Path
    if needPath and (moved > 6 or now - AP.LastPath >= math.max(C.APRepath, 1)) then
        AP.LastPath, AP.LastPathPos = now, dest
        APComputePath(root, dest)
    end

    local wp = AP.Path and AP.Path[AP.Index]
    if wp then
        if wp.Action == Enum.PathWaypointAction.Jump then APJump(hum) end
        if (root.Position - wp.Position).Magnitude < 4 then
            AP.Index = AP.Index + 1
        else
            hum:MoveTo(wp.Position)
        end
        return
    end
    if APShouldJump(root, hum) then APJump(hum) end
    hum:MoveTo(dest)
end

local function APAimPos(t, cam)
    local pos = t.Part.Position + Vector3.new(0, C.AimOffset, 0)
    if C.APLead > 0 then
        local tt = (pos - cam.CFrame.Position).Magnitude / math.max(C.ProjectileSpeed, 1)
        pos = pos + t.Root.AssemblyLinearVelocity * tt * C.APLead
    end
    return pos
end

local function APBurstReady(now)
    local n = math.floor(C.APBurst)
    if n <= 0 then return true end
    if AP.BurstLeft == nil then AP.BurstLeft = n end
    if AP.BurstLeft > 0 then return true end
    if now - (AP.BurstEnd or 0) >= C.APBurstPause then
        AP.BurstLeft = n
        return true
    end
    return false
end

local function APAttack(cam, t, aimPos)
    if not C.APFire or not t then return end
    if t.Distance > C.APAttackRange then return end
    if C.APWallMode ~= "KAPALI" and not C.WallShoot and not t.Visible then return end
    if C.APFloorCheck and not t.SameFloor then return end
    local now = os.clock()
    if now - AP.LastAttack < C.FireDelay/1000 then return end
    if S.FireBusy then return end
    if not APBurstReady(now) then return end
    if AlignmentAngle(cam, aimPos or t.Position) > C.AimAlignment and not C.FireSnap then return end
    if FireOnce(t) then
        AP.LastAttack, AP.LastShot = now, now
        S.FireCount = S.FireCount + 1
        LAttempt(t)
        if C.APBurst > 0 then
            AP.BurstLeft = math.max((AP.BurstLeft or 1) - 1, 0)
            if AP.BurstLeft <= 0 then AP.BurstEnd = now end
        end
    end
end

local function APAmmo(tool)
    if not tool then return nil end
    local a = tool:GetAttribute("Ammo") or tool:GetAttribute("AmmoCount") or tool:GetAttribute("Clip")
    if type(a) == "number" then return a end
    for _, n in ipairs({"Ammo","AmmoCount","Clip","AmmoValue"}) do
        local v = tool:FindFirstChild(n)
        if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then return v.Value end
    end
    return nil
end

local function APReload()
    if not C.APReload then return end
    if S.FireBusy then return end
    local ch = LP.Character
    local tool = ch and ch:FindFirstChildOfClass("Tool")
    if not tool then return end
    local now = os.clock()
    local ammo = APAmmo(tool)
    if ammo ~= nil and ammo <= 1 then
        if now - AP.LastReload < 0.4 then return end
    else
        if now - AP.LastShot < 0.6 then return end
        if now - AP.LastReload < C.APReloadInterval then return end
    end
    AP.LastReload = now
    PressKey(Enum.KeyCode.R)
end

local function APPickupScore(pr)
    local s = (tostring(pr.ActionText).." "..tostring(pr.ObjectText)):lower()
    local score = 1
    for _, kw in ipairs(PICK_BEST) do
        if s:find(kw, 1, true) then score = score + 4; break end
    end
    for _, kw in ipairs(PICK_WORDS) do
        if s:find(kw, 1, true) then score = score + 2; break end
    end
    return score
end

local function APPickup(root)
    if not C.APPickup then return end
    if os.clock() - AP.LastPickup < 0.4 then return end
    AP.LastPickup = os.clock()
    if #AP.Prompts > 250 then table.clear(AP.Prompts) end
    local ok, parts = pcall(function()
        return Workspace:GetPartBoundsInRadius(root.Position, C.APPickupRange, RayParams({LP.Character}))
    end)
    if not ok or not parts then return end
    local best, bestScore = nil, -1
    for _, part in ipairs(parts) do
        local pr = part:FindFirstChildWhichIsA("ProximityPrompt", true)
        if pr and pr.Enabled then
            local score = 1
            if C.APPickupMode == "HEPSI" or APPickupScore(pr) > 1 then
                score = C.APLootPriority and APPickupScore(pr) or 1
            else score = 0 end
            if score > bestScore then bestScore, best = score, pr end
        end
    end
    if not best then return end
    local last = AP.Prompts[best]
    if last and os.clock() - last < 3 then return end
    AP.Prompts[best] = os.clock()
    pcall(function()
        best:InputHoldBegin()
        task.delay(math.max(best.HoldDuration, 0.05) + 0.05, function()
            pcall(function() best:InputHoldEnd() end)
        end)
    end)
end

local function APEquip()
    if not C.APEquip then return end
    if os.clock() - AP.LastEquip < 1 then return end
    AP.LastEquip = os.clock()
    local ch = LP.Character
    if not ch or ch:FindFirstChildOfClass("Tool") then return end
    local bp = LP:FindFirstChildOfClass("Backpack")
    if not bp then return end
    local best, score = nil, 0
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            local n = tool.Name:lower()
            local s = 1
            for _, kw in ipairs(WEAPON_WORDS) do
                if n:find(kw, 1, true) then s = 6; break end
            end
            if APAmmo(tool) ~= nil or tool:FindFirstChild("Ammo") then s = s + 2 end
            if s > score then best, score = tool, s end
        end
    end
    if best then pcall(function() best.Parent = ch end) end
end

local function APClickAt(pos)
    if not VIM then return false end
    return pcall(function()
        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
    end)
end

local function APRespawn()
    if not C.APRespawn then return end
    local hum = APHumanoid()
    if hum and hum.Health > 0 then AP.DeadSince = nil; return end
    AP.DeadSince = AP.DeadSince or os.clock()
    if os.clock() - AP.DeadSince < 3 then return end
    if os.clock() - AP.LastRespawn < 5 then return end
    AP.LastRespawn = os.clock()
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and d.Visible then
            local label = d:IsA("TextButton") and d.Text or d.Name
            local n = (d.Name.." "..tostring(label)):lower()
            local match = false
            for _, kw in ipairs(RESPAWN_WORDS) do
                if n:find(kw, 1, true) then match = true; break end
            end
            if match then
                pcall(function() d:MouseButton1Click() end)
                if d.AbsoluteSize.Magnitude > 4 then
                    APClickAt(d.AbsolutePosition + d.AbsoluteSize/2)
                end
                return
            end
        end
    end
end

local function APAntiAFK()
    if not C.AntiAFK then return end
    if os.clock() - AP.LastAFK < 45 then return end
    AP.LastAFK = os.clock()
    local vu = game:GetService("VirtualUser")
    if not vu then return end
    pcall(function() vu:CaptureController() end)
    pcall(function()
        vu:ClickButton2(Vector2.new(math.random(80, 500), math.random(80, 400)))
    end)
end

local function UpdateAutoPlay(cam)
    if not C.AutoPlay then
        if AP.Active then
            local hum, root = APHumanoid()
            if AP.Driving then APRelease(hum, root) end
            AP.Active, AP.Driving = false, false
            APReset()
        end
        AP.Status, AP.PauseReason = "Auto Play: KAPALI", "kapalı"
        return
    end
    AP.Active = true
    local hum, root = APHumanoid()
    if not hum or not root or hum.Health <= 0 then
        AP.Status, AP.PauseReason = "Auto Play: ölü / karakter yok", "ölü"
        AP.Target, AP.Driving = nil, false
        LDeath()
        APRespawn()
        return
    end
    if (UI.Menu and UI.Menu.Visible) or UIS:GetFocusedTextBox() then
        if AP.Driving then APRelease(hum, root); AP.Driving = false end
        AP.PauseReason = (UI.Menu and UI.Menu.Visible) and "menü açık" or "textbox"
        AP.Status = "Auto Play: duraklatıldı ("..AP.PauseReason..")"
        return
    end
    AP.PauseReason = hum.WalkSpeed <= 0.1 and "WalkSpeed 0" or ""

    local manual = C.APManualOverride and APManual()
    local t = APUpdateTarget(cam)
    LTrack(t)

    if manual then
        if AP.Driving then APRelease(hum, root); AP.Driving = false end
        AP.Status = "Auto Play: manuel kontrol"..(t and (" | hedef "..t.Player.Name) or "")
        APPickup(root); APEquip(); APReload(); APAntiAFK()
        return
    end

    if t then
        local aimPos = APAimPos(t, cam)
        if C.APAim then BeginAim(cam, aimPos, false) end
        local dy = t.Root.Position.Y - root.Position.Y
        if C.APJump and dy > 3.5 and dy < 16 and t.Distance < 32 then APJump(hum) end
        APAttack(cam, t, aimPos)
        if t.Visible and t.Distance <= C.APAttackRange then
            if C.APCombatMove then APCombatMove(t, hum, root, cam) end
            AP.Status = string.format("Ateş: %s | %.0f stud | %s", t.Player.DisplayName,
                t.Distance, t.Visible and "açık" or "duvar")
        elseif C.APWalk then
            APWalk(t)
            AP.Status = string.format("Yaklaşıyor: %s | %.0f stud", t.Player.DisplayName, t.Distance)
        elseif AP.Driving then
            APStop(hum); AP.Driving = false
        end
    else
        if C.APWalk and (C.APWanderFallback or C.APMode ~= "SAVAS") then
            APWalk(nil)
            AP.Status = "Hedef yok, dolaşıyor"
        else
            if AP.Driving then APStop(hum); AP.Driving = false end
            AP.Status = "Hedef yok"
        end
    end
    APPickup(root)
    APEquip()
    APReload()
    APAntiAFK()
end

-- ============================ GAMEPAD ============================

local function RefreshGamepad()
    local ok, list = pcall(function() return UIS:GetConnectedGamepads() end)
    if ok and list and #list > 0 then
        GP.Connected, GP.UserInput, GP.Status = true, list[1], "Gamepad: Bağlı"
    else
        GP.Connected, GP.UserInput, GP.Status = false, nil, "Gamepad: Bağlı değil"
    end
end

local function Deadzone(v, dz)
    if math.abs(v) < dz then return 0 end
    return (v < 0 and -1 or 1) * ((math.abs(v) - dz) / (1 - dz))
end

local function PadInput(kc)
    if not GP.Connected or not GP.UserInput then return nil end
    local ok, st = pcall(function() return UIS:GetGamepadState(GP.UserInput) end)
    if not ok or not st then return nil end
    for _, o in ipairs(st) do if o.KeyCode == kc then return o end end
    return nil
end

local function PadStick(kc)
    local o = PadInput(kc)
    if not o then return Vector2.new(0,0) end
    return Vector2.new(Deadzone(o.Position.X, C.GamepadDeadzone), Deadzone(o.Position.Y, C.GamepadDeadzone))
end

local function PadTrigger(kc)
    local o = PadInput(kc)
    return o and math.clamp(o.Position.Z, 0, 1) or 0
end

local function PadDown(kc)
    if not GP.Connected or not GP.UserInput then return false end
    local ok, v = pcall(function() return UIS:IsGamepadButtonDown(GP.UserInput, kc) end)
    return ok and v
end

local function Vibrate(motor, amp, dur)
    if not C.GamepadVibration or not GP.Connected or not GP.UserInput then return end
    pcall(function() UIS:SetGamepadVibrationMotor(GP.UserInput, motor, math.clamp(amp,0,1)) end)
    if dur then
        task.delay(dur, function()
            pcall(function() UIS:SetGamepadVibrationMotor(GP.UserInput, motor, 0) end)
        end)
    end
end

local function Debug(reason, fmt, ...)
    local now = os.clock()
    if now - S.LastDebugPrint < 0.25 then return end
    S.LastDebugPrint = now
    local line = string.format("[%.1f] %s | %s", now, reason, string.format(fmt, ...))
    if #S.DebugLog >= MAX_LOG then table.remove(S.DebugLog, 1) end
    table.insert(S.DebugLog, line)
end

local function UpdateGamepadFire(cam)
    if not C.GamepadEnabled or not GP.Connected or not C.Aimbot then GP.Firing = false; return end
    if UI.Menu and UI.Menu.Visible then GP.Firing = false; return end
    if PadTrigger(Enum.KeyCode.ButtonR2) < C.GamepadFireThreshold then GP.Firing = false; return end
    GP.Firing = true
    local t = S.LockedPlayer and ValidateLock(cam) or FindTarget(cam, true)
    local ok, why = FireGates(cam, t)
    if not ok then Debug("gate", "%s", why); return end
    if FireOnce(t) then
        S.LastFire = os.clock(); S.FireCount = S.FireCount + 1
        S.FireStatus = string.format("Gamepad: #%d | %s", S.FireCount, t.Player.DisplayName)
        Vibrate(Enum.VibrationMotor.Large, 0.4, 0.05)
    end
end

local function UpdateGamepadLock(cam)
    if not C.GamepadEnabled or not GP.Connected or not C.Aimbot or not C.ESPClickLock
        or (UI.Menu and UI.Menu.Visible) then GP.RBWasDown = false; return end
    local down = PadDown(Enum.KeyCode.ButtonR1)
    if down and not GP.RBWasDown then
        if S.LockedPlayer then ClearLock("Gamepad kilit açma")
        else
            local t = FindTarget(cam, false)
            if t then SetLock(t.Player); Vibrate(Enum.VibrationMotor.Small, 0.3, 0.08) end
        end
    end
    GP.RBWasDown = down
end

local function UpdateGamepadAssist(cam)
    if not C.GamepadEnabled or not GP.Connected or not C.Aimbot then return end
    if C.AutoPlay then return end
    local rel = API("mousemoverel")
    if not rel then return end
    local t = S.LockedPlayer and ValidateLock(cam) or FindTarget(cam, false)
    if not t then return end
    local stick = PadStick(Enum.KeyCode.Thumbstick2)
    if stick.Magnitude <= 0.001 then return end
    local vp = cam.ViewportSize
    local sp, on = cam:WorldToViewportPoint(t.Position)
    if not on or sp.Z <= 0 then return end
    local d = Vector2.new(sp.X, sp.Y) - Vector2.new(vp.X/2, vp.Y/2)
    if d.Magnitude <= C.AimAlignment then return end
    local sd = Vector2.new(stick.X, -stick.Y)
    if sd.Magnitude > 0.001 and sd.Unit:Dot(d.Unit) < 0.2 then return end
    local f = C.Smoothness <= 0.001 and 1 or (1 - math.clamp(C.Smoothness, 0, 0.95))
    pcall(rel, math.floor(d.X*C.GamepadSensitivity*0.01*f), math.floor(d.Y*C.GamepadSensitivity*0.01*f))
end

local function UpdateGamepadMenuToggle()
    if not C.GamepadEnabled or not GP.Connected then GP.StartWasDown = false; return end
    local d = PadDown(Enum.KeyCode.ButtonStart)
    if d and not GP.StartWasDown and not S.GuiHidden and UI.Menu then UI.Menu.Visible = not UI.Menu.Visible end
    GP.StartWasDown = d
end

local function UpdateGamepadNav()
    if not C.GamepadEnabled or not C.GamepadMenuNav or not GP.Connected then return end
    if not UI.Menu or not UI.Menu.Visible then return end
    local now = os.clock()
    if now - GP.LastNav < 0.22 then return end
    local up, down = PadDown(Enum.KeyCode.DPadUp), PadDown(Enum.KeyCode.DPadDown)
    if not up and not down then return end
    GP.LastNav = now
    if down then GP.MenuIndex = GP.MenuIndex + 1 end
    if up then GP.MenuIndex = GP.MenuIndex - 1 end
    if GP.MenuIndex < 1 then GP.MenuIndex = #UI.TabOrder end
    if GP.MenuIndex > #UI.TabOrder then GP.MenuIndex = 1 end
    UI.SelectTab(UI.TabOrder[GP.MenuIndex])
end

-- ============================ ESP ============================

local function MakeESP(p)
    if p == LP or S.Visuals[p] then return end
    local folder = New("Frame", {Name="E_"..p.UserId, Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Visible=false}, UI.Overlay)
    local fill = New("Frame", {BackgroundColor3=COLORS.Accent, BackgroundTransparency=0.78, BorderSizePixel=0, Visible=false}, folder)
    local box = New("Frame", {BackgroundTransparency=1, BorderSizePixel=0}, folder)
    local stroke = Stroke(box, COLORS.Accent, 1.5)
    local corners = {}
    for i = 1, 4 do
        corners[i] = New("Frame", {BackgroundColor3=COLORS.Accent, BorderSizePixel=0, Visible=false}, folder)
    end
    local bones = {}
    for i = 1, 16 do
        bones[i] = New("Frame", {AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=COLORS.Text,
            BorderSizePixel=0, Visible=false}, folder)
    end
    local function Label(sz, col)
        return New("TextLabel", {BackgroundTransparency=1, TextColor3=col, TextStrokeTransparency=0.2,
            Font=Enum.Font.GothamBold, TextSize=sz, Text=""}, folder)
    end
    local hb = New("Frame", {BackgroundColor3=Color3.fromRGB(30,30,30), BorderSizePixel=0}, folder)
    S.Visuals[p] = {
        Folder=folder, Box=box, Fill=fill, Stroke=stroke, Corners=corners, Bones=bones,
        Arrow=New("Frame", {AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=COLORS.Accent,
            BorderSizePixel=0, Visible=false, Size=UDim2.fromOffset(0,0)}, folder),
        HeadDot=New("Frame", {AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=COLORS.Cyan,
            BorderSizePixel=0, Visible=false, Size=UDim2.fromOffset(6,6)}, folder),
        Snapline=New("Frame", {AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=COLORS.Muted,
            BorderSizePixel=0, Visible=false}, folder),
        Name=Label(12, COLORS.Text), Distance=Label(11, COLORS.Accent), Wall=Label(10, COLORS.Green),
        HealthBG=hb,
        HealthFill=New("Frame", {AnchorPoint=Vector2.new(0,1), Position=UDim2.fromScale(0,1),
            BackgroundColor3=COLORS.Green, BorderSizePixel=0}, hb),
        Tracer=New("Frame", {AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=COLORS.Accent,
            BorderSizePixel=0, Visible=false}, folder),
    }
    Corner(S.Visuals[p].HeadDot, 99)
end

local function RemoveESP(p)
    local d = S.Visuals[p]
    if d then d.Folder:Destroy(); S.Visuals[p] = nil end
    S.WallCache[p], S.FloorCache[p], S.TeamCache[p] = nil, nil, nil
    if S.LastTarget == p then S.LastTarget = nil end
    if S.LastRearTarget == p then S.LastRearTarget = nil end
    if S.LockedPlayer == p then ClearLock("Oyuncu ayrıldı") end
    if AP.Target and AP.Target.Player == p then AP.Target = nil end
    if AP.ChasePlayer == p then AP.ChasePlayer = nil end
end

local function DrawBones(d, ch, cam)
    local set = ch:FindFirstChild("UpperTorso") and BONES_R15 or BONES_R6
    local i = 0
    for _, pair in ipairs(set) do
        local a, b = ch:FindFirstChild(pair[1]), ch:FindFirstChild(pair[2])
        if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
            local pa, oa = cam:WorldToViewportPoint(a.Position)
            local pb, ob = cam:WorldToViewportPoint(b.Position)
            if oa and ob and pa.Z > 0 and pb.Z > 0 then
                i = i + 1
                local f = d.Bones[i]
                if f then
                    local va, vb = Vector2.new(pa.X, pa.Y), Vector2.new(pb.X, pb.Y)
                    local dl = vb - va
                    f.Visible = true
                    f.Position = UDim2.fromOffset((va.X+vb.X)/2, (va.Y+vb.Y)/2)
                    f.Size = UDim2.fromOffset(dl.Magnitude, 1)
                    f.Rotation = math.deg(math.atan2(dl.Y, dl.X))
                end
            end
        end
    end
    for j = i + 1, #d.Bones do d.Bones[j].Visible = false end
end

local function RenderESP(cam)
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    for p, d in pairs(S.Visuals) do
        d.Folder.Visible = false
        if C.ESP and IsEnemy(p) then
            local ch, hum, root = GetData(p)
            if ch then
                local mr = MyRoot()
                local dist = mr and (root.Position-mr.Position).Magnitude or (root.Position-cam.CFrame.Position).Magnitude
                if dist <= C.MaxDistance then
                    local top, tOK = cam:WorldToViewportPoint(root.Position + Vector3.new(0,3,0))
                    local bot, bOK = cam:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))
                    if tOK and bOK and top.Z > 0 and bot.Z > 0 then
                        local h = math.abs(bot.Y-top.Y)
                        local w = h * 0.52
                        local cx, cy = (top.X+bot.X)/2, (top.Y+bot.Y)/2
                        d.Folder.Visible = true
                        d.Box.Visible = C.Box and C.BoxStyle == "FULL"
                        d.Fill.Visible = C.FilledBox
                        d.Fill.Position = UDim2.fromOffset(cx-w/2, cy-h/2)
                        d.Fill.Size = UDim2.fromOffset(w, h)
                        d.Box.Position = UDim2.fromOffset(cx-w/2, cy-h/2)
                        d.Box.Size = UDim2.fromOffset(w, h)
                        local cm, cw = C.Box and C.BoxStyle == "CORNER", w*0.28
                        local specs = {{cx-w/2,cy-h/2,cw,1.5},{cx+w/2-cw,cy-h/2,cw,1.5},
                                       {cx-w/2,cy+h/2-1.5,cw,1.5},{cx+w/2-cw,cy+h/2-1.5,cw,1.5}}
                        for i = 1, 4 do
                            local s = specs[i]
                            d.Corners[i].Visible = cm
                            if cm then
                                d.Corners[i].Position = UDim2.fromOffset(s[1], s[2])
                                d.Corners[i].Size = UDim2.fromOffset(s[3], s[4])
                            end
                        end
                        if C.Skeleton then DrawBones(d, ch, cam)
                        else for i = 1, #d.Bones do d.Bones[i].Visible = false end end
                        if C.HeadDot and ch.Head then
                            local hp2, ho = cam:WorldToViewportPoint(ch.Head.Position)
                            d.HeadDot.Visible = ho and hp2.Z > 0
                            if d.HeadDot.Visible then d.HeadDot.Position = UDim2.fromOffset(hp2.X, hp2.Y) end
                        else d.HeadDot.Visible = false end
                        if C.Snapline then
                            d.Snapline.Visible = true
                            d.Snapline.Position = UDim2.fromOffset(cx, (cy+h/2+vp.Y)/2)
                            d.Snapline.Size = UDim2.fromOffset(1, vp.Y - (cy+h/2))
                        else d.Snapline.Visible = false end
                        local ts = C.TextScale and math.clamp(14 - dist/150, 8, 14) or 12
                        d.Name.Visible = C.Names
                        d.Name.TextSize = ts
                        d.Name.Text = p.DisplayName
                        d.Name.Position = UDim2.fromOffset(cx-85, cy-h/2-25)
                        d.Name.Size = UDim2.fromOffset(170, 20)
                        d.Distance.Visible = C.Distance
                        d.Distance.TextSize = math.max(ts - 2, 8)
                        d.Distance.Text = string.format("%.0f studs", dist)
                        d.Distance.Position = UDim2.fromOffset(cx-75, cy+h/2+3)
                        d.Distance.Size = UDim2.fromOffset(150, 18)
                        local r = math.clamp(hum.Health/math.max(hum.MaxHealth,1), 0, 1)
                        d.HealthBG.Visible = C.Health
                        d.HealthBG.Position = UDim2.fromOffset(cx-w/2-9, cy-h/2)
                        d.HealthBG.Size = UDim2.fromOffset(4, h)
                        d.HealthFill.Size = UDim2.fromScale(1, r)
                        d.HealthFill.BackgroundColor3 = Color3.fromRGB(math.floor(255*(1-r)), math.floor(255*r), 50)
                        d.Stroke.Color = C.HealthColorBox
                            and Color3.fromRGB(math.floor(255*(1-r)), math.floor(255*r), 60) or COLORS.Accent
                        d.Stroke.Thickness = (S.LockedPlayer == p) and 3 or 1.5
                        if C.HighlightLocked and S.LockedPlayer == p then d.Stroke.Color = COLORS.Cyan end
                        d.Wall.Visible = C.WallDetection and C.WallInfo
                        if C.WallDetection then
                            local part = GetAimPart(ch, root)
                            local info = WallScan(p, ch, part, cam)
                            local col = WallColor(info)
                            d.Wall.Text, d.Wall.TextColor3 = WallText(info), col
                            d.Wall.Position = UDim2.fromOffset(cx-125, cy+h/2+21)
                            d.Wall.Size = UDim2.fromOffset(250, 20)
                            if C.PenetrationIndicator then d.Stroke.Color = col end
                        end
                        d.Tracer.Visible = false
                        if C.Tracers then
                            local a = Vector2.new(vp.X/2, vp.Y)
                            local b = Vector2.new(cx, cy+h/2)
                            local dl = b - a
                            d.Tracer.Position = UDim2.fromOffset((a.X+b.X)/2, (a.Y+b.Y)/2)
                            d.Tracer.Size = UDim2.fromOffset(dl.Magnitude, 1.5)
                            d.Tracer.Rotation = math.deg(math.atan2(dl.Y, dl.X))
                            d.Tracer.Visible = true
                        end
                        d.Arrow.Visible = false
                    elseif C.OffscreenArrow then
                        local dl = root.Position - cam.CFrame.Position
                        if dl.Magnitude > 0.5 then
                            local look = cam.CFrame.LookVector
                            local ang = math.atan2(dl.X, dl.Z) - math.atan2(look.X, look.Z)
                            local rr = math.min(vp.X, vp.Y) * 0.36
                            d.Folder.Visible = true
                            d.Box.Visible, d.Fill.Visible = false, false
                            d.Name.Visible, d.Distance.Visible, d.HealthBG.Visible = false, false, false
                            d.Wall.Visible, d.Tracer.Visible = false, false
                            d.HeadDot.Visible, d.Snapline.Visible = false, false
                            for i = 1, 4 do d.Corners[i].Visible = false end
                            for i = 1, #d.Bones do d.Bones[i].Visible = false end
                            d.Arrow.Visible = true
                            d.Arrow.Size = UDim2.fromOffset(0, 14)
                            d.Arrow.Position = UDim2.fromOffset(center.X + math.sin(ang)*rr, center.Y - math.cos(ang)*rr)
                            d.Arrow.Rotation = math.deg(-ang)
                        end
                    end
                end
            end
        end
    end
end

-- ============================ CONFIG FILE ============================

local CFG_FOLDER = "UniversalEA/configs"

local function EnsureFolders()
    local mk, ex = API("makefolder"), API("isfolder")
    if not mk then return end
    for _, f in ipairs({"UniversalEA", CFG_FOLDER}) do
        local found = false
        if ex then local ok, r = pcall(ex, f); found = ok and r end
        if not found then pcall(mk, f) end
    end
end

local function SafeName(n)
    local c = tostring(n or ""):gsub("[^%w_-]", "_"):sub(1, 40)
    return c ~= "" and c or "default"
end

local function ApplyConfig(data)
    if type(data) ~= "table" then return false end
    local v = table.clone(DEFAULTS)
    for k, def in pairs(DEFAULTS) do
        local val = data[k]
        if type(val) == type(def) then
            if type(val) == "number" then
                if val == val and math.abs(val) ~= math.huge then
                    v[k] = LIMITS[k] and math.clamp(val, LIMITS[k][1], LIMITS[k][2]) or val
                end
            else v[k] = val end
        end
    end
    if not table.find(AIM_FALLBACK, v.AimPart) then v.AimPart = "Head" end
    if v.BoxStyle ~= "FULL" and v.BoxStyle ~= "CORNER" then v.BoxStyle = "FULL" end
    if not table.find({"HEARTBEAT","RAKNET","BOTH"}, v.GodmodeMethod) then v.GodmodeMethod = "HEARTBEAT" end
    if not table.find({"SAFE","AGGRESSIVE"}, v.GodmodeStrength) then v.GodmodeStrength = "SAFE" end
    if not table.find({"MOUSE","TOOL"}, v.FireMethod) then v.FireMethod = "MOUSE" end
    if not table.find({"AUTO","STRICT","OFF"}, v.TeamMode) then v.TeamMode = "AUTO" end
    if not table.find({"RAYCAST","REMOTE","BOTH"}, v.WallShootMode) then v.WallShootMode = "BOTH" end
    if not table.find({"SAVAS","GEZ","KARMA"}, v.APMode) then v.APMode = "SAVAS" end
    if not table.find({"ESYA","HEPSI"}, v.APPickupMode) then v.APPickupMode = "ESYA" end
    if not table.find({"KAPALI","YUMUSAK","SERT"}, v.APWallMode) then v.APWallMode = "SERT" end
    if not table.find({"SIDE","ZIGZAG","ORBIT"}, v.APStrafePattern) then v.APStrafePattern = "SIDE" end
    if not table.find({"CROSSHAIR","DISTANCE","HEALTH","THREAT"}, v.AimPriority) then v.AimPriority = "CROSSHAIR" end
    if not CAPS.mouserel and v.AimMethod == "MOUSEDELTA" then v.AimMethod = "CAMERA" end
    if not CAPS.hookmm and v.GodmodeMethod ~= "HEARTBEAT" then v.GodmodeMethod = "HEARTBEAT" end
    for k, val in pairs(v) do C[k] = val end
    S.PendingClick, S.PendingAim = false, nil
    S.LastTarget, S.LastRearTarget, S.LastRearSnap = nil, nil, -100
    table.clear(S.WallCache); table.clear(S.FloorCache); table.clear(S.TeamCache)
    table.clear(AP.Prompts)
    APReset()
    S.TeamModeCache.Time = -100
    for _, r in ipairs(S.Refresh) do r() end
    return true
end

local function SaveConfig(name)
    if not CAPS.fileapi then return false, "File API yok" end
    EnsureFolders()
    local data = {}
    for k in pairs(DEFAULTS) do data[k] = C[k] end
    local ok, err = pcall(function()
        API("writefile")(CFG_FOLDER.."/"..SafeName(name)..".json", HttpService:JSONEncode(data))
    end)
    if ok then S.LastProfile = SafeName(name) end
    return ok, ok and ("Kaydedildi: "..SafeName(name)) or tostring(err)
end

local function LoadConfig(name)
    if not CAPS.fileapi then return false, "File API yok" end
    local path = CFG_FOLDER.."/"..SafeName(name)..".json"
    local ok, ex = pcall(function() return API("isfile")(path) end)
    if not ok or not ex then return false, "Config yok" end
    local rok, data = pcall(function() return HttpService:JSONDecode(API("readfile")(path)) end)
    if not rok or not ApplyConfig(data) then return false, "Bozuk config" end
    S.LastProfile = SafeName(name)
    return true, "Yüklendi: "..SafeName(name)
end

local function ShareConfig()
    local data = {}
    for k in pairs(DEFAULTS) do data[k] = C[k] end
    local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then return nil end
    return B64(json, true)
end

local function ImportConfig(code)
    if type(code) ~= "string" or #code < 10 then return false, "Boş kod" end
    local dok, data = pcall(function() return HttpService:JSONDecode(B64(code, false)) end)
    if not dok or not ApplyConfig(data) then return false, "Geçersiz kod" end
    return true, "Config içe aktarıldı"
end

-- ============================ GODMODE ============================

local function GodLog(e)
    if #S.GodmodeLog >= 200 then table.remove(S.GodmodeLog, 1) end
    e.Time = os.clock(); table.insert(S.GodmodeLog, e)
end

local function HeartbeatGodmode()
    if not C.Godmode then return end
    if C.GodmodeMethod == "HEARTBEAT" or C.GodmodeMethod == "BOTH" then
        local hum = GetLocalHumanoid()
        if hum and hum.Parent and hum.Health > 0 and hum.Health < hum.MaxHealth then
            if pcall(function() hum.Health = hum.MaxHealth end) then
                S.GodmodeOverrides = S.GodmodeOverrides + 1
                GodLog({Method="HB", HP=hum.Health})
            end
        end
    end
    if C.GodmodeStrength == "AGGRESSIVE" then
        local hum = GetLocalHumanoid()
        if hum and hum.Health > 0 then
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Dead or st == Enum.HumanoidStateType.FallingDown then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
            end
        end
    end
end

local function DisableDied()
    local hum = GetLocalHumanoid()
    if not hum then return end
    local gc = API("getconnections")
    if not gc then return end
    for _, c in ipairs(S.DiedConns) do pcall(function() c:Disable() end) end
    S.DiedConns = {}
    local ok, conns = pcall(gc, hum.Died)
    if ok and type(conns) == "table" then
        for _, c in ipairs(conns) do
            if C.Godmode and C.GodmodeStrength == "AGGRESSIVE" then
                pcall(function() c:Disable() end)
                table.insert(S.DiedConns, c)
            end
        end
    end
end

local function BumpMaxHealth()
    local hum = GetLocalHumanoid()
    if not hum then return end
    S.PropCache.OldMaxHealth = hum.MaxHealth
    pcall(function() hum.MaxHealth = C.GodmodeMaxHealth end)
    pcall(function() hum.Health = C.GodmodeMaxHealth end)
end

local function RestoreMaxHealth()
    local hum = GetLocalHumanoid()
    if not hum or not S.PropCache.OldMaxHealth then return end
    local old = S.PropCache.OldMaxHealth
    S.PropCache.OldMaxHealth = nil
    pcall(function() hum.MaxHealth = old end)
end

local function InstallHooks()
    if S.GodmodeHooked then return true end
    local hmm = API("hookmetamethod")
    if not hmm then return false end
    local getNamecall = API("getnamecallmethod") or getnamecallmethod
    if type(getNamecall) ~= "function" then getNamecall = function() return "" end end
    local ok = pcall(function()
        local oldNI
        oldNI = hmm(game, "__newindex", NC(function(self, key, value)
            if key == "Health" and C.Godmode then
                local ch = LP.Character
                if ch and self == ch:FindFirstChildOfClass("Humanoid") then
                    local mx = self.MaxHealth
                    if mx > 0 and type(value) == "number" and value > 0 and value < mx then
                        return oldNI(self, key, mx)
                    end
                end
            elseif (key == "WalkSpeed" or key == "JumpPower") and C.KeepProps then
                local ch = LP.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if hum and self == hum and S.PropCache[key]
                    and type(value) == "number" and math.abs(value - S.PropCache[key]) > 0.01 then
                    return oldNI(self, key, S.PropCache[key])
                end
            end
            return oldNI(self, key, value)
        end))

        local oldNC
        oldNC = hmm(game, "__namecall", NC(function(self, ...)
            local m = getNamecall()
            if m == "Kick" and self == LP then
                local reason = tostring((...))
                if #S.KickLog >= 40 then table.remove(S.KickLog, 1) end
                table.insert(S.KickLog, {Time=os.clock(), Reason=reason})
                if C.BypassBlockKick then return end
                return oldNC(self, ...)
            end
            if m == "Raycast" or m == "Spherecast" then
                local result = oldNC(self, ...)
                if C.WallShoot and C.WallShootMode ~= "REMOTE" and not S.InRay and not S.NoWallPass then
                    local a, b, pr = ...
                    local better = WallPass(a, b, pr)
                    if better then return better end
                end
                return result
            end
            if m == "TakeDamage" and C.Godmode and C.GodmodeStrength == "AGGRESSIVE"
                and self.Parent == LP.Character then return 0 end
            if m == "FireServer" then
                if C.WallShoot and C.WallShootMode ~= "RAYCAST" then
                    local pk = table.pack(RewriteArgs(...))
                    if C.BypassThrottle > 0 then
                        local sig = tostring(self).."|"..tostring(pk[1])
                        local now = os.clock()
                        local last = S.ThrottleMap[sig]
                        S.ThrottleMap[sig] = now
                        if last and (now - last)*1000 < C.BypassThrottle then return end
                    end
                    return oldNC(self, table.unpack(pk, 1, pk.n))
                elseif C.BypassThrottle > 0 then
                    local sig = tostring(self).."|"..tostring((...))
                    local now = os.clock()
                    local last = S.ThrottleMap[sig]
                    S.ThrottleMap[sig] = now
                    if last and (now - last)*1000 < C.BypassThrottle then return end
                end
            end
            return oldNC(self, ...)
        end))
    end)
    S.GodmodeHooked = ok
    return ok
end

local function EnableGodmode()
    C.Godmode = true
    if CAPS.hookmm then InstallHooks() end
    if C.GodmodeStrength == "AGGRESSIVE" then BumpMaxHealth(); DisableDied() end
    local hum = GetLocalHumanoid()
    if hum then S.PropCache.WalkSpeed, S.PropCache.JumpPower = hum.WalkSpeed, hum.JumpPower end
end

local function DisableGodmode()
    C.Godmode = false
    if C.GodmodeStrength == "AGGRESSIVE" then RestoreMaxHealth() end
end

-- ============================ RAKNET ============================

local function Hex(d)
    if type(d) ~= "string" then return "(nil)" end
    local o = {}
    for i = 1, math.min(#d, 24) do table.insert(o, string.format("%02X", string.byte(d, i))) end
    if #d > 24 then table.insert(o, "...") end
    return table.concat(o, " ")
end

local function LogPkt(dir, id, size, raw)
    if #S.RakNetLog >= 400 then table.remove(S.RakNetLog, 1) end
    table.insert(S.RakNetLog, {Time=os.clock(), Dir=dir, Id=id, Size=size, Hex=Hex(raw)})
    S.RakNetStats[id] = S.RakNetStats[id] or {recv=0, send=0}
    if dir == "R" then S.RakNetStats[id].recv = S.RakNetStats[id].recv + 1
    else S.RakNetStats[id].send = S.RakNetStats[id].send + 1 end
end

local function FilterPass(id)
    if C.RakNetFilterMode == "OFF" then return true end
    local inL = S.RakNetFilter[id] == true
    if C.RakNetFilterMode == "WHITELIST" then return inL end
    return not inL
end

local function IsHealthPkt(d)
    if type(d) ~= "string" or #d < 2 then return false end
    local id, disc = string.byte(d,1), string.byte(d,2)
    if not DAMAGE_IDS[id] then return false end
    if id == 0x83 then return disc == HEALTH_DISC end
    return true
end

local function RemoveRakHooks()
    local r1, r2 = RakFn("unrecv"), RakFn("unsend")
    if r1 then pcall(r1) end
    if r2 then pcall(r2) end
    S.RakNetHooks, S.RakNetHookStatus = false, "Hooks: Kaldırıldı"
end

local function InstallRakHooks()
    if not S.RakNetLib then S.RakNetHookStatus = "Kütüphane yok"; return false end
    RemoveRakHooks()
    local ar, as = RakFn("recv"), RakFn("send")
    local rok, sok = false, false
    if ar then
        rok = pcall(ar, function(d)
            if not S.Running or type(d) ~= "string" or #d < 1 then return d end
            local id = string.byte(d, 1)
            if C.Godmode and (C.GodmodeMethod == "RAKNET" or C.GodmodeMethod == "BOTH")
                and IsHealthPkt(d) then
                S.GodmodeDrops = S.GodmodeDrops + 1
                GodLog({Method="RN", Id=id, Size=#d})
                return nil
            end
            if not FilterPass(id) then return nil end
            LogPkt("R", id, #d, d)
            S.RakNetLastRecv = d
            if C.RakNetModify and id == 0x83 and #d >= 6 then
                local b = {string.byte(d, 1, #d)}
                b[5] = 0
                return string.char(table.unpack(b))
            end
            return d
        end)
    end
    if C.RakNetSendHook and as then
        sok = pcall(as, function(d)
            if not S.Running then return d end
            if type(d) == "string" and #d > 0 then LogPkt("S", string.byte(d,1), #d, d) end
            return d
        end)
    end
    S.RakNetHooks = rok or sok
    S.RakNetHookStatus = string.format("Hooks: R=%s S=%s", rok and "OK" or "FAIL",
        C.RakNetSendHook and (sok and "OK" or "FAIL") or "OFF")
    return S.RakNetHooks
end

-- ============================ GUI ============================

local function HiddenParent()
    local g = API("gethui") or API("get_hidden_gui")
    if g then local ok, v = pcall(g); if ok and v then return v end end
    return game:GetService("CoreGui")
end

local GUIParent = HiddenParent()
local GUI = New("ScreenGui", {Name="UEA_"..tostring(math.random(100000,999999)),
    ResetOnSpawn=false, IgnoreGuiInset=true, DisplayOrder=2147483000,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, GUIParent)

UI.Overlay = New("Frame", {Name="Overlay", Size=UDim2.fromScale(1,1), BackgroundTransparency=1, BorderSizePixel=0, Active=false}, GUI)

UI.Menu = New("Frame", {Name="Settings", Size=UDim2.fromOffset(660,600), Position=UDim2.new(0.5,-330,0.5,-300),
    BackgroundColor3=COLORS.Background, BorderSizePixel=0, Active=true}, GUI)
Corner(UI.Menu, 12); Stroke(UI.Menu, COLORS.Accent, 1.3)

local Sidebar = New("Frame", {Size=UDim2.new(0,168,1,0), BackgroundColor3=COLORS.Sidebar, BorderSizePixel=0}, UI.Menu)
Corner(Sidebar, 12)

local Brand = New("TextLabel", {Position=UDim2.fromOffset(12,10), Size=UDim2.fromOffset(148,24),
    BackgroundTransparency=1, Text="UNIVERSAL EA", TextColor3=COLORS.Text,
    Font=Enum.Font.GothamBold, TextSize=15, TextXAlignment=Enum.TextXAlignment.Left, Active=true}, Sidebar)
New("TextLabel", {Position=UDim2.fromOffset(12,34), Size=UDim2.fromOffset(148,16), BackgroundTransparency=1,
    Text="v20 | AI öğrenmeli", TextColor3=COLORS.Muted, Font=Enum.Font.Gotham, TextSize=10,
    TextXAlignment=Enum.TextXAlignment.Left}, Sidebar)

UI.Content = New("Frame", {Position=UDim2.fromOffset(182,12), Size=UDim2.new(1,-194,1,-24), BackgroundTransparency=1}, UI.Menu)
UI.TabOrder = {"Aimbot","ESP","Wall Shoot","Wall","360 Scan","Floor","Auto Fire","Auto Play","AI Ogrenme","RakNet","Gamepad","Bypass","Teshis","Config"}

UI.SelectTab = function(name)
    for k, p in pairs(UI.Tabs) do p.Visible = k == name end
    for k, b in pairs(UI.TabButtons) do
        if LOCKED[k] then b.BackgroundColor3, b.TextColor3 = COLORS.Dark, COLORS.Red
        else
            b.BackgroundColor3 = k == name and COLORS.Accent or COLORS.Sidebar
            b.TextColor3 = k == name and COLORS.Text or COLORS.Muted
        end
    end
    local i = table.find(UI.TabOrder, name)
    if i then GP.MenuIndex = i end
end

for i, name in ipairs(UI.TabOrder) do
    local b = New("TextButton", {Position=UDim2.fromOffset(8, 56+(i-1)*36), Size=UDim2.fromOffset(152,31),
        BackgroundColor3=COLORS.Sidebar, BorderSizePixel=0, Text=name, TextColor3=COLORS.Muted,
        Font=Enum.Font.GothamBold, TextSize=11}, Sidebar)
    Corner(b, 7)
    UI.TabButtons[name] = b
    local panel = New("ScrollingFrame", {Name=name.."Tab", Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        BorderSizePixel=0, ScrollBarThickness=3, CanvasSize=UDim2.new(),
        AutomaticCanvasSize=Enum.AutomaticSize.Y, Visible=false}, UI.Content)
    New("UIListLayout", {Padding=UDim.new(0,9), SortOrder=Enum.SortOrder.LayoutOrder}, panel)
    UI.Tabs[name] = panel
    On(b.MouseButton1Click, function() UI.SelectTab(name) end)
end

local function Section(p, t)
    return New("TextLabel", {Size=UDim2.new(1,-10,0,30), BackgroundTransparency=1, Text=t,
        TextColor3=COLORS.Text, Font=Enum.Font.GothamBold, TextSize=16,
        TextXAlignment=Enum.TextXAlignment.Left}, p)
end

local function Button(p, t, cb)
    local b = New("TextButton", {Size=UDim2.new(1,-10,0,36), BackgroundColor3=COLORS.Surface,
        BorderSizePixel=0, Text=t, TextColor3=COLORS.Text, Font=Enum.Font.GothamMedium, TextSize=12}, p)
    Corner(b, 7)
    On(b.MouseButton1Click, function() cb(b) end)
    return b
end

local function Toggle(p, t, key, cb)
    local b
    local function R()
        b.Text = t..": "..(C[key] and "AÇIK" or "KAPALI")
        b.BackgroundColor3 = C[key] and COLORS.Hover or COLORS.Surface
    end
    b = Button(p, "", function() C[key] = not C[key]; if cb then cb(C[key]) end; R() end)
    table.insert(S.Refresh, R); R()
end

local function Slider(p, t, key, mn, mx, dec)
    local hold = New("Frame", {Size=UDim2.new(1,-10,0,54), BackgroundTransparency=1}, p)
    local lbl = New("TextLabel", {Size=UDim2.new(1,0,0,21), BackgroundTransparency=1, TextColor3=COLORS.Text,
        Font=Enum.Font.GothamMedium, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left}, hold)
    local tr = New("Frame", {Position=UDim2.fromOffset(3,34), Size=UDim2.new(1,-6,0,7),
        BackgroundColor3=COLORS.Surface, BorderSizePixel=0, Active=true}, hold)
    Corner(tr, 6)
    local fill = New("Frame", {BackgroundColor3=COLORS.Accent, BorderSizePixel=0}, tr)
    Corner(fill, 6)
    local drag = false
    local function R()
        local r = math.clamp((C[key]-mn)/(mx-mn), 0, 1)
        fill.Size = UDim2.fromScale(r, 1)
        lbl.Text = t..": "..string.format("%."..dec.."f", C[key])
    end
    local function U(x)
        if tr.AbsoluteSize.X <= 0 then return end
        local r = math.clamp((x - tr.AbsolutePosition.X)/tr.AbsoluteSize.X, 0, 1)
        C[key] = mn + r*(mx-mn)
        if r <= 0.01 then C[key] = mn end
        table.clear(S.WallCache)
        R()
    end
    On(tr.InputBegan, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; U(i.Position.X) end end)
    On(UIS.InputChanged, function(i) if drag and i.UserInputType == Enum.UserInputType.MouseMovement then U(i.Position.X) end end)
    On(UIS.InputEnded, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
    table.insert(S.Refresh, R); R()
end

local function Cycle(p, t, key, vals, filter)
    local list = filter and filter(vals) or vals
    local b
    local function R()
        b.Text = t..": "..tostring(C[key])
        if #list == 1 then b.Active, b.Selectable, b.AutoButtonColor = false, false, false; b.TextTransparency = 0.4 end
    end
    b = Button(p, "", function()
        local i = table.find(list, C[key]) or 1
        C[key] = list[i % #list + 1]
        table.clear(S.WallCache); R()
    end)
    table.insert(S.Refresh, R); R()
end

local function Info(p, h)
    local box = New("TextLabel", {Size=UDim2.new(1,-10,0,h or 60), BackgroundColor3=COLORS.Surface,
        BorderSizePixel=0, Text="", TextColor3=COLORS.Muted, TextWrapped=true,
        TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top,
        Font=Enum.Font.Code, TextSize=11}, p)
    Corner(box, 7)
    return box
end

local function TextInput(p, def, ph)
    local b = New("TextBox", {Size=UDim2.new(1,-10,0,36), BackgroundColor3=COLORS.Surface, BorderSizePixel=0,
        Text=def or "", PlaceholderText=ph or "", TextColor3=COLORS.Text, PlaceholderColor3=COLORS.Muted,
        Font=Enum.Font.Code, TextSize=12, ClearTextOnFocus=false}, p)
    Corner(b, 7)
    return b
end

UI.Report = New("Frame", {Name="Report", Size=UDim2.fromOffset(560,400), Position=UDim2.new(0.5,-280,0.5,-200),
    BackgroundColor3=COLORS.Background, BorderSizePixel=0, Active=true, ZIndex=50}, GUI)
Corner(UI.Report, 12); Stroke(UI.Report, COLORS.Accent, 1.4)
New("TextLabel", {Position=UDim2.fromOffset(16,14), Size=UDim2.new(1,-32,0,26), BackgroundTransparency=1,
    Text="EXECUTOR YETENEK RAPORU", TextColor3=COLORS.Text, Font=Enum.Font.GothamBold,
    TextSize=16, TextXAlignment=Enum.TextXAlignment.Left}, UI.Report)
local RScroll = New("ScrollingFrame", {Position=UDim2.fromOffset(16,46), Size=UDim2.new(1,-32,1,-108),
    BackgroundColor3=COLORS.Dark, BorderSizePixel=0, ScrollBarThickness=3, CanvasSize=UDim2.new(),
    AutomaticCanvasSize=Enum.AutomaticSize.Y}, UI.Report)
Corner(RScroll, 8)
New("UIListLayout", {Padding=UDim.new(0,3), SortOrder=Enum.SortOrder.LayoutOrder}, RScroll)

local function RLine(t, c)
    return New("TextLabel", {Size=UDim2.new(1,-8,0,18), BackgroundTransparency=1, Text=t,
        TextColor3=c, Font=Enum.Font.Code, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left}, RScroll)
end

local function BuildReport()
    for _, c in ipairs(RScroll:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
    RLine("Executor: "..tostring(CAPS.executor), COLORS.Cyan)
    local checks = {{"Dosya API",CAPS.fileapi},{"Klasör API",CAPS.folders},{"gethui",CAPS.gethui},
        {"hookmetamethod",CAPS.hookmm},{"getconnections",CAPS.getconn},{"mousemoverel",CAPS.mouserel},
        {"mouse1click/press",CAPS.mouse},{"setclipboard",CAPS.clipboard},{"Raycast",CAPS.raycast},
        {"Spherecast",CAPS.spherecast},{"Gamepad API",CAPS.gamepad},{"RakNet kütüphanesi",CAPS.raknet}}
    local fails = 0
    for _, c in ipairs(checks) do
        if c[2] then RLine("  [OK]    "..c[1], COLORS.Green)
        else fails = fails + 1; RLine("  [YOK]   "..c[1], COLORS.Red) end
    end
    RLine("", COLORS.Text)
    if fails == 0 then RLine("Tüm özellikler kullanılabilir.", COLORS.Green)
    else RLine(fails.." özellik eksik — ilgili sekmeler kilitlendi.", COLORS.Yellow) end
end

local function ApplyLocks()
    if not CAPS.fileapi then LockTab("Config", "Dosya API yok.") end
    if not CAPS.hookmm then
        LockTab("Bypass", "hookmetamethod yok.")
        LockTab("Wall Shoot", "hookmetamethod yok, raycast geçirici kurulamaz.")
    end
    if not CAPS.raknet then LockTab("RakNet", "Executor raknet kütüphanesi sunmuyor.") end
    if not CAPS.mouserel then C.AimMethod = "CAMERA" end
    if not CAPS.mouse and not CAPS.hookmm then C.FireMethod = "TOOL" end
end

local contBtn = New("TextButton", {AnchorPoint=Vector2.new(0,1), Position=UDim2.new(0,16,1,-16),
    Size=UDim2.new(1,-32,0,40), BackgroundColor3=COLORS.Accent, BorderSizePixel=0, Text="DEVAM ET",
    TextColor3=COLORS.Text, Font=Enum.Font.GothamBold, TextSize=13}, UI.Report)
Corner(contBtn, 8)
On(contBtn.MouseButton1Click, function() UI.Report.Visible = false end)

-- ============================ TABS ============================

local T = UI.Tabs

local A = T.Aimbot
Section(A, "Aimbot")
Toggle(A, "Aimbot (sol tık)", "Aimbot")
Toggle(A, "FOV göster", "ShowFOV")
Toggle(A, "Görüş kontrolü", "VisibleCheck")
Toggle(A, "Hareket tahmini", "Prediction")
Cycle(A, "Nişan noktası", "AimPart", AIM_FALLBACK)
Toggle(A, "Görünür noktayı seç", "AutoAimPart")
Cycle(A, "Hedef önceliği", "AimPriority", {"CROSSHAIR","DISTANCE","HEALTH","THREAT"})
Slider(A, "Yumuşatma", "Smoothness", 0, 1, 2)
Slider(A, "İnsanlaştırma", "Humanize", 0, 1, 2)
Slider(A, "FOV", "FOV", 30, 500, 0)
Slider(A, "Nişan offseti", "AimOffset", -5, 15, 1)
Slider(A, "Hitbox genişletme", "HitboxExpand", 0, 3, 1)
Section(A, "Mermi Tahmini")
Slider(A, "Mermi hızı", "ProjectileSpeed", 50, 1500, 0)
Slider(A, "Yerçekimi telafisi", "GravityCompensation", 0, 2, 2)
Slider(A, "Tahmin gücü", "PredictionStrength", 0, 2, 2)
Section(A, "Trigger Bot")
Toggle(A, "Trigger bot", "TriggerBot")
Slider(A, "Trigger gecikmesi", "TriggerDelay", 0, 300, 0)
Section(A, "ESP Kilit")
Toggle(A, "Kutuya tıklayınca kilitle", "ESPClickLock")
Cycle(A, "Nişan metodu", "AimMethod", {"CAMERA","MOUSEDELTA"},
    function(v) if CAPS.mouserel then return v end return {"CAMERA"} end)
Slider(A, "Mouse hassasiyeti", "MouseSensitivity", 0.1, 5, 2)
Slider(A, "Kutu dolgusu", "LockBoxPadding", 0, 30, 0)
UI.LockStatus = Info(A, 44)
UI.LockStatus.Text = "Kilit: yok — bir ESP kutusuna tıkla"

local E = T.ESP
Section(E, "ESP")
Toggle(E, "ESP", "ESP")
Toggle(E, "Kutu", "Box")
Toggle(E, "Kutu dolgusu", "FilledBox")
Cycle(E, "Kutu stili", "BoxStyle", {"FULL","CORNER"})
Toggle(E, "Ekran dışı ok", "OffscreenArrow")
Toggle(E, "İskelet", "Skeleton")
Toggle(E, "Kafa noktası", "HeadDot")
Toggle(E, "Snapline", "Snapline")
Toggle(E, "Kilitli hedefi vurgula", "HighlightLocked")
Toggle(E, "Can rengi kutu", "HealthColorBox")
Toggle(E, "Mesafeye göre yazı", "TextScale")
Toggle(E, "İsim", "Names")
Toggle(E, "Mesafe", "Distance")
Toggle(E, "Can barı", "Health")
Toggle(E, "Tracer", "Tracers")
Toggle(E, "Takım kontrolü", "TeamCheck")
Cycle(E, "Takım modu", "TeamMode", {"AUTO","STRICT","OFF"})
Slider(E, "Maksimum mesafe", "MaxDistance", 100, 5000, 0)
local teamInfo = Info(E, 44)
teamInfo.Text = "AUTO: tek takım veya çoğunluk aynı takımdaysa kapanır. STRICT: her zaman. OFF: herkes düşman."

local W = T["Wall Shoot"]
Section(W, "Duvar Arkası Vurma")
Toggle(W, "Wall Shoot", "WallShoot", function(on)
    if on and CAPS.hookmm then InstallHooks() end
end)
Cycle(W, "Mod", "WallShootMode", {"RAYCAST","REMOTE","BOTH"})
Slider(W, "Maksimum geçiş derinliği", "WallShootDepth", 5, 200, 0)
Toggle(W, "Kutu rengi göstergesi", "WallShootIndicator")
Toggle(W, "Materyal maliyeti", "WallMaterialCost")
Toggle(W, "Sadece bilinen materyal", "WallWhitelist")
local wsInfo = Info(W, 110)
wsInfo.Text = "RAYCAST: client ışınlarını duvardan geçirir. REMOTE: FireServer argümanını hedefe çevirir. Materyal maliyeti metal/betonu pahalı sayar, camı ucuz. Derinlik aşılırsa geçiş yapılmaz."
wsInfo.TextColor3 = COLORS.Muted
UI.WSStatus = Info(W, 40)
UI.WSStatus.Text = "Geçiş: 0 | Remote: 0"
local wsCompat = Info(W, 80)
Button(W, "UYUMLULUK KONTROL", function()
    local ch = LP.Character
    local tool = ch and ch:FindFirstChildOfClass("Tool")
    local bp = LP:FindFirstChildOfClass("Backpack")
    if not tool and bp then tool = bp:FindFirstChildOfClass("Tool") end
    wsCompat.Text = string.format("Oyun: %s\nSilah: %s\nHook: %s\nKurulu: %s", tostring(game.Name),
        tool and tool.Name or "Yok", CAPS.hookmm and "kurulabilir" or "YOK",
        tostring(S.GodmodeHooked))
    wsCompat.TextColor3 = COLORS.Yellow
end)

local WL = T.Wall
Section(WL, "Duvar Taraması")
UI.WallLive = Info(WL, 42)
UI.WallLive.Text = "Tarama: beklemede"
Toggle(WL, "Duvar tespiti", "WallDetection")
Toggle(WL, "Duvar bilgisi", "WallInfo")
Toggle(WL, "Materyal", "WallMaterial")
Toggle(WL, "Kalınlık", "WallThickness")
Toggle(WL, "İnce duvar göstergesi", "PenetrationIndicator")
Toggle(WL, "Spherecast (ince geometri)", "WallSpherecast")
Toggle(WL, "Dekoru yok say", "WallIgnoreDecor")
Slider(WL, "Örnekleme (nokta)", "WallSamples", 1, 6, 0)
Slider(WL, "Görünür sayılma oranı", "WallVisibleRatio", 0.05, 1, 2)
Slider(WL, "Min kalınlık (0 = hepsi)", "WallMinThickness", 0, 2, 2)
Slider(WL, "Saydamlık limiti", "WallTransparencyLimit", 0.5, 1, 2)
Slider(WL, "İnce duvar eşiği", "PenetrationLimit", 0, 20, 1)
Slider(WL, "Min duvar mesafesi", "MinWallDistance", 0, 15, 1)
Button(WL, "HER ŞEYİ ALGILA (SERT)", function()
    C.APWallMode = "SERT"; C.WallSamples = 6; C.WallVisibleRatio = 0.5
    C.WallMinThickness = 0; C.WallTransparencyLimit = 1; C.WallIgnoreDecor = false
    C.WallSpherecast = true; C.MinWallDistance = 1; C.APWallCheck = true
    table.clear(S.WallCache); for _, r in ipairs(S.Refresh) do r() end
end)
Button(WL, "YUMUŞAĞA DÖN", function()
    C.APWallMode = "YUMUSAK"; C.WallSamples = 4; C.WallVisibleRatio = 0.35
    C.WallMinThickness = 0.5; C.WallTransparencyLimit = 0.95; C.MinWallDistance = 4
    table.clear(S.WallCache); for _, r in ipairs(S.Refresh) do r() end
end)

local SC = T["360 Scan"]
Section(SC, "360 Tarayıcı")
Toggle(SC, "360 tarama", "Scan360")
Toggle(SC, "Otomatik arka savunma", "RearDefense")
Toggle(SC, "Anlık arka snap", "RearSnap")
Toggle(SC, "Dikey filtre", "VerticalFilter")
Slider(SC, "Arka mesafe", "RearDistance", 5, 150, 0)
Slider(SC, "Arka açı", "RearAngle", 90, 180, 0)
Slider(SC, "Arka bekleme", "RearCooldown", 0.1, 5, 2)
UI.RearStatus = Info(SC, 40)
UI.RearStatus.Text = "Arka tarayıcı: hazır"

local FL = T.Floor
Section(FL, "Çok Katlı Hedefleme")
Toggle(FL, "Kat tespiti", "FloorDetection")
Toggle(FL, "Aynı kat önceliği", "SameFloorPriority")
Toggle(FL, "Merdiven tespiti", "StairDetection")
Slider(FL, "Yükseklik farkı", "MaxVerticalDifference", 0, 50, 1)
Slider(FL, "Dikey açı", "MaxVerticalAngle", 5, 85, 0)
Toggle(FL, "Hedef stabilitesi", "TargetStability")
Slider(FL, "Geçiş marjı", "TargetSwitchMargin", 0, 100, 0)

local FT = T["Auto Fire"]
Section(FT, "Otomatik Ateş")
Toggle(FT, "Otomatik ateş", "AutoFire")
Toggle(FT, "Kat kontrolü", "AutoFireFloorCheck")
Toggle(FT, "Duvar kontrolü", "AutoFireWallCheck")
Toggle(FT, "Ateş anında kamera sabitle", "FireSnap")
Cycle(FT, "Ateş metodu", "FireMethod", {"MOUSE","TOOL"})
Slider(FT, "Maksimum menzil", "AutoFireRange", 5, 150, 0)
Slider(FT, "Ateş gecikmesi", "FireDelay", 50, 500, 0)
Slider(FT, "Basılı tutma", "FireHold", 20, 300, 0)
Slider(FT, "Hizalama toleransı", "AimAlignment", 0.5, 10, 1)
UI.FireStatus = Info(FT, 50)
UI.FireStatus.Text = "Auto Fire: KAPALI"

local APT = T["Auto Play"]
Section(APT, "Otomatik Oynama")
Toggle(APT, "Otomatik oynama", "AutoPlay", function(on)
    if on then APReset() else
        local hum, root = APHumanoid()
        if AP.Driving then APRelease(hum, root) end
        AP.Driving = false; APReset()
    end
end)
Cycle(APT, "Mod", "APMode", {"SAVAS","GEZ","KARMA"})
Toggle(APT, "Otomatik yürüme", "APWalk")
Toggle(APT, "Otomatik zıplama", "APJump")
Toggle(APT, "Otomatik nişan", "APAim")
Toggle(APT, "Otomatik ateş", "APFire")
Toggle(APT, "Otomatik şarjör (R)", "APReload")
Toggle(APT, "Otomatik silah kuşan", "APEquip")
Toggle(APT, "Otomatik eşya topla", "APPickup")
Cycle(APT, "Toplama filtresi", "APPickupMode", {"ESYA","HEPSI"})
Toggle(APT, "Toplama önceliği", "APLootPriority")
Toggle(APT, "Otomatik respawn", "APRespawn")
Toggle(APT, "Anti-AFK", "AntiAFK")
Section(APT, "Kararlılık")
Cycle(APT, "Duvar kontrolü", "APWallMode", {"KAPALI","YUMUSAK","SERT"})
Toggle(APT, "Manuel kontrol (WASD)", "APManualOverride")
Toggle(APT, "Hedef yoksa dolaş", "APWanderFallback")
Toggle(APT, "Kat kontrolü", "APFloorCheck")
Slider(APT, "Hedef değişim marjı", "APSwitchMargin", 0, 200, 0)
Slider(APT, "Hedef tutma süresi", "APSwitchTime", 0.2, 5, 2)
Section(APT, "Savaş Hareketi")
Toggle(APT, "Ateş ederken yan kayma", "APStrafe")
Cycle(APT, "Yan kayma deseni", "APStrafePattern", {"SIDE","ZIGZAG","ORBIT"})
Toggle(APT, "Mermi kaçırma", "APDodge")
Toggle(APT, "Duvar kenarından bak", "APPeek")
Toggle(APT, "Savaş hareketi", "APCombatMove")
Toggle(APT, "Siper al", "APCover")
Toggle(APT, "Can azalınca geri çekil", "APRetreat")
Slider(APT, "Yan kayma hızı", "APStrafeSpeed", 0, 30, 0)
Slider(APT, "Mesafe koruma", "APKiteDist", 5, 60, 0)
Slider(APT, "Siper canı", "APCoverHP", 5, 90, 0)
Slider(APT, "Geri çekilme canı", "APRetreatHP", 5, 90, 0)
Slider(APT, "Nişan öngörüsü", "APLead", 0, 2, 2)
Slider(APT, "Bakış mesafesi", "APPeekDist", 3, 25, 0)
Section(APT, "Seri Ateş")
Slider(APT, "Seri başına atış (0 = otomatik)", "APBurst", 0, 10, 0)
Slider(APT, "Seri bekleme", "APBurstPause", 0.05, 1.5, 2)
Section(APT, "Mesafeler")
Slider(APT, "Tarama menzili", "APRange", 20, 1000, 0)
Slider(APT, "Saldırı menzili", "APAttackRange", 5, 250, 0)
Slider(APT, "Durma mesafesi", "APStopDistance", 3, 80, 0)
Slider(APT, "Yol yenileme", "APRepath", 0.1, 2, 2)
Slider(APT, "Şarjör aralığı", "APReloadInterval", 0.5, 10, 2)
Slider(APT, "Eşya menzili", "APPickupRange", 5, 80, 0)
local apInfo = Info(APT, 100)
apInfo.Text = "Hedefler mesafe, can, görüş, kat ve tehdide göre puanlanır. Yan kayma deseni ZIGZAG ileri-geri, ORBIT sürekli yaklaşarak döner. Mermi kaçırma yaklaşan hızlı parçalardan yana kayar. Siper canın eşiğin altına inince geri çekilir."
apInfo.TextColor3 = COLORS.Muted
UI.APStatus = Info(APT, 46)
UI.APStatus.Text = "Auto Play: KAPALI"
Button(APT, "DURUMU YENİLE", function() APReset() end)
Button(APT, "HEDEFİ TEMİZLE", function() AP.Target, AP.Path, AP.Index = nil, nil, 1 end)
UI.APTest = Info(APT, 120)
UI.APTest.TextSize = 10
UI.APTest.Text = "TEST / TEŞHİS'e bas."
Button(APT, "TEST / TEŞHİS", function()
    local cam = Workspace.CurrentCamera
    local hum, root = APHumanoid()
    local ch = LP.Character
    local chase = cam and APUpdateTarget(cam)
    local fireT = (chase and cam) and ValidateTarget(chase.Player, cam, C.APFloorCheck,
        C.APWallMode ~= "KAPALI" and not C.WallShoot)
    local scanTxt = "yok"
    if chase and cam then
        local d = WallScan(chase.Player, chase.Character, chase.Part, cam)
        scanTxt = string.format("%d/%d açık (%.2f)", d.Clear, d.Total, d.Ratio)
    end
    UI.APTest.Text = string.format(
        "AutoPlay=%s | Mod=%s | Menü=%s | Manuel=%s\nKarakter=%s Root=%s | WS=%.1f\nKovalama=%s | Ateş=%s | Tarama=%s\nPath=%s | Duraklatma=%s",
        tostring(C.AutoPlay), tostring(C.APMode), tostring(UI.Menu.Visible), tostring(APManual()),
        tostring(ch ~= nil), tostring(root ~= nil), hum and hum.WalkSpeed or -1,
        chase and chase.Player.Name or "yok", fireT and fireT.Player.Name or "yok", scanTxt,
        AP.Path and (#AP.Path.." waypoint, idx "..AP.Index) or "yok",
        AP.PauseReason ~= "" and AP.PauseReason or "yok")
    UI.APTest.TextColor3 = fireT and COLORS.Green or COLORS.Yellow
end)

local AI = T["AI Ogrenme"]
Section(AI, "AI Öğrenme")
UI.AIBox = Info(AI, 92)
UI.AIBox.Text = "Henüz öğrenme yok."
UI.AILog = Info(AI, 100)
UI.AILog.TextSize = 10
UI.AILog.Text = "-"
local function AIRefresh()
    local g = S.Learn.Global
    local rate = g.Attempts > 0 and (g.Hits / g.Attempts * 100) or 0
    local dn, en, wn = 0, 0, 0
    for _ in pairs(S.Learn.Dist) do dn = dn + 1 end
    for _ in pairs(S.Learn.Enemy) do en = en + 1 end
    for _ in pairs(S.Learn.Weapon) do wn = wn + 1 end
    UI.AIBox.Text = string.format("Yer: %s | %s\nDeneme: %d | İsabet: %d (%.0f%%) | Öldürme: %d | Ölüm: %d\nMesafe bandı: %d | Düşman: %d | Silah: %d",
        tostring(game.PlaceId), tostring(game.Name):sub(1, 22), g.Attempts, g.Hits, rate,
        g.Kills, g.Deaths, dn, en, wn)
    UI.AIBox.TextColor3 = g.Attempts > 0 and COLORS.Cyan or COLORS.Muted
end
table.insert(S.Refresh, AIRefresh); AIRefresh()
Toggle(AI, "Öğrenme açık", "AILearn")
Toggle(AI, "Otomatik kaydet", "AILearnSave")
Slider(AI, "Öğrenme gücü", "AILearnStrength", 0, 3, 2)
Button(AI, "EN İYİ ÖĞRENMELER", function()
    local rows = {}
    for k, v in pairs(S.Learn.Dist) do
        if (v.ok or 0) + (v.fail or 0) >= 3 then
            table.insert(rows, {K=k.." stud", R=LRate(v), N=(v.ok or 0)+(v.fail or 0)})
        end
    end
    for k, v in pairs(S.Learn.Weapon) do
        if (v.ok or 0) + (v.fail or 0) >= 3 then
            table.insert(rows, {K=k, R=LRate(v), N=(v.ok or 0)+(v.fail or 0)})
        end
    end
    table.sort(rows, function(a, b) return a.R > b.R end)
    if #rows == 0 then UI.AILog.Text = "Yeterli örnek yok." return end
    local l = {}
    for i = 1, math.min(#rows, 12) do
        table.insert(l, string.format("%s | %.0f%% | %d", rows[i].K, rows[i].R*100, rows[i].N))
    end
    UI.AILog.Text = table.concat(l, "\n")
end)
Button(AI, "ŞİMDİ KAYDET", function() local ok, m = LearnSave(); UI.AILog.Text = m; AIRefresh() end)
Button(AI, "YÜKLE", function() local ok, m = LearnLoad(); UI.AILog.Text = m; AIRefresh() end)
local aiCode = TextInput(AI, "", "Dışa/içe aktarma kodu")
Button(AI, "DIŞA AKTAR", function()
    local code = LearnExport()
    if not code then UI.AILog.Text = "Dışa aktarma başarısız"; return end
    aiCode.Text = code
    local cb = API("setclipboard")
    if cb then pcall(cb, code) end
    UI.AILog.Text = string.format("%d karakter dışa aktarıldı", #code)
end)
Button(AI, "İÇE AKTAR", function()
    local ok, m = LearnImport(aiCode.Text)
    UI.AILog.Text = m; AIRefresh()
end)
Button(AI, "HAFIZAYI SIFIRLA", function()
    LearnReset(); UI.AILog.Text = "Hafıza temizlendi"; AIRefresh()
end)

local RK = T.RakNet
Section(RK, "Godmode")
UI.GodBox = Info(RK, 60)
UI.GodBox.Text = "Godmode: PASİF"
local function RefreshGod()
    local hum = GetLocalHumanoid()
    local hp = hum and string.format("%.0f/%.0f", hum.Health, hum.MaxHealth) or "N/A"
    if C.Godmode then
        UI.GodBox.Text = string.format("AKTİF [%s/%s] HP:%s | Ovr:%d | Drop:%d",
            C.GodmodeMethod, C.GodmodeStrength, hp, S.GodmodeOverrides, S.GodmodeDrops)
        UI.GodBox.TextColor3 = COLORS.Green
    else
        UI.GodBox.Text = string.format("PASİF | Ovr:%d | Drop:%d", S.GodmodeOverrides, S.GodmodeDrops)
        UI.GodBox.TextColor3 = COLORS.Muted
    end
end
table.insert(S.Refresh, RefreshGod)
Button(RK, "GODMODE AÇ / KAPAT", function()
    if C.Godmode then DisableGodmode() else EnableGodmode() end
    RefreshGod(); for _, r in ipairs(S.Refresh) do r() end
end)
Cycle(RK, "Godmode metodu", "GodmodeMethod", {"HEARTBEAT","RAKNET","BOTH"},
    function(v) if CAPS.hookmm and CAPS.raknetRecv then return v end return {"HEARTBEAT"} end)
Cycle(RK, "Godmode gücü", "GodmodeStrength", {"SAFE","AGGRESSIVE"},
    function(v) if CAPS.hookmm and CAPS.getconn then return v end return {"SAFE"} end)
Button(RK, "SAYACAÇLARI SIFIRLA", function()
    S.GodmodeOverrides, S.GodmodeDrops = 0, 0
    table.clear(S.GodmodeLog); RefreshGod()
end)
UI.GodLog = Info(RK, 90)
UI.GodLog.TextSize = 10
UI.GodLog.Text = "Kayıt yok."
Button(RK, "GODMODE KAYDI", function()
    if #S.GodmodeLog == 0 then UI.GodLog.Text = "Kayıt yok."; return end
    local l = {}
    for i = math.max(1, #S.GodmodeLog-14), #S.GodmodeLog do
        table.insert(l, string.format("t=%.1f [%s]", S.GodmodeLog[i].Time, S.GodmodeLog[i].Method))
    end
    UI.GodLog.Text = table.concat(l, "\n")
end)
local surfBox = Info(RK, 50)
surfBox.TextSize = 10
surfBox.Text = "Yüzey: tespit edilmedi."
Button(RK, "YÜZEY TESTİ", function()
    ProbeRakNet()
    local recv = RakFn("recv")
    surfBox.Text = "Kütüphane: "..tostring(S.RakNetLibName).."\n"
        ..(#(CAPS.raknetSurface or {}) > 0 and table.concat(CAPS.raknetSurface, ", ") or "fonksiyon yok")
    surfBox.TextColor3 = recv and COLORS.Green or COLORS.Red
end)
Section(RK, "Hook")
UI.HookBox = Info(RK, 36)
UI.HookBox.Text = "Hooks: pasif"
Toggle(RK, "Receive hook", "RakNetReceiveHook", function()
    if C.RakNetReceiveHook or C.RakNetSendHook then InstallRakHooks() else RemoveRakHooks() end
end)
Toggle(RK, "Send hook", "RakNetSendHook", function()
    if C.RakNetReceiveHook or C.RakNetSendHook then InstallRakHooks() else RemoveRakHooks() end
end)
Toggle(RK, "Paket modify (0x83)", "RakNetModify")
Button(RK, "HOOK UYGULA", function()
    if not S.RakNetLib then UI.HookBox.Text = "Kütüphane gerekli."; return end
    InstallRakHooks(); UI.HookBox.Text = S.RakNetHookStatus
end)
Button(RK, "HOOK KALDIR", function() RemoveRakHooks(); UI.HookBox.Text = S.RakNetHookStatus end)
UI.LogBox = Info(RK, 100)
UI.LogBox.TextSize = 10
UI.LogBox.Text = "Boş."
Button(RK, "LOG (son 15)", function()
    local l = {}
    for i = math.max(1, #S.RakNetLog-14), #S.RakNetLog do
        local e = S.RakNetLog[i]
        table.insert(l, string.format("[%s] 0x%02X %dB %s", e.Dir, e.Id, e.Size, e.Hex))
    end
    UI.LogBox.Text = #l > 0 and table.concat(l, "\n") or "Boş."
end)
Button(RK, "LOG TEMİZLE", function() table.clear(S.RakNetLog); UI.LogBox.Text = "Temizlendi." end)

local PD = T.Gamepad
Section(PD, "Gamepad")
UI.PadBox = Info(PD, 34)
UI.PadBox.Text = GP.Status
Toggle(PD, "Gamepad desteği", "GamepadEnabled")
Toggle(PD, "Titreşim", "GamepadVibration")
Toggle(PD, "D-Pad menü gezinme", "GamepadMenuNav")
Slider(PD, "Stick ölü bölge", "GamepadDeadzone", 0, 0.9, 2)
Slider(PD, "Assist hassasiyeti", "GamepadSensitivity", 0.1, 10, 1)
Slider(PD, "Tetik eşiği", "GamepadFireThreshold", 0.1, 0.95, 2)
UI.DebugBox = Info(PD, 100)
UI.DebugBox.TextSize = 10
UI.DebugBox.Text = "Kapı hatası yok."
Button(PD, "DEBUG LOG YENİLE", function()
    UI.DebugBox.Text = #S.DebugLog > 0 and table.concat(S.DebugLog, "\n") or "Kapı hatası yok."
end)

local BY = T.Bypass
Section(BY, "Anticheat / Uyum")
UI.CompatBox = Info(BY, 120)
UI.CompatBox.TextSize = 10
UI.CompatBox.Text = "TARA'ya bas."
local function ScanCompat()
    local cam = Workspace.CurrentCamera
    local hits, names = 0, {}
    for _, root in ipairs({game:GetService("ReplicatedStorage"), Workspace}) do
        local n = 0
        for _, d in ipairs(root:GetDescendants()) do
            n = n + 1
            if n > 2500 then break end
            local nm = d.Name:lower()
            if nm:find("anticheat") or nm:find("anti_cheat") or nm:find("guard")
                or nm:find("shield") or nm:find("sanity") or nm:find("verify") then
                hits = hits + 1
                if #names < 10 then table.insert(names, d.Name) end
            end
        end
    end
    local teams, seen = 0, {}
    for _, p in ipairs(Players:GetPlayers()) do
        local id = CachedTeam(p)
        if id and not seen[id] then seen[id] = true; teams = teams + 1 end
    end
    local ch = LP.Character
    UI.CompatBox.Text = string.format("Kamera: %s\nMouse: %s\nStreaming: %s\nRig: %s\nTakım: %d\nAC: %d %s",
        cam and cam.CameraType.Name or "yok", UIS.MouseBehavior.Name, tostring(Workspace.StreamingEnabled),
        ch and (ch:FindFirstChild("UpperTorso") and "R15" or "R6/özel") or "yok", teams, hits,
        #names > 0 and ("["..table.concat(names, ", ").."]") or "")
    UI.CompatBox.TextColor3 = COLORS.Cyan
    return {locked = UIS.MouseBehavior == Enum.MouseBehavior.LockCenter,
            streaming = Workspace.StreamingEnabled, teams = teams}
end
Button(BY, "TARA", ScanCompat)
Button(BY, "BU OYUN İÇİN OTO AYAR", function()
    local i = ScanCompat()
    C.AimMethod = i.locked and "CAMERA" or C.AimMethod
    C.MinWallDistance = 2
    C.TeamMode = i.teams <= 1 and "OFF" or "AUTO"
    C.VisibleCheck = not i.locked
    C.AutoFireWallCheck = false
    C.Smoothness = 0
    C.FireDelay = math.max(C.FireDelay, 180)
    if i.streaming then C.MaxDistance = math.min(C.MaxDistance, 900) end
    for _, r in ipairs(S.Refresh) do r() end
    table.clear(S.WallCache); table.clear(S.TeamCache)
    S.TeamModeCache.Time = -100
end)
Section(BY, "Stealth")
Toggle(BY, "CoreGui ebeveyni", "StealthGUI")
Toggle(BY, "WalkSpeed/JumpPower koru", "KeepProps")
Slider(BY, "Remote throttle", "BypassThrottle", 0, 2000, 0)
Toggle(BY, "Kick'i iptal et", "BypassBlockKick")
UI.KickBox = Info(BY, 80)
UI.KickBox.TextSize = 10
UI.KickBox.Text = "Kick yakalanmadı."
Button(BY, "KICK LOG", function()
    if #S.KickLog == 0 then UI.KickBox.Text = "Kick yakalanmadı."; return end
    local l = {}
    for i = math.max(1, #S.KickLog-10), #S.KickLog do
        table.insert(l, string.format("t=%.1f %s", S.KickLog[i].Time, S.KickLog[i].Reason))
    end
    UI.KickBox.Text = table.concat(l, "\n")
end)

local DG = T.Teshis
Section(DG, "Neden çalışmıyor")
UI.PerfBox = Info(DG, 46)
UI.PerfBox.Text = "FPS: - | Ping: - | Remote: 0 | Render hatası: 0"
UI.DiagBox = Info(DG, 240)
UI.DiagBox.TextSize = 10
UI.DiagBox.Text = "ÇALIŞTIR'a bas, çalışmayan oyunda çalıştır."
Button(DG, "ÇALIŞTIR", function()
    local out = {}
    local function L(ok, t) table.insert(out, (ok and "[OK]   " or "[FAIL] ")..t) end
    local cam = Workspace.CurrentCamera
    L(cam ~= nil, "CurrentCamera")
    L(cam and cam.Parent ~= nil, "Camera parent")
    L(cam and cam.ViewportSize.X > 0, "Viewport")
    L(cam and cam.CameraType ~= Enum.CameraType.Scriptable, "CameraType: "..tostring(cam and cam.CameraType.Name))
    L(C.ESP, "C.ESP"); L(C.Aimbot, "C.Aimbot")
    L(S.RenderErrors == 0, "Render hatası: "..tostring(S.RenderErrors))
    L(GUI.Parent ~= nil, "GUI parent")
    L(S.GodmodeHooked, "Hook kurulu")
    L(not Workspace.StreamingEnabled, "Streaming: "..tostring(Workspace.StreamingEnabled))
    if cam then
        local before = cam.CFrame
        local target = before * CFrame.Angles(0, math.rad(6), 0)
        cam.CFrame = target
        task.wait(0.15)
        L((cam.CFrame.LookVector - target.LookVector).Magnitude < 0.05, "Kamera yazımı kalıcı")
        cam.CFrame = before
    end
    local total, en, clear = 0, 0, 0
    local blocker = "yok"
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            total = total + 1
            local c2, _, r2 = GetData(p)
            if c2 and r2 and IsEnemy(p) then
                en = en + 1
                local part = GetAimPart(c2, r2)
                local hit = Workspace:Raycast(cam.CFrame.Position, part.Position-cam.CFrame.Position, RayParams(CameraExcludes(cam)))
                if not hit then clear = clear + 1
                elseif blocker == "yok" then blocker = hit.Instance.Name end
            end
        end
    end
    L(total > 0, "Oyuncu: "..total)
    L(en > 0, "Düşman: "..en)
    L(clear > 0, "Işın temiz: "..clear.." | engel: "..blocker)
    UI.DiagBox.Text = table.concat(out, "\n")
    UI.DiagBox.TextColor3 = COLORS.Cyan
end)
Button(DG, "GUI'yi PlayerGui'ye taşı", function()
    pcall(function() GUI.Parent = PG end)
    GUIParent = PG
end)

local CF = T.Config
Section(CF, "Config")
local cfgName = TextInput(CF, "Arsenal", "Config adı")
UI.CfgStatus = New("TextLabel", {Size=UDim2.new(1,-10,0,44), BackgroundTransparency=1,
    Text="Kaydet veya yükle.", TextColor3=COLORS.Muted, TextWrapped=true,
    Font=Enum.Font.Gotham, TextSize=12}, CF)
local function CfgMsg(ok, m) UI.CfgStatus.Text, UI.CfgStatus.TextColor3 = m, ok and COLORS.Green or COLORS.Red end
Button(CF, "KAYDET", function() local ok, m = SaveConfig(cfgName.Text); CfgMsg(ok, m) end)
Button(CF, "YÜKLE", function() local ok, m = LoadConfig(cfgName.Text); CfgMsg(ok, m) end)
Toggle(CF, "Son config'i açılışta yükle", "AutoLoadLast")
local shareBox = TextInput(CF, "", "Config paylaşım kodu")
Button(CF, "CONFIG DIŞA AKTAR", function()
    local code = ShareConfig()
    if not code then CfgMsg(false, "Dışa aktarma başarısız"); return end
    shareBox.Text = code
    local cb = API("setclipboard")
    if cb then pcall(cb, code) end
    CfgMsg(true, string.format("%d karakter kopyalandı", #code))
end)
Button(CF, "CONFIG İÇE AKTAR", function()
    local ok, m = ImportConfig(shareBox.Text); CfgMsg(ok, m)
end)
Button(CF, "VARSAYILANA DÖN", function() ApplyConfig(DEFAULTS); CfgMsg(true, "Varsayılanlar") end)

-- ============================ DRAG ============================

local drag, dStart, mStart = false, nil, nil
On(Brand.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then drag, dStart, mStart = true, i.Position, UI.Menu.Position end
end)
On(UIS.InputChanged, function(i)
    if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dStart
        UI.Menu.Position = UDim2.new(mStart.X.Scale, mStart.X.Offset+d.X, mStart.Y.Scale, mStart.Y.Offset+d.Y)
    end
end)
On(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
end)

-- ============================ INPUT ============================

On(UIS.InputBegan, function(inp, processed)
    if inp.KeyCode == Enum.KeyCode.Insert then
        S.GuiHidden = not S.GuiHidden
        GUI.Enabled = not S.GuiHidden
        return
    end
    if inp.KeyCode == Enum.KeyCode.RightShift then
        if not S.GuiHidden then UI.Menu.Visible = not UI.Menu.Visible end
        return
    end
    if C.AutoPlay and C.APManualOverride and not processed
        and inp.UserInputType == Enum.UserInputType.Keyboard and MOVE_KEYS[inp.KeyCode] then
        AP.ManualUntil = os.clock() + 1.2
    end
    if inp.UserInputType ~= Enum.UserInputType.MouseButton1 or not C.Aimbot then return end
    local locked = UIS.MouseBehavior == Enum.MouseBehavior.LockCenter
    if processed and not locked then return end
    if UIS:GetFocusedTextBox() then return end
    if UI.Menu.Visible and not locked then return end
    if GP.Connected and C.GamepadEnabled and PadDown(Enum.KeyCode.ButtonR1) then return end
    if C.AutoPlay then return end
    if C.ESPClickLock then
        local hit = HitTest(inp.Position)
        if hit then
            if S.LockedPlayer == hit then ClearLock("Manuel kilit açma") else SetLock(hit) end
            return
        end
    end
    S.PendingClick = true
end)

On(UIS.InputChanged, function(inp)
    if not C.AutoPlay or not C.APManualOverride then return end
    if inp.UserInputType == Enum.UserInputType.Gamepad1 and inp.KeyCode == Enum.KeyCode.Thumbstick1 then
        if math.abs(inp.Position.X) + math.abs(inp.Position.Y) > 0.25 then
            AP.ManualUntil = os.clock() + 1.2
        end
    end
end)

On(Players.PlayerAdded, MakeESP)
On(Players.PlayerRemoving, RemoveESP)
for _, p in ipairs(Players:GetPlayers()) do MakeESP(p) end
On(UIS.GamepadConnected, RefreshGamepad)
On(UIS.GamepadDisconnected, RefreshGamepad)
RefreshGamepad()
On(LP.CharacterAdded, function()
    task.wait(1)
    local hum = GetLocalHumanoid()
    if hum then S.PropCache.WalkSpeed, S.PropCache.JumpPower = hum.WalkSpeed, hum.JumpPower end
    if C.Godmode and C.GodmodeStrength == "AGGRESSIVE" then BumpMaxHealth(); DisableDied() end
    AP.Driving = false
    APReset()
end)

-- ============================ FOV ============================

local FOVCircle = New("Frame", {AnchorPoint=Vector2.new(0.5,0.5), BackgroundTransparency=1, BorderSizePixel=0}, GUI)
New("UICorner", {CornerRadius=UDim.new(1,0)}, FOVCircle)
Stroke(FOVCircle, COLORS.Accent, 1.5)

-- ============================ RENDER ============================

RunService:BindToRenderStep(RENDER_ID, Enum.RenderPriority.Camera.Value + 1, function()
    if not S.Running then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local now = os.clock()
    if S.LastFrame > 0 then
        local dt = now - S.LastFrame
        if dt > 0 then S.Fps = math.floor(0.9 * (S.Fps or 60) + 0.1 * (1 / dt)) end
    end
    S.LastFrame = now
    S.PlayerList = Players:GetPlayers()
    FOVCircle.Visible = C.ShowFOV and C.Aimbot
    FOVCircle.Position = UDim2.fromOffset(vp.X/2, vp.Y/2)
    FOVCircle.Size = UDim2.fromOffset(C.FOV*2, C.FOV*2)
    if not pcall(RenderESP, cam) then S.RenderErrors = S.RenderErrors + 1 end
    if S.PendingClick then
        S.PendingClick = false
        if not S.LockedPlayer then
            local t = FindTarget(cam, false)
            if t then BeginAim(cam, t.Position, false) end
        end
    end
    UpdateGamepadLock(cam); UpdateGamepadFire(cam); UpdateGamepadAssist(cam)
    UpdateGamepadMenuToggle(); UpdateGamepadNav()
    if S.LockedPlayer then
        UI.LockStatus.Text = string.format("Kilit: %s | %s", S.LockedPlayer.DisplayName, C.AimMethod)
        UI.LockStatus.TextColor3 = COLORS.Green
    else
        UI.LockStatus.Text = "Kilit: yok"..(S.LockLostReason ~= "" and (" ("..S.LockLostReason..")") or "")
        UI.LockStatus.TextColor3 = COLORS.Muted
    end
    if now - S.LastRearScan >= 0.15 then
        S.LastRearScan = now
        if C.Aimbot and C.Scan360 and C.RearDefense and not UI.Menu.Visible
            and not UIS:GetFocusedTextBox() and not C.AutoPlay then
            local th = FindRearThreat(cam)
            if th then
                S.RearStatus = string.format("Arka: %s | %.0f | %.0f°", th.Player.DisplayName, th.Distance, th.RearAngle or 0)
                if now - S.LastRearSnap >= C.RearCooldown and S.LastRearTarget ~= th.Player then
                    BeginAim(cam, th.Position, C.RearSnap or C.LocalCameraSnap)
                    S.LastRearSnap = now
                end
                S.LastRearTarget = th.Player
            else
                S.LastRearTarget = nil
                S.RearStatus = "Arka tarayıcı: temiz"
            end
        else
            S.RearStatus = "Arka tarayıcı: pasif"
        end
    end
    if C.AutoPlay then UpdateAutoPlay(cam) else UpdateAutoFire(cam); UpdateTrigger(cam) end
    if C.AILearn and C.AILearnSave and S.LearnDirty and now - S.LearnLastSave > 30 then
        S.LearnLastSave = now
        LearnSave()
    end
    UI.RearStatus.Text = S.RearStatus
    UI.FireStatus.Text = S.FireStatus
    UI.FireStatus.TextColor3 = (C.AutoFire or GP.Firing) and COLORS.Green or COLORS.Muted
    UI.APStatus.Text = AP.Status
    UI.APStatus.TextColor3 = C.AutoPlay and COLORS.Cyan or COLORS.Muted
    if AP.Target then
        local d = WallScan(AP.Target.Player, AP.Target.Character, AP.Target.Part, cam)
        UI.WallLive.Text = string.format("Tarama: %d/%d açık (%.0f%%) | eşik %.0f%% | %s",
            d.Clear, d.Total, d.Ratio*100, C.WallVisibleRatio*100, d.Blocked and "BLOKE" or "AÇIK")
        UI.WallLive.TextColor3 = d.Blocked and COLORS.Red or COLORS.Green
    else
        UI.WallLive.Text = "Tarama: hedef yok"
        UI.WallLive.TextColor3 = COLORS.Muted
    end
    UI.WSStatus.Text = string.format("Geçiş: %d | Remote: %d | Mod: %s",
        S.WallHits, S.RemoteRewrites, C.WallShootMode)
    UI.WSStatus.TextColor3 = C.WallShoot and COLORS.Cyan or COLORS.Muted
    if S.RakNetHooks then
        UI.HookBox.Text = S.RakNetHookStatus.." | Log:"..#S.RakNetLog
        UI.HookBox.TextColor3 = COLORS.Cyan
    end
    if C.Godmode then RefreshGod() end
    local ping = 0
    local okp, pv = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if okp and type(pv) == "number" then ping = math.floor(pv) end
    UI.PerfBox.Text = string.format("FPS: %d | Ping: %d | Remote: %d | Render hatası: %d",
        S.Fps or 0, ping, S.RemoteRewrites, S.RenderErrors)
    UI.PerfBox.TextColor3 = (S.Fps or 60) < 30 and COLORS.Red or COLORS.Muted
    UI.PadBox.Text = GP.Status
    UI.PadBox.TextColor3 = GP.Connected and COLORS.Green or COLORS.Muted
end)

RunService:BindToRenderStep(AIM_ID, 1999, function()
    if not S.Running then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    UpdateAim(cam); UpdateLock(cam)
end)

RunService.Heartbeat:Connect(HeartbeatGodmode)

-- ============================ CLEANUP ============================

local function Cleanup()
    if not S.Running then return end
    S.Running = false
    S.PendingClick, S.PendingAim, S.LockedPlayer = false, nil, nil
    C.Godmode = false
    local hum, root = APHumanoid()
    if AP.Driving then APRelease(hum, root) end
    if S.LearnDirty then pcall(LearnSave) end
    RemoveRakHooks()
    pcall(function() RunService:UnbindFromRenderStep(RENDER_ID) end)
    pcall(function() RunService:UnbindFromRenderStep(AIM_ID) end)
    if S.FireBusy then local r = API("mouse1release"); if r then pcall(r) end end
    for _, c in ipairs(S.Connections) do pcall(function() c:Disconnect() end) end
    table.clear(S.Connections)
    for p in pairs(S.Visuals) do RemoveESP(p) end
    pcall(function() GUI:Destroy() end)
    ENV.UniversalEA_Cleanup, ENV.UniversalESP_Aimbot_Cleanup = nil, nil
end
ENV.UniversalEA_Cleanup, ENV.UniversalESP_Aimbot_Cleanup = Cleanup, Cleanup

-- ============================ STARTUP ============================

Probe()
ProbeRakNet()
task.spawn(function()
    for _, d in ipairs({2, 5, 10, 20}) do
        task.wait(d)
        if CAPS.raknet then break end
        ProbeRakNet()
    end
end)
ApplyLocks()
if CAPS.hookmm then InstallHooks() end
BuildReport()
UI.Report.Visible = true
if not C.StealthGUI then
    if not pcall(function() GUI.Parent = PG end) then GUI.Parent = HiddenParent() end
    GUIParent = GUI.Parent
end
UI.SelectTab("Wall")
ApplyConfig(DEFAULTS)
if C.AILearn and CAPS.fileapi then
    local ok, m = LearnLoad()
    if ok then print("[UEA] AI hafızası "..m) end
end
if C.AutoLoadLast and CAPS.fileapi then
    for _, n in ipairs({"Arsenal","last"}) do
        local ok = LoadConfig(n)
        if ok then break end
    end
end
task.delay(1.5, function()
    if not GUI.Parent or #GUI:GetChildren() == 0 then
        GUI.Parent = PG; GUIParent = PG
        print("[UEA] GUI render etmedi, PlayerGui'ye taşındı")
    end
end)
print("== UNIVERSAL EA V20 ==")
print("Executor: "..tostring(CAPS.executor).." | hook="..tostring(CAPS.hookmm)
    .." kurulu="..tostring(S.GodmodeHooked).." raknet="..tostring(CAPS.raknet))
for k, v in pairs(LOCKED) do print("  KİLİTLİ "..k.." -> "..v) end
print("RightShift: menü | Insert: gizle")
local fn, err = loadstring(src, "UEA")
if not fn then
    warn("SYNTAX HATASI: "..tostring(err))
    return
end
local ok, r = pcall(fn)
if not ok then warn("RUNTIME HATASI: "..tostring(r)) end
