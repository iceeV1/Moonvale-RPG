local RS=game:GetService("ReplicatedStorage")
local P=game:GetService("Players")
local D=require(RS:WaitForChild("MoonData"))
local bus=RS:WaitForChild("MoonStrike")
local w=workspace:WaitForChild("Moonvale")
local V=Vector3.new

local function now() return workspace:GetServerTimeNow() end
local A=require(RS:WaitForChild("Adventure"))
local stats=A.defaults
local states,creatures={},{}
local persistent=game.GameId>0 and not game:GetService("RunService"):IsStudio()
local store=persistent and game:GetService("DataStoreService"):GetDataStore("MoonvaleIsles_1")
local function send(p,s) bus:FireClient(p,"Toast",s) end
local function add(p,name,n) p:SetAttribute(name,p:GetAttribute(name)+n) end
local function alive(p)
 local c=p.Character local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r,h end
 return nil,nil
end
local function ready(p) return states[p] and states[p].ready and not states[p].leaving end
local function pause(st,key,sec)
 local t=now() if (st[key] or 0)>t then return true end st[key]=t+sec return false
end
local function updateHealth(p,full)
 local _,h=alive(p)
 if h then
 local mx=A.hp(p:GetAttribute("Level"),p:GetAttribute("Armor"),p:GetAttribute("Class"))
 local delta=mx-h.MaxHealth h.MaxHealth=mx h.Health=full and mx or math.clamp(h.Health+math.max(delta,0),1,mx)
 end
end
local load,save=require(script.Parent.Profiles)(store,A,D.need,send)
local exchange=require(script.Parent.Exchange)(function(p,q)
 local a,b=alive(p),alive(q)
 return ready(p) and ready(q) and a and b and (a.Position-b.Position).Magnitude<=25
end,now,send)
local function speed(p,h)
 h.WalkSpeed=A.speed(states[p].sprint,D.found(p:GetAttribute("Relics")),p:GetAttribute("Riding"))
end

-- Query only fixed scenery; another avatar is never a landing platform.
local ground=RaycastParams.new()
ground.FilterType=Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances={workspace.Terrain}
ground.IgnoreWater=true
local landing=RaycastParams.new()
landing.FilterType=Enum.RaycastFilterType.Include
landing.RespectCanCollide=true
local function travel(p,point,forced)
 local st=states[p]
 local root=alive(p)
 if not st or not root then return end
 local origin=point+V(0,6,0)
 landing.FilterDescendantsInstances={workspace.Terrain,w,workspace.SpawnLocation,workspace:FindFirstChild("MoonVault")}
 local result=workspace:Raycast(origin,V(0,-19,0),landing)
 if not result or result.Position.Y< -8 or math.abs(result.Position.Y-point.Y)>6 then
  if not forced then send(p,"ไม่พบจุดลงที่ปลอดภัย") return end
  point=V(0,0,33)
  p:SetAttribute("InVault",false)
 else point=result.Position end
 local dest=point+V(0,4,0)
 st.move=(st.move or 0)+1
 local id=st.move
 st.moving=true
 task.spawn(function()
  if workspace.StreamingEnabled then pcall(function() p:RequestStreamAroundAsync(dest,4) end) end
  if st.move~=id or not ready(p) or alive(p)~=root then return end
  st.moving=false
  if not forced and (st.hurt or 0)>now() then send(p,"เดินทางไม่ได้ระหว่างต่อสู้") return end
  root.AssemblyLinearVelocity=Vector3.zero
  root.AssemblyAngularVelocity=Vector3.zero
  p.Character:PivotTo(CFrame.new(dest))
 end)
end
local function blade(p,c)
 local hand=c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm")
 if not hand or not c.Parent then return end
 local old=c:FindFirstChild("Starblade") if old then old:Destroy() end
 local m=Instance.new("Model") m.Name="Starblade" m.Parent=c
 local tint=A.rarity[A.tier(p:GetAttribute("Blade"))][2]
 local chest=c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
 local armor=p:GetAttribute("Armor")
 if chest and armor>0 then
  local plate=Instance.new("Part")
  plate.Name="Moonplate" plate.Size=V(chest.Size.X+.1,chest.Size.Y*.68,chest.Size.Z+.12)
  plate.Massless=true plate.CanQuery=false plate.CanTouch=false plate.CanCollide=false
  plate.Material=Enum.Material.Metal plate.Color=Color3.fromHex(A.rarity[A.tier(armor)][2])
  plate.CFrame=chest.CFrame plate.Parent=m
  local weld=Instance.new("WeldConstraint",plate) weld.Part0=chest weld.Part1=plate
 end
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
 for i=1,3 do p:SetAttribute("Seal"..i,0) end
 local scores=Instance.new("Folder",p) scores.Name="leaderstats"
 for _,key in {"Level","Wins"} do
 local n=Instance.new("IntValue",scores) n.Name=key n.Value=p:GetAttribute(key)
 p:GetAttributeChangedSignal(key):Connect(function() n.Value=p:GetAttribute(key) end)
 end
 local function spawn(c)
 st.move=(st.move or 0)+1 st.moving=false
 p:SetAttribute("Riding",false) p:SetAttribute("InVault",false)
 local h=c:WaitForChild("Humanoid",8) if not h then return end
 st.sprint=false h.WalkSpeed=23 c:WaitForChild("HumanoidRootPart",8)
 if not c:FindFirstChild("RightHand") and not c:FindFirstChild("Right Arm") then task.wait(.5) end
 if c~=p.Character then return end
 updateHealth(p,true) blade(p,c)
 end
 p.CharacterAdded:Connect(spawn)
 if p.Character then task.spawn(spawn,p.Character) end
 load(p,st)
 if not states[p] or st.leaving then return end
 A.daily(p,math.floor(os.time()/86400))
 updateHealth(p,true) if p.Character then blade(p,p.Character) end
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
 if type(uid)~="number" or uid%1~=0 or math.abs(uid)>1e14 then return end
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
 if p:GetAttribute("InVault") or q:GetAttribute("InVault") then send(p,"เข้าวิหารผ่านเมนูผจญภัย") return end
 local dest=alive(q)
 if not dest or dest.Position.Y< -14 or dest.Position.Y>200 then return end
 if (st.hurt or 0)>now() then send(p,"รอให้พ้นการต่อสู้ 5 วินาที") return end
 if pause(st,"travel",8) then send(p,"กำลังพักการเดินทาง") return end
 travel(p,dest.Position-V(0,3,0))
 end
end
P.PlayerAdded:Connect(start)
for _,p in P:GetPlayers() do task.spawn(start,p) end
P.PlayerRemoving:Connect(function(p)
 if states[p] then
  leave(p) states[p].leaving=true exchange.cancel(p,"ยกเลิกการแลก • เพื่อนออกแล้ว")
  save(p,states[p])
 end
 states[p]=nil for _,s in states do s.pending[p]=nil end
 for _,e in creatures do e.hits[p]=nil end
end)
if persistent then
 task.spawn(function() while task.wait(100) do for p in states do task.spawn(save,p,states[p]) end end end)
 game:BindToClose(function()
 local waiting=0
 for p,st in states do waiting+=1 task.spawn(function() save(p,st) waiting-=1 end) end
 local untilTime=time()+24 repeat task.wait(.15) until waiting==0 or time()>untilTime
 end)
end
local function flag(k) return bit32.lshift(1,k-1) end
local function unlock(p,k)
 if bit32.band(p:GetAttribute("Visited"),flag(k))==0 then
 add(p,"Visited",flag(k)) send(p,"เปิดเส้นทาง • "..D.zones[k].name)
 end
end
local function mission(p)
 local result=A.mission(p)
 if result=="start" then send(p,"เลือกเขตล่าได้เลย • เปิดแผนที่เพื่อตั้งจุดหมาย")
 elseif result=="finish" then send(p,"พิชิตมูนเวล!   +150 ทอง")
 else bus:FireClient(p,"Open","Quest") end
 updateHealth(p,true)
end
for _,obj in w.Interactions:GetChildren() do
 local key=obj:GetAttribute("Key")
 obj.ProximityPrompt.Triggered:Connect(function(p)
 local r=alive(p) local st=states[p]
 if not r or not ready(p) or st.moving or (obj.Position-r.Position).Magnitude>14 or pause(st,"interact",.38) then return end
 if key=="Relic" then
 local index=obj:GetAttribute("Index")-5
 local amount=A.relic(p,index,D.found)
 if amount==0 then updateHealth(p,true) send(p,"ศิลาฟื้นพลังให้คุณแล้ว") return end
 local _,hum=alive(p) speed(p,hum)
 send(p,"ศิลา "..D.found(p:GetAttribute("Relics")).."/5  •  วิ่งเร็วขึ้น  +2   •   +"..amount.." ทอง")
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
 if k=="Armor" then updateHealth(p,false) end
 if k=="Armor" or k=="Blade" then blade(p,p.Character) end
 send(p,t[2]) return
 end end
end
local function reward(p,e)
 local k=e.k
 A.daily(p,math.floor(os.time()/86400),"kill")
 if p:GetAttribute("Guild")~=0 then add(p,"Glory",k==5 and 10 or 1) end
 if k<5 then add(p,"Seal"..(k-1),1) end
 local gp=({0,8,14,20,80})[k] local xp=({0,25,35,45,120})[k]
 add(p,"Gold",gp) add(p,"XP",xp)
 if k>=3 then add(p,"Ore",1) else add(p,"Herb",1) end
 local lv=p:GetAttribute("Level")
 local xpTotal=p:GetAttribute("XP")
 if xpTotal>=60 then p:SetAttribute("XP",xpTotal%60) add(p,"Level",math.floor(xpTotal/60)) end
 if lv~=p:GetAttribute("Level") then updateHealth(p,true) end
 local msg="+"..gp.." ทอง   +"..xp.." XP"..(k>=3 and "   +1 แร่" or "   +1 สมุนไพร")
 if e.kind=="world" then
  add(p,"Giants",1) add(p,"Gold",100) msg="ราชันคลื่นล้มแล้ว • +180 ทอง  +120 XP"
 elseif e.kind=="vault" then
  if k==5 then add(p,"Clears",1) add(p,"Ore",4) msg="ผ่านวิหาร • +80 ทอง  +5 แร่  +120 XP" end
 else
  local nextStage=A.hunt(p,k,D.need)
  if nextStage==6 then msg="กำจัดราชาเงาแล้ว • กลับไปหาอาเรีย"
  elseif nextStage==5 then msg="ผนึกสลายแล้ว • ท้าราชาเงาที่วิหารคราส"
  elseif nextStage then
   local n=p:GetAttribute("Hunt"..k)
   msg=n==D.need[k] and D.zones[k].name.." สำเร็จ!  เลือกจุดหมายใหม่ได้เลย" or D.monsters[k].."  "..n.."/"..D.need[k].."   •   "..msg
  end
 end
 send(p,msg)
end
local function label(e)
 e.m.Core.Tag.Title.Text=e.title.."   "..e.hp.." / "..e.max
end
local function register(m,kind,health,title)
 local k=m:GetAttribute("Region")
 local mx=health or ({0,52,90,128,680})[k]
 local e={m=m,k=k,hp=mx,max=mx,home=m:GetPivot(),hits={},next=0,kind=kind,title=title or D.monsters[k]}
 table.insert(creatures,e) label(e)
 return e
end
for _,m in w.Enemies:GetChildren() do register(m) end
local encounters=require(script.Parent.Encounters)(w,states,register,travel,send,now,D.bayBoss)
local function eligible(p,e)
 if e.kind=="vault" then return p:GetAttribute("InVault") end
 if p:GetAttribute("InVault") then return false end
 return e.kind=="world" or e.k~=5 or p:GetAttribute("Stage")==5
end
local function down(e,pos)
 local list={}
 for hitter,t in e.hits do
 if now()-t<=18 and ready(hitter) then
 for _,q in members(hitter) do
 local r=alive(q) if r and eligible(q,e) and (r.Position-pos).Magnitude<80 then list[q]=true end
 end end end
 e.hits={} e.warn=nil e.m.Parent=game.ServerStorage
 for p in list do reward(p,e) end
 if e.kind=="vault" then return end
 local delay=e.kind=="world" and 180 or e.k==5 and 30 or 16
 if e.kind=="world" then w:SetAttribute("GiantAt",now()+delay) end
 task.delay(delay,function()
 if e.kind=="world" then w:SetAttribute("GiantAt",0) end
 e.hp=e.max e.m:PivotTo(e.home) label(e) e.m.Parent=w.Enemies
 end)
end
local function use(p,action,r)
 local st=states[p]
 local nova=action=="Nova"
 if pause(st,action,nova and 5 or .43) then return end
 local pos=r.Position local radius=nova and 17 or 11
 local dmg=A.damage(p:GetAttribute("Level"),p:GetAttribute("Blade"),p:GetAttribute("Class"))*(nova and 3 or 1)
 bus:FireAllClients("FX",action,pos,p)
 if nova then
 for _,q in members(p) do
 local a,b=alive(q)
 if a and (a.Position-pos).Magnitude<=26 then b.Health=math.min(b.Health+A.heal(p:GetAttribute("Class"),p:GetAttribute("Pet")),b.MaxHealth) end
 end end
 for _,e in creatures do
 if e.hp<=0 then continue end
 local v=e.m.Core.Position
 if (pos-v).Magnitude<=radius+(e.k==5 and 3 or 0) then
 if not eligible(p,e) then send(p,"ทำภารกิจล่าให้ครบในรอบนี้ก่อนท้าราชาเงา") continue end
 st.hurt=now()+5 e.hits[p]=now()
 e.hp=math.max(0,e.hp-dmg) label(e)
 bus:FireAllClients("Hit",e.m,v,dmg)
 if e.hp==0 then down(e,v) end
 end end
end
bus.OnServerEvent:Connect(function(p,action,arg)
 if not ready(p) or type(action)~="string" then return end
 local st=states[p] local r,h=alive(p)
 if not r or st.moving then return end
 if action=="Slash" or action=="Nova" then use(p,action,r) return end
 if pause(st,"input",.16) then return end
 if action=="Offer" and type(arg)=="table" then
  local id=tonumber(arg[1])
  if type(arg[1])=="number" and id and id%1==0 and math.abs(id)<1e14 and not pause(st,"offer",3) then
   exchange.offer(p,P:GetPlayerByUserId(id),arg[2],arg[3])
  end
 elseif action=="Confirm" or action=="Cancel" then exchange.answer(p,arg,action=="Confirm")
 elseif action=="Redeem" then exchange.redeem(p)
 elseif action=="Daily" then
  if A.daily(p,math.floor(os.time()/86400),"claim") then send(p,"รางวัลประจำวัน • +60 ทอง  +2 ยา")
  else send(p,"ล่าศัตรู 5 ตัว • รับได้วันละครั้ง") end
 elseif action=="Guild" and type(arg)=="number" and A.guilds[arg] then
  if p:GetAttribute("Guild")==arg then return end
  if p:GetAttribute("Guild")~=0 then send(p,"ออกจากกิลด์เดิมก่อน") return end
  p:SetAttribute("Guild",arg) send(p,"เข้ากิลด์"..A.guilds[arg].."แล้ว")
 elseif action=="LeaveGuild" then
  p:SetAttribute("Guild",0) p:SetAttribute("Glory",0)
 elseif action=="Pet" then p:SetAttribute("Pet",1-p:GetAttribute("Pet"))
 elseif action=="Class" or action=="Ride" or action=="Vault" then
  if (st.hurt or 0)>now() then send(p,"รอให้พ้นการต่อสู้ 5 วินาที") return end
  if action=="Class" and type(arg)=="number" and A.classes[arg] and p:GetAttribute("Class")~=arg then
   if pause(st,"class",10) then send(p,"เปลี่ยนอาชีพได้ทุก 10 วินาที") return end
   local previous=h.Health
   p:SetAttribute("Class",arg) updateHealth(p,false)
   h.Health=math.min(previous,h.MaxHealth)
   send(p,"อาชีพ • "..A.classes[arg][1])
  elseif action=="Ride" then
   if D.found(p:GetAttribute("Relics"))<2 then send(p,"สำรวจศิลาทอง 2 แห่งก่อน") return end
   p:SetAttribute("Riding",not p:GetAttribute("Riding")) speed(p,h)
  elseif action=="Vault" and not pause(st,"vault",2) then encounters.enter(p) end
 elseif action=="Drink" then
 if p:GetAttribute("Potion")<1 then send(p,"ยาหมด • ปรุงยาได้ที่ร้านค้า") return end
 if h.Health>=h.MaxHealth then send(p,"พลังชีวิตเต็มแล้ว") return end
 if pause(st,"drink",3) then return end
 add(p,"Potion",-1) h.Health=math.min(h.MaxHealth,h.Health+60) send(p,"ใช้ยาฟื้นพลัง")
 elseif action=="Buy" and type(arg)=="string" then shop(p,arg)
 elseif action=="Warp" and type(arg)=="number" and D.zones[arg] then
 if bit32.band(p:GetAttribute("Visited"),flag(arg))==0 then send(p,"เดินทางไปที่นี่ก่อน") return end
 if (st.hurt or 0)>now() then send(p,"รอให้พ้นการต่อสู้ 5 วินาที") return end
 if pause(st,"travel",8) then send(p,"พักการเดินทางอีก "..math.ceil(st.travel-now()).." วิ") return end
 local inVault=p:GetAttribute("InVault")
 if inVault then p:SetAttribute("InVault",false) end
 travel(p,D.zones[arg].gate+V(-6,0,0),inVault)
 elseif action=="Sprint" and type(arg)=="boolean" then st.sprint=arg p:SetAttribute("Riding",false) speed(p,h)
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
 if elapsed>=1 then
  exchange.tick() encounters.tick()
  for i=#creatures,1,-1 do if creatures[i].retired then table.remove(creatures,i) end end
 end
 local targets={}
 for p,st in states do
 local r=alive(p)
 if not r or not ready(p) then continue end
 if elapsed>=1 then A.daily(p,math.floor(os.time()/86400)) end
 if st.moving then continue end
 local pos=r.Position
 if p:GetAttribute("InVault") then
  if pos.Y<340 or math.abs(pos.X)>53 or math.abs(pos.Z)>53 then encounters.exit(p) else targets[p]=pos end
  continue
 end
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
 local closest=e.kind=="vault" and 145 or boss and 48 or 24 local who=nil
 if e.warn then
 if now()>=e.warn then
 for q,v in targets do if eligible(q,e) and (pos-v).Magnitude<18 then hit(q,e,29) end end
 bus:FireAllClients("FX","Blast",pos) e.warn=nil
 end
 continue
 end
 for p,v in targets do
 local d=(v-pos).Magnitude
 if eligible(p,e) and d<closest and (v-e.home.Position).Magnitude<(e.kind=="vault" and 145 or boss and 57 or 35) then who=p closest=d end
 end
 local goal=who and targets[who] or e.home.Position
 local diff=(goal-pos)*V(1,0,1) local reach=boss and 10 or 5.6
 if diff.Magnitude>.24 then
 local s=diff.Unit
 if not who or closest>reach-.7 then pos+=s*math.min(diff.Magnitude,dt*(boss and 10 or 7)) end
 if e.kind~="vault" then
  local floor=workspace:Raycast(V(pos.X,125,pos.Z),V(0,-135,0),ground)
  if floor then pos=V(pos.X,floor.Position.Y+({0,2.15,3.4,3.8,7})[e.k],pos.Z) else pos=e.home.Position end
 end
 e.m:PivotTo(CFrame.lookAt(pos,pos-s))
 end
 if who and now()>e.next then
 if boss and closest<=18 and now()>(e.special or 0) then
 e.warn=now()+1.6 e.next=now()+2.6 e.special=now()+6
 bus:FireAllClients("FX","Warn",pos)
 elseif closest<=reach then
 hit(who,e,({0,6,10,13,18})[e.k]) e.next=now()+1.42 end
 elseif not who and e.kind~="vault" and diff.Magnitude<.3 and e.hp<e.max and elapsed>=1 then
 e.hp=math.min(e.max,e.hp+math.ceil(e.max*.05)) label(e)
 end
 end
 if elapsed>=1 then elapsed=0 sky.ClockTime=(dawn+time()/32)%24 end
end
