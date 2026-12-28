-- Lune offline integration test. Real place code and objects, simulated services.
-- No physics, rendering, network or production storage.
local r=table.clone(require("@lune/roblox"))
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local path=require("@lune/process").args[1] or "build/Moonvale.rbxl"
local game=r.deserializePlace(fs.readFile(path))
local w,rs,ss=game.Workspace,game.ReplicatedStorage,game.ServerScriptService
local world=w.Moonvale
local v,c=r.Vector3.new,r.CFrame.new
local function check(condition,name)
    assert(condition,"FAILED: "..name)
    print("PASS",name)
end

local now,delayed=1000,{}
local function advance(dt)
    now+=dt
    for i=#delayed,1,-1 do
        if delayed[i][1]<=now then table.remove(delayed,i)[2]() end
    end
end
local function event()
    local functions={}
    return {
        Connect=function(_,f) table.insert(functions,f) end,
        fire=function(...) for _,f in functions do f(...) end end,
    }
end
local signals={}
local function signal(class,key)
    r.implementProperty(class,key,function(obj)
        local id=obj:GetDebugId()..key
        if not signals[id] then signals[id]=event() end
        return signals[id]
    end)
end
local new=function(class,parent)
    local x=r.Instance.new(class)
    x.Parent=parent
    return x
end
local method=r.implementMethod
method("Instance","WaitForChild",function(self,key) return assert(self:FindFirstChild(key),key) end)
method("Instance","GetAttributeChangedSignal",function() return event() end)
method("Model","GetPivot",function(m) return m.PrimaryPart and m.PrimaryPart.CFrame or c() end)
method("Model","PivotTo",function(m,cf) if not m.PrimaryPart then return end m.PrimaryPart.CFrame=cf m.PrimaryPart.Position=cf.Position end)
method("Humanoid","TakeDamage",function(h,d) h.Health-=d end)
method("Workspace","GetServerTimeNow",function() return now end)
method("Workspace","Raycast",function(_,o,dir) if dir.Y==-5 then return nil end return {Position=v(o.X,o.Y>300 and 360 or 0,o.Z)} end)
method("RemoteEvent","FireClient",function() end)
method("RemoteEvent","FireAllClients",function() end)
method("Player","RequestStreamAroundAsync",function() end)
local roster={}
method("Players","GetPlayers",function() return roster end)
method("Players","GetPlayerByUserId",function(_,id)
    for _,p in roster do if p.UserId==id then return p end end
end)
for _,pair in {{"RemoteEvent","OnServerEvent"},{"ProximityPrompt","Triggered"},{"Player","CharacterAdded"},
    {"Players","PlayerAdded"},{"Players","PlayerRemoving"}} do signal(pair[1],pair[2]) end
game.GameId=0
game:GetService("ServerStorage")
game.Lighting.ClockTime=14
local mockTask={
    spawn=function(f,...) f(...) end,
    delay=function(dt,f) table.insert(delayed,{now+dt,f}) end,
    wait=function(dt) return coroutine.yield(dt) end,
}
local cache={}
local function execute(script)
    local env=table.clone(r)
    env.game,env.workspace,env.script=game,w,script
    env.task,env.time=mockTask,function() return now end
    env.Instance={new=new}
    env.RaycastParams={new=function() return {} end}
    env.require=function(mod)
        if not cache[mod] then cache[mod]=execute(mod) end
        return cache[mod]
    end
    return luau.load(script.Source,{debugName=script.Name,environment=env})()
end
local D,A=execute(rs.MoonData),execute(rs.Adventure)
local count=0
for _,o in game:GetDescendants() do
    if o:IsA("LuaSourceContainer") then
        local dir=o:IsDescendantOf(ss) and "Server" or o:IsDescendantOf(rs) and "Shared" or "Client"
        local suffix=o.ClassName=="Script" and ".server" or o.ClassName=="LocalScript" and ".client" or ""
        assert(o.Source==fs.readFile("src/"..dir.."/"..o.Name..suffix..".lua"),o.Name)
        assert(luau.load(o.Source))
        count+=1
    elseif o:IsA("BasePart") then o.Position=o.CFrame.Position end
end
check(count==10 and #w.Terrain.SmoothGrid>900000 and w.StreamingEnabled,"bundled sources, streaming and terrain")
check(#world.Enemies:GetChildren()==47 and #world.Interactions:GetChildren()==125,"authored scene counts")
local nodes=world.Interactions
local function flat(a) return a*v(1,0,1) end
for _,o in nodes:GetChildren() do assert(o.ProximityPrompt and o:GetAttribute("Key")) end
for i,z in D.zones do
    assert(flat(nodes["Beacon"..i].Position)==z.gate)
    if i>5 then assert(flat(nodes["Rune"..i].Position)==z.p) end
end
check(#D.zones==10 and flat(nodes.Aria.Position)==D.way[1] and flat(w.SpawnLocation.Position)==v(0,0,33),"spawn, Aria, ten gates and five relics")
local roads={}
D.route(function(a,b) table.insert(roads,{a,b}) end)
local obstacles={}
for _,part in world:GetDescendants() do
    if not part:IsA("BasePart") or not part.CanCollide then continue end
    local p=flat(part.Position)
    local bottom=part.Position.Y-part.Size.Y/2
    if bottom>=5 or bottom+part.Size.Y<=2 or part.Name=="Round" then continue end
    table.insert(obstacles,part)
    if (p-D.zones[D.region(p)].p).Magnitude<14 then continue end
    for _,edge in roads do
        local d=edge[2]-edge[1]
        local q=p-edge[1]
        local dist=(q-d*math.clamp(q:Dot(d)/d:Dot(d),0,1)).Magnitude
        assert(dist>=2.5+part.Size.X/2,part.Name.." "..tostring(p))
    end
end
check(#D.trails==19,"19 map routes • centerline clearance estimate (excludes plazas and cylinders)")
for _,z in D.zones do
    for _,part in obstacles do
        local pt=part.CFrame:PointToObjectSpace(z.gate+v(-6,3,0))
        assert(math.abs(pt.X)>part.Size.X*.5+1 or math.abs(pt.Z)>part.Size.Z*.5+1,part.Name..z.name)
    end
end
check(true,"gate landing boxes • static scenery")
method("RunService","IsStudio",function() return true end)
execute(ss.StudioChecks)
local players=game:GetService("Players")
local function player(id)
    local p=new("Player",players)
    p.UserId=id p.Name="User"..id p.DisplayName=p.Name
    local m=new("Model",w)
    local root=new("Part",m)
    root.Name="HumanoidRootPart" m.PrimaryPart=root
    m:PivotTo(c(0,3,33))
    local h=new("Humanoid",m)
    h.MaxHealth=100 h.Health=100
    new("Part",m).Name="RightHand"
    new("Part",m).Name="UpperTorso"
    p.Character=m
    table.insert(roster,p)
    return p,h
end
local p,h=player(1)
local q,h2=player(2)
local server=coroutine.create(function() execute(ss.MoonvaleServer) end)
local function ticks(n)
    for _=1,n do
        advance(.12)
        local ok,dt=coroutine.resume(server,.12)
        if not ok then error(debug.traceback(server,tostring(dt))) end
        assert(dt==.12,"unexpected main loop wait")
    end
end
local function act(who,action,arg)
    advance(.25)
    rs.MoonStrike.OnServerEvent.fire(who,action,arg)
end
local function go(who,pos) who.Character:PivotTo(c(pos)) end
local function get(key) return p:GetAttribute(key) end
local function interact(obj)
    advance(.5)
    go(p,obj.Position)
    obj.ProximityPrompt.Triggered.fire(p)
end
ticks(1)
check(get("Ready") and q:GetAttribute("Ready") and #world.Enemies:GetChildren()==48,"server initialization and bay boss")
act(p,"Warp",4)
check(p.Character.PrimaryPart.Position==v(0,3,33),"reject locked warp")
for i,z in D.zones do
    go(p,z.gate+v(0,3,0)) ticks(1)
    advance(9) act(p,"Warp",i)
    assert(flat(p.Character.PrimaryPart.Position)==z.gate+v(-6,0,0),z.name)
end
check(get("Visited")==1023,"unlock and warp to every zone")
for i=6,10 do
    interact(nodes["Rune"..i])
    local gold=get("Gold")
    h.Health=1
    interact(nodes["Rune"..i])
    assert(get("Gold")==gold and h.Health==h.MaxHealth)
end
act(p,"Sprint",true)
check(get("Relics")==31 and h.WalkSpeed==54 and get("Gold")==255,"relic uniqueness, healing and speed")
act(p,"Ride") assert(h.WalkSpeed==68)
act(p,"Sprint",false) assert(h.WalkSpeed==23)
act(p,"Class",1) assert(h.MaxHealth==130)
act(p,"Buy","Armor") assert(get("Armor")==0)
act(p,"Buy","Ore") act(p,"Buy","Ore") act(p,"Buy","Armor")
check(h.MaxHealth==150 and p.Character.Starblade.Moonplate and A.tier(8)==5,"mount, class, shop validation and armor")
act(p,"Invite",2) act(q,"Accept",1)
assert(get("TeamId")~=0 and get("TeamId")==q:GetAttribute("TeamId"))
go(q,v(100,3,-329)) advance(10) act(p,"Follow",2)
assert(flat(p.Character.PrimaryPart.Position)==flat(q.Character.PrimaryPart.Position))
h2.Health=30 act(p,"Nova") assert(h2.Health==44)
advance(11) act(p,"Class",3) act(p,"Pet") act(p,"Nova")
check(h2.Health==78,"party invite, follow and 14/34 HP heals")
act(p,"Guild",1)
local function kill(m)
    local pos=m.Core.Position
    go(p,pos) go(q,pos)
    for _=1,200 do
        advance(.45) act(p,"Slash")
        if m.Parent~=world.Enemies then return end
    end
    error("failed to defeat "..m.Name)
end
local function guardian(i) return world.Enemies["Guardian"..i] end
go(p,guardian(28).Core.Position) act(p,"Nova")
check(string.find(guardian(28).Core.Tag.Title.Text,"680 / 680")~=nil,"shadow boss locked")
for _,id in {19,20,21,10,11,12,1,2,3,4} do
    assert(get("Stage")<5)
    kill(guardian(id))
end
check(get("Stage")==5 and get("Hunt4")==3 and get("Hunt3")==3 and get("Hunt2")==4 and q:GetAttribute("Stage")==5
    and q:GetAttribute("XP")==get("XP") and q:GetAttribute("Gold")==15+3*20+3*14+4*8,"unordered hunts before Aria, shared XP, gold and progress")
kill(guardian(28))
local gold=get("Gold")
interact(nodes.Aria)
assert(get("Stage")==7 and get("Gold")==gold+150)
interact(nodes.Aria)
check(get("Wins")==1 and get("Gold")==gold+150 and get("Stage")==2 and get("Hunt4")==0,"one payout and reset")
act(p,"Daily") act(p,"Daily")
check(get("Gold")==gold+210 and get("Glory")==20,"daily paid once and guild score")
go(q,nodes.Aria.Position)
act(p,"Offer",{2,1,3})
local id=q:GetAttribute("Offer")
assert(id>0)
act(p,"Confirm",id) assert(get("Seal1")==4)
act(q,"Confirm",id) act(q,"Confirm",id)
check(get("Seal1")==3 and get("Seal3")==4 and q:GetAttribute("Seal1")==5 and q:GetAttribute("Seal3")==2,"trade consent and replay rejection")
advance(4) act(q,"Offer",{1,1,3}) advance(31) ticks(10)
assert(get("Offer")==0)
act(p,"Redeem") assert(get("Seal1")==2 and get("Gold")==gold+245)
kill(world.Enemies.world5)
check(get("Giants")==1 and get("Stage")==2 and world:GetAttribute("GiantAt")>now,"world boss, separate rewards")
advance(6) act(p,"Vault")
for i=1,3 do
    assert(world:GetAttribute("Wave")==i and get("InVault"))
    for _,m in world.Enemies:GetChildren() do
        if m.Name:sub(1,5)=="vault" and m.Parent==world.Enemies then kill(m) end
    end
    ticks(10)
end
advance(11) ticks(10)
check(get("Clears")==1 and not get("InVault") and get("Stage")==2 and get("Hunt2")==0,"three waves, final reward, return and quest isolation")
advance(190) ticks(10)
assert(world.Enemies.world5)
act(p,"Vault") advance(301) ticks(10)
check(not get("InVault") and get("Clears")==1,"timeout and world boss respawn")
act(q,"Leave")
check(get("TeamId")==0,"party cleanup")

-- Profile migration, retry and conflict handling with a private in-memory store.
local uuid=0
method("HttpService","GenerateGUID",function() uuid+=1 return tostring(uuid) end)
local data={Stage=3,Count=2,Gold=300,Visited=7,stamp=80}
local writes,reads=0,0
local store={}
function store:GetAsync()
    reads+=1
    if reads==1 then error("simulate temporary outage") end
    return data
end
function store:UpdateAsync(_,callback)
    writes+=1
    local result=callback(data)
    if result then data=result end
    if writes==1 then error("simulate lost acknowledgement") end
    return result
end
mockTask.wait=advance
local load,save=execute(ss.Profiles)(store,A,D.need,function() end)
local state={ready=true}
load(p,state)
check(reads==2 and get("Hunt2")==4 and get("Hunt3")==2 and get("Hunt4")==0 and get("Gold")==300,"legacy profile migration, load retry")
p:SetAttribute("Relics",19)
p:SetAttribute("Class",2)
save(p,state)
local session={ready=true}
load(q,session)
check(writes==2 and q:GetAttribute("Relics")==19 and q:GetAttribute("Visited")==7 and q:GetAttribute("Class")==2
    and not data.Seal1 and not data.TeamId and not data.InVault,"save retry, rejoin, persistent fields only")
p:SetAttribute("Gold",310)
save(p,state)
q:SetAttribute("Gold",1)
save(q,session)
check(not session.savable and data.Gold==310,"stale writer blocked")
data={Gold="corrupt"}
local bad={ready=true}
load(p,bad) save(p,bad)
assert(not bad.savable and data.Gold=="corrupt")
function store:GetAsync() error("offline") end
local offline={ready=true}
load(q,offline) save(q,offline)
check(not offline.savable and writes==4,"failed or malformed read never overwrites data")
local day=math.floor(os.time()/86400)
for _=1,5 do A.daily(p,day,"kill") end
assert(A.daily(p,day,"claim"))
assert(not A.daily(p,day,"claim"))
A.daily(p,day+1)
check(get("Daily")==0 and get("Claimed")==0,"daily rollover")

-- Run the HUD logic in a simulated mobile environment, without layout or rendering.
local guiService=game:GetService("UserInputService")
guiService.TouchEnabled=true
players.LocalPlayer=p
local pg=new("PlayerGui",p)
local run=game:GetService("RunService")
local originalNew=new
new=function(class,parent)
    local x=originalNew(class,parent)
    if class=="ScreenGui" then x.AbsoluteSize=r.Vector2.new(740,360) end
    if class=="ScrollingFrame" then x.CanvasPosition=r.Vector2.new() end
    return x
end
method("Instance","GetPropertyChangedSignal",function() return event() end)
method("UserInputService","GetFocusedTextBox",function() return nil end)
method("TweenService","Create",function() return {Play=function() end} end)
method("Debris","AddItem",function() end)
method("RemoteEvent","FireServer",function(_,action,arg) act(p,action,arg) end)
for _,pair in {{"Player","AttributeChanged"},{"TextButton","Activated"},{"UserInputService","InputBegan"},
    {"RunService","RenderStepped"},{"RemoteEvent","OnClientEvent"}} do signal(pair[1],pair[2]) end
r.TweenInfo={new=function() return {} end}
local cam=new("Camera",w)
cam.CFrame=c(0,4,39)
w.CurrentCamera=cam
local client=game.StarterPlayer.StarterPlayerScripts.MoonvaleClient
execute(client)
local function tap(text)
    for _,b in pg:GetDescendants() do
        if b:IsA("TextButton") and b.Text==text then b.Activated.fire() return true end
    end
    error("button not found "..text)
end
local function key(name)
    guiService.InputBegan.fire({KeyCode={Name=name}},false)
end
for _,k in {"B","J","K","P","M"} do key(k) end
tap("8")
key("M") tap("8")
key("G")
tap("กิจกรรม") tap("กิลด์") tap("แลกตรา") tap("อาชีพ")
check(#pg.MoonvaleHUD.Navigation:GetChildren()>=6,"HUD startup, map pin toggle and all adventure tabs")
-- Evaluate the original terrain generator at relevant surface points. This is
-- an estimate before voxel interpolation, independent of the mock raycasts.
local terrain=fs.readFile("tools/world/Terrain.lua")
local start=assert(terrain:find("local V=",1,true))
local stop=assert(terrain:find("local function sculpt",1,true))
local sample=luau.load(terrain:sub(start,stop-1).."return sample",{
    environment={Vector3=r.Vector3,Enum=r.Enum,D=D},
})()
for _,edge in roads do
    local a,b=edge[1],edge[2]
    local steps=math.ceil((b-a).Magnitude/4)
    for i=0,steps do
        local at=a:Lerp(b,i/steps)
        local height=sample(at.X,at.Z)
        assert(height>=-1 and height<=2,"steep detour "..tostring(at))
    end
end
for _,node in nodes:GetChildren() do
    if node:GetAttribute("Key")=="Chest" then
        local at=node.Position
        assert(math.abs(at.Y-sample(at.X,at.Z))<=2,"chest offset "..node.Name)
    end
end
check(true,"terrain estimates at 4-stud intervals and authored chest heights")

-- Companion visibility and ability effects, with a camera and a mock frame.
h.HipHeight=2 h.RigType=r.Enum.HumanoidRigType.R15
p:SetAttribute("Pet",1) p:SetAttribute("Riding",true)
go(p,v(0,4,33))
run.RenderStepped.fire(.2)
assert(w:FindFirstChild("Moonling") and w:FindFirstChild("SkyRay"))
rs.MoonStrike.OnClientEvent.fire("FX","Nova",v(0,4,33),p)
assert(p.Character.Starblade.Edge:FindFirstChildOfClass("Trail"))
p:SetAttribute("Pet",0) p:SetAttribute("Riding",false)
run.RenderStepped.fire(.2)
check(not w:FindFirstChild("Moonling") and not w:FindFirstChild("SkyRay"),"pet, mount cleanup and sword trail creation")
