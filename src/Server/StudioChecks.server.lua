-- Read-only diagnostics in Studio Play. No network or saved data.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end

local D = require(game:GetService("ReplicatedStorage"):WaitForChild("MoonData"))
local world = workspace:WaitForChild("Moonvale")
local nodes = world:WaitForChild("Interactions")
local V = Vector3.new
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances = {workspace.Terrain}
ground.IgnoreWater = true
local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Include
solids.FilterDescendantsInstances = {world.Town, world.Frontier, world.Wilderness}
solids.RespectCanCollide = true
local issues,samples = 0,0
local function problem(label,point)
    issues+=1
    warn("[Moonvale] "..label.." "..tostring(point))
end
local function floorAt(point)
    samples+=1
    local hit=workspace:Raycast(V(point.X,140,point.Z),V(0,-200,0),ground)
    return hit and hit.Position.Y
end
local function landing(point,label)
    local y=floorAt(point)
    if not y or math.abs(y)>5 then problem(label.." • ตรวจพื้น",point) return end
    for _,offset in {V(0,0,0),V(-1,0,0),V(1,0,0),V(0,0,-1),V(0,0,1)} do
        local block=workspace:Raycast(V(point.X,y+7,point.Z)+offset,V(0,-5,0),solids)
        if block then problem(label.." • "..block.Instance.Name.." ขวางจุดลง",point) break end
    end
end
landing(workspace.SpawnLocation.Position,"จุดเกิด")
landing(nodes.Aria.Position,"อาเรีย")
for i,zone in D.zones do
    landing(zone.gate+V(-6,0,0),"จุดวาร์ป "..i)
end
for _,node in nodes:GetChildren() do
    if node:GetAttribute("Key")=="Chest" then
        local y=floorAt(node.Position)
        if not y or math.abs(node.Position.Y-node.Size.Y/2-y)>3 then problem("ตรวจระดับหีบ",node.Position) end
    end
end
D.route(function(a,b)
    local steps=math.ceil((a-b).Magnitude/4)
    local previous
    for i=0,steps do
        local point=a:Lerp(b,i/steps)
        local y=floorAt(point)
        if not y or y< -5 or (previous and math.abs(y-previous)>3) then
            problem("ตรวจทางลาด",point)
            break
        end
        previous=y
    end
end)
print(("[Moonvale] ตรวจพื้น %d จุด • พบจุดที่ควรตรวจซ้ำ %d จุด"):format(samples,issues))
