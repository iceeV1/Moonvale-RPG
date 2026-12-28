-- Local, non-colliding visuals for nearby players only. Movement is server-owned.
local V,C,R = Vector3.new,CFrame.new,CFrame.Angles
local function companion(kind)
    local m=Instance.new("Model")
    m.Name=kind
    local function orb(name,pos,size,color,glow,angle)
        local b=Instance.new("Part")
        b.Name=name b.Shape=Enum.PartType.Ball
        b.Size=size b.CFrame=C(pos)*R(0,0,angle or 0)
        b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false b.CastShadow=false
        b.Material=glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
        b.Color=Color3.fromHex(color)
        b.Parent=m
        return b
    end
    local pet=kind=="Moonling"
    if pet then
        m.PrimaryPart=orb("Body",Vector3.zero,V(1.45,1.32,1.3),"BFF9F3")
        orb("Tail",V(0,.1,.66),V(.54,.55,.85),"68DEEA",true)
        for _,s in {-1,1} do
            orb("Ear",V(.43*s,.58,0),V(.35,.82,.36),"79EBDB",false,-s*.37)
            orb("Eye",V(.26*s,.07,-.59),V(.16,.27,.15),"143550")
            orb("Cheek",V(.41*s,-.14,-.49),V(.26,.12,.14),"FF949C")
        end
    else
        m.PrimaryPart=orb("Ray",Vector3.zero,V(3.2,.61,4.8),"25427A")
        orb("Tail",V(0,0,3.2),V(.24,.21,4.6),"75E9FF",true)
        for _,s in {-1,1} do
            orb("Wing",V(1.96*s,0,0),V(4.25,.33,2.6),"397DA5",false,s*.08)
            orb("Tip",V(3.71*s,.16,0),V(1.34,.22,1.1),"72F4E3",true,s*.24)
            orb("Eye",V(.81*s,.19,-1.66),V(.31,.24,.34),"FAD771",true)
        end
    end
    m.Parent=workspace
    return m
end
return function(players)
    local models={}
    local function remove(q)
        if models[q] then
            for _,m in models[q] do m:Destroy() end
            models[q]=nil
        end
    end
    players.PlayerRemoving:Connect(remove)
    local elapsed=0
    return function(dt)
        elapsed+=dt
        if elapsed<1/30 or not workspace.CurrentCamera then return end
        elapsed=0
        local t=time()
        for _,q in players:GetPlayers() do
            local ch=q.Character
            local r=ch and ch:FindFirstChild("HumanoidRootPart")
            local h=ch and ch:FindFirstChildOfClass("Humanoid")
            local pet,ride=q:GetAttribute("Pet")==1,q:GetAttribute("Riding")
            if not r or not h or h.Health<=0 or not (pet or ride) or
                (r.Position-workspace.CurrentCamera.CFrame.Position).Magnitude>125 then remove(q) continue end
            models[q]=models[q] or {}
            local pair=models[q]
            if pet then
                pair.pet=pair.pet or companion("Moonling")
                pair.pet:PivotTo(r.CFrame*C(-2.3,1.2+.29*math.sin(t*3),1.7)*R(0,.25,.12*math.sin(t*3)))
            elseif pair.pet then pair.pet:Destroy() pair.pet=nil end
            if ride then
                local height=h.RigType==Enum.HumanoidRigType.R6 and 3 or h.HipHeight+r.Size.Y/2
                pair.ride=pair.ride or companion("SkyRay")
                pair.ride:PivotTo(r.CFrame*C(0,.31-height+.07*math.sin(t*4),0)*R(.045*math.sin(t*4),0,0))
            elseif pair.ride then pair.ride:Destroy() pair.ride=nil end
        end
    end
end
