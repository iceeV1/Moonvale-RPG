-- A shared three-wave arena above the village, and a roaming bay guardian.
return function(world,states,register,travel,send,now,bay)
    local V,C = Vector3.new,CFrame.new
    local arena = V(0,360,0)
    local center = C(arena)
    local templates, wave = {},{}
    local deadline,round = 0,0
    for _,model in world.Enemies:GetChildren() do
        templates[model:GetAttribute("Region")] = model
    end
    local room=Instance.new("Model")
    room.Name="MoonVault"
    room.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    local function part(name,cf,size,hex,material,collide)
        local b=Instance.new("Part")
        b.Name=name
        b.Anchored=true
        b.CanCollide=collide
        b.CanTouch=false
        b.CastShadow=false
        b.Color=Color3.fromHex(hex)
        b.Material=Enum.Material[material]
        b.CFrame=center*cf
        b.Size=size
        b.Parent=room
        return b
    end
    part("Floor",C(0,-2,0),V(100,4,100),"32334D","Slate",true)
    for i=0,3 do
        local turn=CFrame.Angles(0,i*math.pi/2,0)
        part("Wall",turn*C(0,5,-49),V(100,10,2),"474663","Marble",true)
        part("Rim",turn*C(0,10,-49),V(100,.4,2),"7CECDF","Neon",false)
        for j=-1,1 do
            local cf=turn*C(j*32,0,-48)
            part("Pillar",cf*C(0,10,0),V(5,20,5),"67638E","Marble",true)
            part("Crown",cf*C(0,22,0)*CFrame.Angles(.78,0,.78),V(4,4,4),"FFCF71","Neon",false)
        end
        for j=1,3 do
            local radius=9*j
            part("Seal",turn*CFrame.Angles(0,.785,0)*C(0,.05,-radius),V(radius*2,.1,.38),"8275D5","Neon",false)
        end
    end
    room.Parent=workspace

    local function create(k,pos,hp,kind,title,color)
        local m=templates[k]:Clone()
        m.Name=kind..k
        m:PivotTo(C(pos+V(0,templates[k].Core.Position.Y,0)))
        m.Core.Color=Color3.fromHex(color)
        m.Core.Tag.Title.TextColor3=Color3.fromHex("FFDF8E")
        m.Parent=world.Enemies
        return register(m,kind,hp,title)
    end
    create(5,bay,1450,"world","ราชันคลื่น","176782")
    world:SetAttribute("GiantAt",0)

    local function publish()
        world:SetAttribute("Wave",round)
        world:SetAttribute("Ends",deadline)
    end
    local function clear()
        for _,e in wave do e.hp=0 e.m:Destroy() e.retired=true end
        table.clear(wave)
    end
    local function advance()
        clear()
        round+=1
        if round==1 then deadline=now()+300 end
        if round==4 then deadline=now()+10 end
        publish()
        if round<3 then
            for i=-1,1 do
                local enemy=create(round+1,arena+V(i*16,0,-6),round*65,"vault",
                    round==1 and "สไลม์ดารา" or "ภูตดารา","9275E8")
                table.insert(wave,enemy)
            end
        elseif round==3 then
            table.insert(wave,create(5,arena,850,"vault","ผู้คุมดวงดาว","A85327"))
        end
        for p in states do
            if p:GetAttribute("InVault") then
                send(p,round==4 and "ผ่านวิหาร • กลับหมู่บ้านใน 10 วินาที" or "วิหารดารา • ระลอก "..round.."/3")
            end
        end
    end
    local function exit(p)
        p:SetAttribute("InVault",false)
        travel(p,V(0,0,33),true)
    end
    local function enter(p)
        if p:GetAttribute("InVault") then exit(p) return end
        if round==4 then send(p,"รอวิหารเปิดรอบถัดไป") return end
        if round==0 then advance() end
        p:SetAttribute("InVault",true)
        travel(p,arena+V(0,0,24),true)
        send(p,"วิหารดารา • ระลอก "..round.."/3  กำจัดศัตรูให้หมด")
    end
    local function tick()
        if round==0 then return end
        local active=false
        for p,st in states do
            if p:GetAttribute("InVault") and st.ready and not st.leaving then active=true end
        end
        if now()>=deadline or not active then
            for p in states do
                if p:GetAttribute("InVault") and not states[p].leaving then exit(p) end
            end
            clear()
            round,deadline=0,0
            publish()
        elseif round<4 then
            for _,e in wave do if e.hp>0 then return end end
            advance()
        end
    end
    publish()
    return {enter=enter,tick=tick,exit=exit}
end
