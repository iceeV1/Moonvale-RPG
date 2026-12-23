local RS=game:GetService("ReplicatedStorage")
local P=game:GetService("Players")
local D=require(RS:WaitForChild("MoonData"))
local bus=RS:WaitForChild("MoonStrike")
local w=workspace:WaitForChild("Moonvale")
local V=Vector3.new
local rnd=Random.new()
local function now() return workspace:GetServerTimeNow() end
local stats={Level=1,XP=0,Gold=15,Blade=1,Armor=0,Potion=3,Herb=0,Ore=0,Stage=1,Count=0,Visited=1,Wins=0,Hunt2=0,Hunt3=0,Hunt4=0,Relics=0}
local states,creatures={},{}
local persistent=game.GameId>0 and not game:GetService("RunService"):IsStudio()
local store=persistent and game:GetService("DataStoreService"):GetDataStore("MoonvaleIsles_1")
local function send(p,s) bus:FireClient(p,"Toast",s) end
local function add(p,name,n) p:SetAttribute(name,p:GetAttribute(name)+n) end
local function alive(p)
 local c=p.Character local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r,h end
end
local function ready(p) return states[p] and states[p].ready end
local function pause(st,key,sec)
 local t=now() if (st[key] or 0)>t then return true end st[key]=t+sec return false
end
local function updateHealth(p,full)
 local _,h=alive(p)
 if h then
 local mx=D.hp(p:GetAttribute("Level"),p:GetAttribute("Armor"))
 local delta=mx-h.MaxHealth h.MaxHealth=mx h.Health=full and mx or math.clamp(h.Health+math.max(delta,0),1,mx)
 end
end
-- A public server writes only a profile that it successfully loaded.
local function save(p)
 local st=states[p]
 if not store or not st or not st.savable or not st.ready then return end
 local data={stamp=os.time()}
 for k in stats do data[k]=p:GetAttribute(k) end
 local ok=pcall(function()
 store:UpdateAsync("player/"..p.UserId,function(old)
 if old and (old.stamp or 0)>data.stamp then return nil end
 return data
 end) end)
 if not ok and p.Parent then send(p,"บันทึกไม่สำเร็จ • จะลองใหม่รอบถัดไป") end
end
local function blade(p,c)
 local hand=c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm")
 if not hand or not c.Parent then return end
 local old=c:FindFirstChild("Starblade") if old then old:Destroy() end
 local m=Instance.new("Model") m.Name="Starblade" m.Parent=c
 local tint=({"7BFAF1","8DDDFF","AD9DFF","FFB573","FF6BA1"})[math.min(5,p:GetAttribute("Blade"))]
 local function bar(n,y,size,col,neon)
 local b=Instance.new("Part") b.Name=n b.Size=size b.CanCollide=false b.CanQuery=false b.CanTouch=false b.Massless=true
 b.Color=Color3.fromHex(col) b.Material=neon and Enum.Material.Neon or Enum.Material.Metal
 local off=CFrame.new(0,hand.Name=="RightHand" and -.28 or -.9,0)*CFrame.Angles(-1.35,0,0)*CFrame.new(0,y,0)
 b.CFrame=hand.CFrame*off b.Parent=m
 local j=Instance.new("Weld") j.Part0=hand j.Part1=b j.C0=off j.Parent=b
 end
 bar("Grip",0,V(.25,1.65,.25),"643539")
 bar("Guard",.75,V(1.48,.22,.42),"EAA655")
 bar("Steel",2.56,V(.53,3.47,.2),"C6E1FC")
 bar("Edge",2.72,V(.18,3.68,.26),tint,true)
end
local function start(p)
 if states[p] then return end
 local st={gather={},pending={},ready=false} states[p]=st
 for k,v in stats do p:SetAttribute(k,v) end
 p:SetAttribute("TeamId",0) p:SetAttribute("Region",1)
 local scores=Instance.new("Folder",p) scores.Name="leaderstats"
 for _,key in {"Level","Wins"} do
 local n=Instance.new("IntValue",scores) n.Name=key n.Value=p:GetAttribute(key)
 p:GetAttributeChangedSignal(key):Connect(function() n.Value=p:GetAttribute(key) end)
 end
 local function spawn(c)
 local h=c:WaitForChild("Humanoid",8) if not h then return end
 st.sprint=false h.WalkSpeed=23 c:WaitForChild("HumanoidRootPart",8)
 if not c:FindFirstChild("RightHand") and not c:FindFirstChild("Right Arm") then task.wait(.5) end
 if c~=p.Character then return end
 updateHealth(p,true) blade(p,c)
 end
 p.CharacterAdded:Connect(spawn)
 if p.Character then task.spawn(spawn,p.Character) end
 if store then
 local ok,data=pcall(function() return store:GetAsync("player/"..p.UserId) end)
 if not states[p] then return end
 if ok then
 if type(data)=="table" then for k in stats do if type(data[k])=="number" then p:SetAttribute(k,data[k]) end end end
 if data and not data.Hunt2 then
 local n=p:GetAttribute("Stage")
 for j=2,4 do p:SetAttribute("Hunt"..j,n>j and D.need[j] or n==j and p:GetAttribute("Count") or 0) end end
 st.savable=true updateHealth(p,true) if p.Character then blade(p,p.Character) end
 else p:SetAttribute("Offline",true) end end
 st.ready=true p:SetAttribute("Ready",true)
end
local function allies(a,b)
 return a==b or (a:GetAttribute("TeamId")~=0 and a:GetAttribute("TeamId")==b:GetAttribute("TeamId"))
end
local function members(p)
 local list={}
 for q in states do if ready(q) and allies(p,q) then table.insert(list,q) end end
 return list
end
local function leave(p)
 local list=members(p)
 p:SetAttribute("TeamId",0)
 for _,q in list do if q~=p then
 if #list==2 then q:SetAttribute("TeamId",0) end send(q,p.DisplayName.." ออกจากทีมแล้ว")
 end end
end
local teamSeq=0
local function party(p,action,uid)
 local st=states[p]
 if action=="Leave" then leave(p) return end
 if type(uid)~="number" or uid~=uid or math.abs(uid)>1e14 then return end
 local q=P:GetPlayerByUserId(uid)
 if not q or not ready(q) or q==p then return end
 if action=="Invite" then
 if pause(st,"invite",1.4) then return end
 if q:GetAttribute("TeamId")~=0 or #members(p)>=4 then send(p,"เพื่อนมีทีมแล้ว หรือทีมของคุณเต็ม") return end
 if (states[q].pending[p] or 0)>now() then send(p,"รอเพื่อนตอบรับคำเชิญ") return end
 states[q].pending[p]=now()+25 bus:FireClient(q,"Invite",p.UserId,p.DisplayName)
 send(p,"ชวน "..q.DisplayName.." แล้ว")
 elseif action=="Accept" or action=="Decline" then
 if (st.pending[q] or 0)<now() then send(p,"คำเชิญหมดเวลา") return end
 st.pending[q]=nil
 if action=="Decline" then send(q,p.DisplayName.." ปฏิเสธคำเชิญ") return end
 if p:GetAttribute("TeamId")~=0 or #members(q)>=4 then send(p,"ไม่สามารถเข้าทีมได้") return end
 local id=q:GetAttribute("TeamId") if id==0 then teamSeq+=1 id=teamSeq q:SetAttribute("TeamId",id) end
 p:SetAttribute("TeamId",id)
 for _,a in members(q) do send(a,p.DisplayName.." เข้าร่วมทีม") end
 elseif action=="Follow" and allies(p,q) then
 local dest=alive(q)
 if not dest or dest.Position.Y< -14 or dest.Position.Y>200 then return end
 if (st.hurt or 0)>now() then send(p,"รอให้พ้นการต่อสู้ 5 วินาที") return end
 if pause(st,"travel",8) then send(p,"กำลังพักการเดินทาง") return end
 p.Character:PivotTo(dest.CFrame*CFrame.new(0,3,2))
 end
end
P.PlayerAdded:Connect(start)
for _,p in P:GetPlayers() do task.spawn(start,p) end
P.PlayerRemoving:Connect(function(p)
 if states[p] then leave(p) save(p) end
 states[p]=nil for _,s in states do s.pending[p]=nil end
 for _,e in creatures do e.hits[p]=nil end
end)
if persistent then
 task.spawn(function() while task.wait(100) do for p in states do task.spawn(save,p) end end end)
 game:BindToClose(function()
 local waiting=0
 for p in states do waiting+=1 task.spawn(function() save(p) waiting-=1 end) end
 local untilTime=time()+24 repeat task.wait(.15) until waiting==0 or time()>untilTime
 end)
end
local function flag(k) return bit32.lshift(1,k-1) end
local function unlock(p,k)
 if bit32.band(p:GetAttribute("Visited"),flag(k))==0 then
 add(p,"Visited",flag(k)) send(p,"เปิดเส้นทาง • "..D.zones[k].name)
 end
end
local function speed(p,h)
 h.WalkSpeed=states[p].sprint and 44+D.found(p:GetAttribute("Relics"))*2 or 23
end
local function nextHunt(p)
 for j=2,4 do if p:GetAttribute("Hunt"..j)<D.need[j] then return j end end
 return 5
end
local function mission(p)
 local s=p:GetAttribute("Stage")
 if s==1 or s==7 then
 for j=2,4 do p:SetAttribute("Hunt"..j,0) end
 p:SetAttribute("Count",0) p:SetAttribute("Stage",2) send(p,"เลือกเขตล่าได้เลย • เปิดแผนที่เพื่อตั้งจุดหมาย")
 elseif s==6 then add(p,"Wins",1) add(p,"Gold",150) p:SetAttribute("Stage",7) send(p,"พิชิตมูนเวล!   +150 ทอง")
 else bus:FireClient(p,"Open","Quest") end
 updateHealth(p,true)
end
for _,obj in w.Interactions:GetChildren() do
 local key=obj:GetAttribute("Key")
 obj.ProximityPrompt.Triggered:Connect(function(p)
 local r=alive(p) local st=states[p]
 if not r or not ready(p) or (obj.Position-r.Position).Magnitude>14 or pause(st,"interact",.38) then return end
 if key=="Relic" then
 local index=obj:GetAttribute("Index")-5
 if bit32.band(p:GetAttribute("Relics"),flag(index))~=0 then
 updateHealth(p,true) send(p,"ศิลาฟื้นพลังให้คุณแล้ว") return end
 add(p,"Relics",flag(index)) local count=D.found(p:GetAttribute("Relics"))
 add(p,"Gold",count==5 and 120 or 30) add(p,"Potion",1) local _,hum=alive(p) speed(p,hum)
 send(p,"ศิลา "..count.."/5  •  วิ่งเร็วขึ้น  +2   •   +"..(count==5 and 120 or 30).." ทอง")
 elseif key=="Quest" then mission(p)
 elseif key=="Rest" then updateHealth(p,true) send(p,"พักที่โรงแรม • พลังชีวิตเต็มแล้ว")
 elseif key=="Map" or key=="Shop" or key=="Party" then bus:FireClient(p,"Open",key)
 else
 local left=(st.gather[obj] or 0)-now()
 if left>0 then send(p,"กลับมาอีกครั้งใน "..math.ceil(left).." วินาที") return end
 local cd=key=="Chest" and 150 or 40
 st.gather[obj]=now()+cd bus:FireClient(p,"Gather",obj,cd)
 if key=="Chest" then add(p,"Gold",24) add(p,"Potion",1) send(p,"เปิดหีบ   +24 ทอง   +1 ยา")
 elseif key=="Herb" then add(p,"Herb",2) send(p,"+2 สมุนไพร")
 elseif key=="Ore" then add(p,"Ore",2) send(p,"+2 แร่ดาว") end end
 end)
end
local function shop(p,id)
 for _,t in D.recipes do if t[1]==id then
 local k=t[6]
 if (k=="Blade" or k=="Armor") and p:GetAttribute(k)>=10 then send(p,"อุปกรณ์ถึงระดับสูงสุดแล้ว") return end
 if p:GetAttribute("Gold")<t[3] or p:GetAttribute("Herb")<t[4] or p:GetAttribute("Ore")<t[5] then send(p,"วัตถุดิบหรือทองไม่พอ") return end
 add(p,"Gold",-t[3]) add(p,"Herb",-t[4]) add(p,"Ore",-t[5])
 add(p,k,id=="Brew" and 2 or id=="Trade" and 8 or 1)
 if k=="Armor" then updateHealth(p,false) elseif k=="Blade" then blade(p,p.Character) end
 send(p,t[2]) return
 end end
end
local function reward(p,k)
 local gp=({0,8,14,20,80})[k] local xp=({0,25,35,45,120})[k]
 add(p,"Gold",gp) add(p,"XP",xp)
 if k>=3 then add(p,"Ore",1) else add(p,"Herb",1) end
 local lv=p:GetAttribute("Level")
 while p:GetAttribute("XP")>=60 do add(p,"XP",-60) add(p,"Level",1) end
 if lv~=p:GetAttribute("Level") then updateHealth(p,true) end
 local msg="+"..gp.." ทอง   +"..xp.." XP"..(k>=3 and "   +1 แร่" or "   +1 สมุนไพร")
 local stage=p:GetAttribute("Stage")
 if k<5 and stage<5 then
 local key="Hunt"..k
 if p:GetAttribute(key)<D.need[k] then
 add(p,key,1)
 local nextStage=nextHunt(p)
 p:SetAttribute("Stage",nextStage)
 if nextStage==5 then msg="ผนึกสลายแล้ว • ท้าราชาเงาที่วิหารคราส"
 elseif p:GetAttribute(key)==D.need[k] then msg=D.zones[k].name.." สำเร็จ!  เลือกจุดหมายใหม่ได้เลย"
 else msg=D.monsters[k].."  "..p:GetAttribute(key).."/"..D.need[k].."   •   "..msg end
 end
 elseif k==5 and stage==5 then p:SetAttribute("Stage",6) msg="กำจัดราชาเงาแล้ว • กลับไปหาอาเรีย" end
 send(p,msg)
end
local function label(e)
 e.m.Core.Tag.Title.Text=D.monsters[e.k].."   "..e.hp.." / "..e.max
end
for _,m in w.Enemies:GetChildren() do
 local k=m:GetAttribute("Region")
 local mx=({0,52,90,128,680})[k]
 local e={m=m,k=k,hp=mx,max=mx,home=m:GetPivot(),hits={},next=0}
 table.insert(creatures,e) label(e)
end
local function down(e,pos)
 local list={}
 for hitter,t in e.hits do
 if now()-t<=18 and ready(hitter) then
 for _,q in members(hitter) do
 local r=alive(q) if r and (r.Position-pos).Magnitude<80 then list[q]=true end
 end end end
 e.hits={} e.warn=nil e.m.Parent=game.ServerStorage
 for p in list do reward(p,e.k) end
 task.delay(e.k==5 and 30 or 16,function()
 e.hp=e.max e.m:PivotTo(e.home) label(e) e.m.Parent=w.Enemies
 end)
end
local function use(p,action,r,h)
 local st=states[p]
 local nova=action=="Nova"
 if pause(st,action,nova and 5 or .43) then return end
 local pos=r.Position local radius=nova and 17 or 11
 local dmg=D.damage(p:GetAttribute("Level"),p:GetAttribute("Blade"))*(nova and 3 or 1)
 bus:FireAllClients("FX",action,pos,p)
 if nova then
 for _,q in members(p) do
 local a,b=alive(q)
 if a and (a.Position-pos).Magnitude<=26 then b.Health=math.min(b.Health+14,b.MaxHealth) end
 end end
 for _,e in creatures do
 if e.hp<=0 then continue end
 local v=e.m.Core.Position
 if (pos-v).Magnitude<=radius+(e.k==5 and 3 or 0) then
 if e.k==5 and p:GetAttribute("Stage")<5 then send(p,"ล่าให้ครบสามเขตก่อนท้าราชาเงา") continue end
 st.hurt=now()+5 e.hits[p]=now()
 e.hp=math.max(0,e.hp-dmg) label(e)
 bus:FireAllClients("Hit",e.m,v,dmg)
 if e.hp==0 then down(e,v) end
 end end
end
bus.OnServerEvent:Connect(function(p,action,arg)
 if not ready(p) or type(action)~="string" then return end
 local st=states[p] local r,h=alive(p)
 if not r then return end
 if action=="Slash" or action=="Nova" then use(p,action,r,h) return end
 if pause(st,"input",.16) then return end
 if action=="Drink" then
 if p:GetAttribute("Potion")<1 then send(p,"ยาหมด • ปรุงยาได้ที่ร้านค้า") return end
 if h.Health>=h.MaxHealth then send(p,"พลังชีวิตเต็มแล้ว") return end
 if pause(st,"drink",3) then return end
 add(p,"Potion",-1) h.Health=math.min(h.MaxHealth,h.Health+60) send(p,"ใช้ยาฟื้นพลัง")
 elseif action=="Buy" and type(arg)=="string" then shop(p,arg)
 elseif action=="Warp" and type(arg)=="number" and D.zones[arg] then
 if bit32.band(p:GetAttribute("Visited"),flag(arg))==0 then send(p,"เดินทางไปที่นี่ก่อน") return end
 if (st.hurt or 0)>now() then send(p,"รอให้พ้นการต่อสู้ 5 วินาที") return end
 if pause(st,"travel",8) then send(p,"พักการเดินทางอีก "..math.ceil(st.travel-now()).." วิ") return end
 p.Character:PivotTo(CFrame.new(D.zones[arg].gate+V(-6,4,0))) r.AssemblyLinearVelocity=Vector3.zero
 elseif action=="Sprint" and type(arg)=="boolean" then st.sprint=arg speed(p,h)
 elseif action=="Invite" or action=="Leave" or action=="Follow" or action=="Accept" or action=="Decline" then party(p,action,arg) end
end)
local function hit(p,e,dmg)
 local r,h=alive(p) if not r or e.hp<=0 then return end
 states[p].hurt=now()+5 h:TakeDamage(dmg)
 bus:FireAllClients("FX","Hurt",r.Position,p)
end
local elapsed=0
local sky=game:GetService("Lighting") local dawn=sky.ClockTime
while true do
 local dt=math.min(task.wait(.12),.28) elapsed+=dt
 local targets={}
 for p,st in states do
 local r,h=alive(p)
 if not r or not st.ready then continue end
 local pos=r.Position
 if pos.Y < -35 or math.abs(pos.X)>837 or pos.Z>610 or pos.Z< -1080 then
 r.AssemblyLinearVelocity=Vector3.zero
 p.Character:PivotTo(CFrame.new(0,5,33)) send(p,"กลับสู่หมู่บ้านแล้ว") continue
 end
 local k,d=D.region(pos)
 if p:GetAttribute("Region")~=k then p:SetAttribute("Region",k) end
 if d<=(k>5 and 64 or 99) then unlock(p,k) end
 targets[p]=pos
 end
 for _,e in creatures do
 if e.hp<=0 then continue end
 local pos=e.m.Core.Position local boss=e.k==5
 local closest=boss and 48 or 24 local who=nil
 if e.warn then
 if now()>=e.warn then
 for q,v in targets do if q:GetAttribute("Stage")>=5 and (pos-v).Magnitude<18 then hit(q,e,29) end end
 bus:FireAllClients("FX","Blast",pos) e.warn=nil
 end
 continue
 end
 for p,v in targets do
 local d=(v-pos).Magnitude
 if (not boss or p:GetAttribute("Stage")>=5) and d<closest and (v-e.home.Position).Magnitude<(boss and 57 or 35) then who=p closest=d end
 end
 local goal=who and targets[who] or e.home.Position
 local diff=(goal-pos)*V(1,0,1) local reach=boss and 10 or 5.6
 if diff.Magnitude>.24 then
 local s=diff.Unit
 if not who or closest>reach-.7 then pos+=s*math.min(diff.Magnitude,dt*(boss and 10 or 7)) end
 e.m:PivotTo(CFrame.lookAt(pos,pos-s))
 end
 if who and now()>e.next then
 if boss and closest<=18 and now()>(e.special or 0) then
 e.warn=now()+1.6 e.next=now()+2.6 e.special=now()+6
 bus:FireAllClients("FX","Warn",pos)
 elseif closest<=reach then
 hit(who,e,({0,6,10,13,18})[e.k]) e.next=now()+1.42 end
 elseif not who and diff.Magnitude<.3 and e.hp<e.max and elapsed>=1 then
 e.hp=math.min(e.max,e.hp+math.ceil(e.max*.05)) label(e)
 end
 end
 if elapsed>=1 then elapsed=0 sky.ClockTime=(dawn+time()/32)%24 end
end
