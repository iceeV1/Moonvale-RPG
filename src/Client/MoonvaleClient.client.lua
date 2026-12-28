local P=game:GetService("Players")
local p=P.LocalPlayer
local UIS=game:GetService("UserInputService")
local RS=game:GetService("ReplicatedStorage")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local D=require(RS:WaitForChild("MoonData"))
local A=require(RS:WaitForChild("Adventure"))
local companions=require(script.Parent:WaitForChild("Companions"))(P)
local ev=RS:WaitForChild("MoonStrike")
local gui=Instance.new("ScreenGui") gui.Name="MoonvaleHUD" gui.ResetOnSpawn=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.DisplayOrder=4 gui.Parent=p:WaitForChild("PlayerGui")
local C=Color3.fromHex local U=UDim2.fromScale local O=UDim2.fromOffset local V=Vector3.new
local gold,teal,ink,cream,light,red="FFD48B","6FE3CA","101B2D","FFF2DA","BDCFE0","FF897D"
local function create(t,parent,props)
 local x=Instance.new(t)
 for k,v in props do x[k]=v end x.Parent=parent return x
end
local function corner(f,r) local old=f:FindFirstChildOfClass("UICorner") if old then old.CornerRadius=UDim.new(0,r) return end create("UICorner",f,{CornerRadius=UDim.new(0,r)}) end
local function line(f,c,t,alpha)
 return create("UIStroke",f,{Thickness=t or 1,Color=C(c),Transparency=alpha or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function frame(f,x,y,w,h,c,r,a)
 local b=create("Frame",f,{Position=O(x,y),Size=O(w,h),BorderSizePixel=0,BackgroundColor3=C(c or ink),BackgroundTransparency=a or 0})
 if r then corner(b,r) end return b
end
local function txt(f,s,x,y,w,h,size,c,align)
 local b=create("TextLabel",f,{Position=O(x,y),Size=O(w,h),BackgroundTransparency=1,Text=s,TextColor3=C(c or cream),TextSize=size,Font=Enum.Font.GothamBold,TextXAlignment=align or Enum.TextXAlignment.Left})
 return b
end
local mid=Enum.TextXAlignment.Center
local function center(f,s,x,y,w,h,size,c) return txt(f,s,x,y,w,h,size,c,mid) end
local function btn(f,s,x,y,w,h,col,cb,size,fg)
 local b=create("TextButton",f,{Text=s,Font=Enum.Font.GothamBold,TextSize=size or 16,TextColor3=C(fg or cream),BackgroundColor3=C(col),BorderSizePixel=0,Position=O(x,y),Size=O(w,h),AutoButtonColor=true})
 corner(b,10) b.Activated:Connect(cb)
 return b
end
local function panel(f,x,y,w,h)
 local a=frame(f,x,y,w,h,ink,16,.045)
 line(a,"44566C",1.5)
 create("UIGradient",a,{Rotation=48,Color=ColorSequence.new(C("FFFFFF"),C("B1C4D4"))})
 return a
end
local function place(f,ax,ay,x,y)
 f.AnchorPoint=Vector2.new(ax,ay) f.Position=UDim2.new(ax,x,ay,y)
end
local function scale(f)
 return create("UIScale",f,{Scale=1})
end
local function tween(x,t,d) Tween:Create(x,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),d):Play() end
local function val(name,fallback) return p:GetAttribute(name) or fallback or 0 end
local function body(q)
 local ch=q.Character return ch and ch:FindFirstChild("HumanoidRootPart"),ch and ch:FindFirstChildOfClass("Humanoid")
end
local function same(q) return val("TeamId")~=0 and q:GetAttribute("TeamId")==val("TeamId") end
local function say(text)
 local old=gui:FindFirstChild("Notice") if old then old:Destroy() end
 local a=panel(gui,0,0,418,42) a.Name="Notice" a.ZIndex=18 place(a,.5,0,0,12)
 local s=scale(a) s.Scale=math.min(1,gui.AbsoluteSize.X/540)
 center(a,text,6,0,406,42,17,gold)
 Debris:AddItem(a,2.6)
end
local previous={}
local function hitbar(f,x,y,w,h,col)
 local bg=frame(f,x,y,w,h,"304154",6)
 local fill=frame(bg,0,0,w,h,col,6)
 return function(a) tween(fill,.17,{Size=U(math.clamp(a,0,1),1)}) end
end
local current=nil
local target=nil
local bossPin=false
local bay=D.bayBoss
local world=workspace:WaitForChild("Moonvale")
local open,render,close,refresh
local status=panel(gui,0,0,273,94) status.Name="Hero" place(status,0,0,14,12)
local hudScale=scale(status)
local badge=frame(status,14,17,56,56,"244052",28) line(badge,gold,2)
center(badge,"LV",0,4,56,18,12,gold)
local lv=center(badge,"1",0,18,56,33,25)
local hpbar=hitbar(status,85,42,172,10,"EF736C")
local xpbar=hitbar(status,85,70,172,6,"5ED4C2")
local title=txt(status,"",85,8,170,28,17,cream)
local hp=txt(status,"",85,52,174,17,12,light)
local cash=txt(status,"",87,8,170,28,15,gold,Enum.TextXAlignment.Right)
local quest=panel(status,0,103,273,90)
local goalTitle=txt(quest,"",15,8,243,23,14,gold)
local goalBody=txt(quest,"",15,31,245,27,17,cream)
local direction=txt(quest,"",38,58,222,22,14,teal)
local arrow=center(quest,"▲",12,58,22,22,15,teal)
local qbtn=btn(quest,"",0,0,273,90,ink,function() open("Quest") end) qbtn.BackgroundTransparency=1
local teamPanel=frame(status,0,201,273,100,ink,nil,1)
local dock=panel(gui,0,0,442,74) dock.Name="Navigation" place(dock,.5,1,0,-14)
local navScale=scale(dock)
local action=frame(gui,0,0,204,154,ink,nil,1) action.Name="Combat" place(action,1,1,-17,-13)
local actScale=scale(action)
local cooldown={}
local sprint=false
local function skill(key,cd)
 if current or os.clock()<(cooldown[key] or 0) then return end
 cooldown[key]=os.clock()+cd ev:FireServer(key)
end
local function roundBtn(text,x,y,d,color,edge,cb)
 local b=btn(action,text,x,y,d,d,color,cb,d>70 and 19 or 15) corner(b,d) line(b,edge,2) return b
end
local slash=roundBtn("โจมตี",113,63,86,"1B6565",teal,function() skill("Slash",.46) end)
local nova=roundBtn("ดารา",34,80,64,"624881","DAAEFF",function() skill("Nova",5.1) end)
local heal=roundBtn("ยา",76,8,56,"793E49","FFAA97",function() skill("Drink",3) end)
local function runFast()
 if p:GetAttribute("Riding") then sprint=false else sprint=not sprint end ev:FireServer("Sprint",sprint)
end
local run=roundBtn("วิ่ง",144,0,52,"26374E","B8C9DF",runFast)
if not UIS.TouchEnabled then
 for b,key in {[slash]="F",[nova]="Q",[heal]="H",[run]="Shift"} do
 local s=center(b,key,0,0,b.Size.X.Offset,17,11,cream) s.Position=UDim2.new(0,0,1,-20) end end
local tabs={{"Bag","กระเป๋า","B"},{"Quest","ภารกิจ","J"},{"Map","แผนที่","M"},{"Shop","ร้านค้า","K"},{"Party","ปาร์ตี้","P"},{"Adventure","ผจญภัย","G"}}
local function icon(f,i)
 local x=frame(f,21,5,26,24,ink,nil,1)
 local c=i==3 and teal or gold
 local function mark(a,b,w,h,r,rot)
 local el=frame(x,a,b,w,h,c,r) el.Rotation=rot or 0 return el
 end
 if i==1 then
 local b=mark(8,1,10,8,3) b.BackgroundTransparency=1 line(b,c,2)
 mark(3,6,20,16,5) frame(x,6,13,14,2,ink,2)
 elseif i==2 then
 mark(4,2,18,21,3) for j=1,3 do frame(x,7,3+j*4,j==3 and 6 or 12,2,ink,2) end
 elseif i==3 then
 local ring=mark(2,1,22,22,12) ring.BackgroundTransparency=1 line(ring,c,2)
 mark(10,4,6,16,3,38)
 elseif i==4 then
 mark(4,10,18,12,2) frame(x,10,14,6,8,ink,1)
 for j=0,3 do mark(2+j*6,3,5,8,2) end
 elseif i==6 then
 mark(5,4,16,16,2,45)
 frame(x,9,8,8,8,ink,2).Rotation=45
 else
 for j=-1,1 do local y=math.abs(j)*3 mark(10+j*8,1+y,7,7,7) mark(8+j*8,10+y,11,9,5) end end
end
for i,t in tabs do
 local b=btn(dock,"",7+(i-1)*72,6,68,62,"21344A",function() open(t[1]) end)
 icon(b,i)
 center(b,t[2],0,31,68,24,15)
end
local shade=frame(gui,0,0,0,0,"050D19",nil,.38) shade.ZIndex=10 shade.Size=U(1,1) shade.Visible=false shade.Active=true
local window=panel(shade,0,0,622,438) place(window,.5,.5,0,0)
local windowScale=scale(window)
local name=txt(window,"",23,11,315,41,26)
local purse=txt(window,"",242,12,300,39,16,gold,Enum.TextXAlignment.Right)
btn(window,"×",562,12,40,37,"34465C",function() close() end,28)
frame(window,21,61,580,1,"36485F")
local content=frame(window,21,73,580,346,ink,nil,1)
local function resize()
 local x,y=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
 local small=y<540 or x<820
 local k=math.clamp(math.min(x/970,y/695),.66,1.15)
 hudScale.Scale=math.min(k,x/530)
 actScale.Scale=math.min(k,x/530)
 navScale.Scale=math.min(k,x/720)
 teamPanel.Visible=not small
 quest.Visible=true
 if small and y>0 then hudScale.Scale=math.min(hudScale.Scale,y/490) end
 windowScale.Scale=math.max(.1,math.min((x-24)/622,(y-18)/438,1.13))
 place(action,1,1,-(UIS.TouchEnabled and math.min(84,x*.18) or 16),UIS.TouchEnabled and math.max(65,79*navScale.Scale+12)*-1 or (small and -64 or -14))
 place(dock,.5,1,0,small and -5 or -14)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize) resize()
local function strip(y,h,col)
 return frame(content,0,y,580,h,col or "20334A",11)
end
local function inventory()
 local l,b,a=val("Level",1),val("Blade",1),val("Armor")
 local sword,armor=A.rarity[A.tier(b)],A.rarity[A.tier(a)]
 local data={{"ดาบ • "..sword[1],"+"..b,"โจมตี "..A.damage(l,b,val("Class")),sword[2]},{"เกราะ • "..armor[1],"+"..a,"ชีวิต "..A.hp(l,a,val("Class")),armor[2]},{"ชัยชนะ",val("Wins"),"จบภารกิจ","D1B0FF"}}
 for i,v in data do
 local box=frame(content,(i-1)*196,0,187,112,"20344A",12)
 txt(box,v[1],14,8,159,23,16,light) txt(box,tostring(v[2]),14,31,155,45,30,v[4]) txt(box,v[3],14,77,159,24,16)
 end
 for i,v in {{"ยาฟื้นพลัง","Potion","ฟื้น 60 HP"},{"สมุนไพร","Herb","ใช้ปรุงยา"},{"แร่ดาว","Ore","ใช้ตีดาบและเสริมเกราะ"}} do
 local b1=strip(122+(i-1)*52,46)
 txt(b1,v[1],16,0,148,46,17) txt(b1,"×"..val(v[2]),155,0,77,46,17,teal)
 txt(b1,v[3],236,0,223,46,15,light)
 if i==1 then btn(b1,"ใช้ยา",468,5,105,36,"783F4B",function() ev:FireServer("Drink") end) end
 end
 btn(content,"ร้านค้าและการคราฟต์",0,290,274,50,"23726F",function() open("Shop") end)
 btn(content,"กลับหมู่บ้าน",283,290,297,50,"354B63",function() ev:FireServer("Warp",1) close() end)
end
local function quests()
 local stage=val("Stage",1)
 local banner=strip(0,108,"214650")
 txt(banner,D.quests[stage],17,9,540,30,22,gold)
 local help=txt(banner,D.hints[stage],17,39,545,61,17) help.TextWrapped=true
 for i=2,5 do
 local row=strip(118+(i-2)*44,39)
 txt(row,"0"..(i-1).."    "..D.zones[i].name,14,0,211,39,16,D.zones[i].c)
 txt(row,D.monsters[i],244,0,148,39,16)
 local count=i==5 and (stage>=6 and 1 or 0) or val("Hunt"..i)
 txt(row,count>=D.need[i] and "สำเร็จ" or (i==5 and stage<5) and "ยังมีผนึก" or count.." / "..D.need[i],387,0,173,39,16,count>=D.need[i] and teal or light,Enum.TextXAlignment.Right)
 end
 txt(content,"รางวัลจบภารกิจ   +150 ทอง",3,292,340,45,17,gold)
 btn(content,"ดูแผนที่",375,292,205,45,"286C70",function() open("Map") end)
end
local mapDot
local function atlas()
 local sea=frame(content,0,0,302,343,"16384A",12)
 local function xy(v) return 151+v.X*.184,190+v.Z*.184 end
 local function land(x,z,w,h,c)
 local a,b=xy(V(x,0,z)) local f=frame(sea,a-w/2,b-h/2,w,h,c,66)
 return f
 end
 land(0,-201,270,284,"395E55")
 land(-420,-412,113,166,"496578")
 land(414,-390,111,166,"865F4B")
 land(0,-735,115,106,"564565")
 land(0,-368,112,103,"38674B")
 for _,x in {-210,210} do
 land(x,-193,33,28,"1F475C")
 land(x,191,35,23,"1F475C")
 end
 D.route(function(a,b)
 local x,y=xy(a) local u,v=xy(b)
 local l=math.sqrt((u-x)^2+(v-y)^2)
 local line1=frame(sea,(u+x-l)/2,(y+v)/2-1,l,2,"DFD3A9",1,.35)
 line1.Rotation=math.deg(math.atan2(v-y,u-x))
 end)
 local scroll=create("ScrollingFrame",content,{Position=O(312,0),Size=O(268,304),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,CanvasSize=O(0,514)})
 local function track(i)
 bossPin=false target=target~=i and i or nil
 close() refresh() say(target and "นำทางไป "..D.zones[i].name or "ยกเลิกจุดหมายแล้ว")
 end
 for i,z in D.zones do
 local x,y=xy(z.p) local seen=bit32.band(val("Visited"),2^(i-1))~=0
 local found=i>5 and bit32.band(val("Relics"),2^(i-6))~=0
 local b=btn(sea,tostring(i),x-15,y-15,30,30,z.c,function() track(i) end,15,ink) corner(b,15)
 line(b,target==i and gold or ink,target==i and 3 or 1.5)
 local row=frame(scroll,0,(i-1)*51,258,47,target==i and "2E5756" or "22364D",9)
 local pin=btn(row,i.."  "..z.name,0,0,178,47,"22364D",function() track(i) end,15,z.c)
 pin.BackgroundTransparency=1 pin.Text="" txt(pin,i.."  "..z.name,9,0,168,25,15,z.c)
 local desc=z.sub
 if i>5 then desc=found and "★ สำรวจแล้ว • ฟื้นพลัง" or "☆ ศิลานักสำรวจ"
 elseif i>1 and i<5 then desc=D.monsters[i].."   "..val("Hunt"..i).." / "..D.need[i] end
 txt(pin,desc,9,22,166,22,13,light)
 btn(row,seen and "วาร์ป" or "นำทาง",180,5,71,37,seen and "24736F" or "3F5673",function()
 if seen then ev:FireServer("Warp",i) close() else track(i) end end,14)
 end
 local bx,by=xy(bay)
 local star=btn(sea,"★",bx+7,by-5,22,22,"6C4258",function()
  target=nil bossPin=not bossPin close() refresh()
 end,15,gold)
 corner(star,11)
 center(sea,"แตะเลขเพื่อปักหมุด  •  แตะซ้ำเพื่อลบ",0,288,302,25,14,cream)
 center(sea,"จุดขาวคือตัวคุณ   •   ★ บอสโลก",0,313,302,22,13,light)
 mapDot=frame(sea,0,0,9,9,"FFFFFF",6) line(mapDot,ink,1.5)
 center(content,"ศิลานักสำรวจ  "..D.found(val("Relics")).." / 5     •     วิ่ง +"..2*D.found(val("Relics")),307,307,267,36,15,gold)
end

local function shop()
 for i,t in D.recipes do
 local cost={}
 if t[3]>0 then table.insert(cost,t[3].." ทอง") end
 if t[4]>0 then table.insert(cost,t[4].." สมุนไพร") end
 if t[5]>0 then table.insert(cost,t[5].." แร่") end
 local enough=val("Gold")>=t[3] and val("Herb")>=t[4] and val("Ore")>=t[5]
 local row=strip((i-1)*57,51)
 txt(row,t[2],14,0,222,51,17)
 txt(row,table.concat(cost," + "),235,0,202,51,16,enough and gold or red)
 btn(row,({"ซื้อ","ปรุง","อัปเกรด","อัปเกรด","ขาย","ซื้อ"})[i],455,6,116,39,enough and "26746C" or "48526B",function() ev:FireServer("Buy",t[1]) end)
 end
end
local invites={}
local function inviteFriends()
 if game.GameId==0 then say("ต้องเผยแพร่เกมก่อนจึงจะชวนเพื่อนผ่าน Roblox ได้") return end
 local social=game:GetService("SocialService")
 local success,can=pcall(function() return social:CanSendGameInviteAsync(p) end)
 if success and can then
 local ok=pcall(function() social:PromptGameInvite(p) end)
 if not ok then say("เปิดคำเชิญไม่ได้ ลองใช้เมนู Roblox") end
 else say("ยังส่งคำเชิญ Roblox ไม่ได้ในตอนนี้") end
end
local function party()
 local list=P:GetPlayers()
 table.sort(list,function(a,b) return a.Name<b.Name end)
 local n=1 for _,q in list do if q~=p and same(q) then n+=1 end end
 txt(content,"สมาชิก "..n.." / 4    •    แชร์รางวัลในระยะ 80 สตัด",3,0,430,30,17,teal)
 if n>1 then btn(content,"ออกจากทีม",451,0,128,34,"8F4953",function() ev:FireServer("Leave") end) end
 local scroll=create("ScrollingFrame",content,{Position=O(0,44),Size=O(580,226),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,CanvasSize=O(0,0)})
 local y=0
 for _,q in list do if q~=p then
 local mate=same(q) local invite=invites[q.UserId]
 local b=frame(scroll,0,y,570,64,"21334A",10)
 local t=txt(b,q.DisplayName.."  @"..q.Name,14,3,338,30,17,cream) t.TextTruncate=Enum.TextTruncate.AtEnd
 txt(b,invite and "ส่งคำเชิญถึงคุณ" or ("Lv."..(q:GetAttribute("Level") or 1).."    •    "..D.zones[q:GetAttribute("Region") or 1].name),14,31,335,25,15,invite and gold or light)
 if invite then
 local function answer(yes)
 invites[q.UserId]=nil ev:FireServer(yes and "Accept" or "Decline",q.UserId) render()
 end
 btn(b,"ตอบรับ",356,11,96,42,"247367",function() answer(true) end)
 btn(b,"ปฏิเสธ",459,11,100,42,"894653",function() answer(false) end)
 elseif mate then btn(b,"วาร์ปไปหา",391,11,166,42,"265F6C",function() ev:FireServer("Follow",q.UserId) close() end)
 else btn(b,"ชวนเข้าทีม",391,11,166,42,"366178",function() ev:FireServer("Invite",q.UserId) end) end
 y+=71
 end end
 scroll.CanvasSize=O(0,y)
 if y==0 then
 center(scroll,"ตอนนี้มีคุณคนเดียวในเซิร์ฟเวอร์",0,54,572,40,21)
 center(scroll,"เมื่อเพื่อนเข้ามา รายชื่อจะปรากฏที่นี่",0,98,572,36,16,light) end
 btn(content,"ชวนเพื่อนผ่าน Roblox",0,289,277,51,"276E6C",inviteFriends)
 center(content,"สกิล Q ฟื้นพลังเพื่อนใกล้ตัว +"..A.heal(val("Class"),val("Pet")),287,289,293,51,16,light)
end
local views={Bag=inventory,Shop=shop,Quest=quests,Map=atlas,Party=party}
local updateAdventure
views.Adventure,updateAdventure=require(script.Parent:WaitForChild("AdventureMenu"))({
 rules=A,data=D,val=val,txt=txt,btn=btn,strip=strip,root=content,
 render=function() render() end,close=function() close() end,open=function(key) open(key) end,
 fire=function(...) ev:FireServer(...) end,
 track=function() target=nil bossPin=true close() refresh() end,
})
close=function() current=nil shade.Visible=false end
render=function()
 if not current then return end
 local sc=content:FindFirstChildOfClass("ScrollingFrame") local y=sc and sc.CanvasPosition
 content:ClearAllChildren() mapDot=nil
 purse.Text=val("Gold").." ทอง    "..val("Herb").." สมุนไพร    "..val("Ore").." แร่"
 for _,t in tabs do if current==t[1] then name.Text=t[2] end end
 views[current]()
 local ns=content:FindFirstChildOfClass("ScrollingFrame") if ns and y then ns.CanvasPosition=y end
end
open=function(key)
 if current==key then close() return end
 if not views[key] then return end
 current=key shade.Visible=true render()
 window.Position=UDim2.new(.5,0,.5,13) tween(window,.15,{Position=U(.5,.5)})
end
local function updateTeam()
 teamPanel:ClearAllChildren() local i=0
 for _,q in P:GetPlayers() do if q~=p and same(q) then
 local t=frame(teamPanel,0,36*i,245,32,ink,9,.14) i+=1
 local a=txt(t,q.DisplayName,9,0,130,32,15,teal) a.TextTruncate=Enum.TextTruncate.AtEnd
 txt(t,D.zones[q:GetAttribute("Region") or 1].name,125,0,110,32,13,cream,Enum.TextXAlignment.Right)
 end end
end
local function watch(q)
 if q==p then return end
 q.AttributeChanged:Connect(function(k)
 if current=="Adventure" and (k=="Guild" or k=="Glory" or k:sub(1,4)=="Seal") then render() end
 if k=="TeamId" or k=="Region" or k=="Level" then updateTeam() if current=="Party" then render() end end end)
 if current=="Party" or current=="Adventure" then render() end updateTeam()
end
P.PlayerAdded:Connect(watch) P.PlayerRemoving:Connect(function(q) invites[q.UserId]=nil task.delay(.2,function() updateTeam() if current=="Party" or current=="Adventure" then render() end end) end)
for _,q in P:GetPlayers() do watch(q) end
local pending=false
refresh=function()
 pending=false
 local stage=val("Stage",1)
 lv.Text=tostring(val("Level",1))
 local nick=p.DisplayName title.Text=utf8.len(nick)>8 and string.sub(nick,1,utf8.offset(nick,8)-1).."…" or nick
 cash.Text=val("Gold").." ทอง"
 xpbar(val("XP")/60)
 goalTitle.Text="ภารกิจ  /  "..D.zones[val("Region",1)].name
 local focus=target or stage
 if stage>1 and stage<5 and not target then
 local k=val("Region",1)
 if k>=2 and k<=4 and val("Hunt"..k)<D.need[k] then focus=k end
 end
 goalBody.Text=target and ("ไปยัง "..D.zones[target].name) or D.quests[focus]..((focus>1 and focus<5) and "   "..val("Hunt"..focus).."/"..D.need[focus] or "")
 if target and focus>=2 and focus<=4 then goalBody.Text..="   "..val("Hunt"..focus).."/"..D.need[focus] end
 if bossPin then goalBody.Text="ราชันคลื่น • อ่าวแสงดาว" end
 if val("InVault")==true then
  goalTitle.Text="ดันเจี้ยน  /  วิหารดารา"
  local wave=world:GetAttribute("Wave") or 0
  goalBody.Text=wave==4 and "พิชิตวิหารแล้ว" or "กำจัดศัตรู • ระลอก "..wave.."/3"
 end
 updateTeam() render()
end
world:GetAttributeChangedSignal("Wave"):Connect(refresh)
p.AttributeChanged:Connect(function(key)
 if key=="Offline" then say("เชื่อมต่อที่บันทึกไม่ได้ • เล่นรอบนี้แบบชั่วคราว") end
 if not pending then pending=true task.defer(refresh) end
end)
refresh()
if p:GetAttribute("Offline") then say("เข้าเซฟไม่ได้ • รอบนี้เล่นแบบชั่วคราว") end
local function effect(pos,r,c,duration,warning)
 local a=Instance.new("Part") a.Shape=Enum.PartType.Cylinder a.Anchored=true a.CanCollide=false a.CanQuery=false a.CanTouch=false a.CastShadow=false
 local y=pos.Y-((warning or c=="FF733C") and 6.25 or 2.35)
 a.CFrame=CFrame.new(pos.X,y,pos.Z)*CFrame.Angles(0,0,math.pi/2)
 a.Size=V(.15,warning and r*2 or 1,warning and r*2 or 1) a.Color=C(c) a.Material=Enum.Material.Neon a.Transparency=warning and .77 or .5 a.Parent=workspace
 tween(a,duration,{Size=V(.11,r*2,r*2),Transparency=warning and .42 or 1}) Debris:AddItem(a,duration)
end
local function swing(q,nova)
 local ch=q and q.Character if not ch then return end
 local sword=ch:FindFirstChild("Starblade")
 local edge=sword and sword:FindFirstChild("Edge")
 if edge then
  local base=create("Attachment",edge,{Position=V(0,-1.7,0)})
  local tip=create("Attachment",edge,{Position=V(0,1.9,0)})
  local arc=create("Trail",edge,{Attachment0=base,Attachment1=tip,Lifetime=.17,LightEmission=1,
    Color=ColorSequence.new(nova and C("C59BFF") or edge.Color,C("FFFFFF")),
    Transparency=NumberSequence.new(.15,1)})
  task.delay(.28,function() arc.Enabled=false end)
  Debris:AddItem(arc,.5) Debris:AddItem(base,.5) Debris:AddItem(tip,.5)
 end
 local joint=ch:FindFirstChild("RightShoulder",true) or ch:FindFirstChild("Right Shoulder",true)
 if joint and joint:IsA("Motor6D") and not previous[joint] then
 local old=joint.C0 previous[joint]=true
 local rotation=nova and CFrame.Angles(2.6,.4,-.15) or CFrame.Angles(1.3,0,-.55)
 tween(joint,.1,{C0=rotation*old})
 task.delay(.105,function()
 if nova and joint.Parent then
  tween(joint,.1,{C0=CFrame.Angles(.7,0,-1)*old}) task.wait(.11)
 end
 if joint.Parent then tween(joint,.24,{C0=old}) end
 task.wait(.25) previous[joint]=nil end)
 end
end
ev.OnClientEvent:Connect(function(cmd,a,b,c)
 if cmd=="Toast" then say(a)
 elseif cmd=="Invite" then
 invites[a]=time() say(b.." ชวนเข้าทีม • เปิดปาร์ตี้เพื่อตอบรับ")
 if current=="Party" then render() else open("Party") end
 local stamp=invites[a] task.delay(25,function() if invites[a]==stamp then invites[a]=nil if current=="Party" then render() end end end)
 elseif cmd=="Open" then open(a)
 elseif cmd=="Gather" and a then
 local prompt=a:FindFirstChildOfClass("ProximityPrompt") local t=a:FindFirstChild("Tag")
 if t then t.Enabled=false end if prompt then prompt.Enabled=false end a.LocalTransparencyModifier=.72
 task.delay(b,function() if a.Parent then a.LocalTransparencyModifier=0 if t then t.Enabled=true end if prompt then prompt.Enabled=true end end end)
 elseif cmd=="FX" then
 local r=body(p) if not r or (r.Position-b).Magnitude>125 then return end
 if a=="Warn" then effect(b,18,"FF3E55",1.6,true) say("หลบออกจากวงสีแดง!")
 elseif a=="Hurt" then effect(b,4,"FA6170",.23)
 elseif a=="Blast" then effect(b,18,"FF733C",.47)
 elseif a=="Nova" then swing(c,true) effect(b,17,"BA87FF",.48) effect(b,11,"FFD084",.28)
 else swing(c) effect(b,11,"60FFF4",.29) end
 elseif cmd=="Hit" then
 local r=body(p) if not r or (r.Position-b).Magnitude>95 then return end
 if a and a.Parent then local flash=create("Highlight",a,{FillColor=C("FFFFFF"),OutlineTransparency=1}) Debris:AddItem(flash,.12) end
 local point=create("Part",workspace,{Size=V(.1,.1,.1),Position=b,CanCollide=false,CanTouch=false,CanQuery=false,Transparency=1,Anchored=true})
 local label=create("BillboardGui",point,{Adornee=point,Size=O(110,50),AlwaysOnTop=true,StudsOffset=V(1,2,0)})
 local amt=center(label,"−"..c,0,0,110,50,26,gold) amt.TextStrokeTransparency=.2
 tween(label,.64,{StudsOffset=V(1,6,0)}) tween(amt,.68,{TextTransparency=1,TextStrokeTransparency=1}) Debris:AddItem(point,.7)
 end
end)
local function attack() skill("Slash",.46) end
UIS.InputBegan:Connect(function(input,used)
 if used or UIS:GetFocusedTextBox() then return end
 local k=input.KeyCode.Name
 for _,t in tabs do if k==t[3] then open(t[1]) return end end
 if k=="X" then close() return end
 if current then return end
 if k=="F" or input.UserInputType==Enum.UserInputType.MouseButton1 then attack()
 elseif k=="Q" then skill("Nova",5.1)
 elseif k=="H" then skill("Drink",3)
 elseif k=="LeftShift" then runFast() end
end)
p.CharacterAdded:Connect(function() sprint=false close() end)
local sails,pivot
local function wind()
 local root=workspace:FindFirstChild("Moonvale") local town=root and root:FindFirstChild("Town") local mill=town and town:FindFirstChild("Windmill")
 local target=mill and mill:FindFirstChild("Sails")
 if target~=sails then sails=target pivot=target and target:GetPivot() end
 if sails then sails:PivotTo(pivot*CFrame.Angles(0,0,time()*.38)) end
end
local elapsed,menuTime=0,0
Run.RenderStepped:Connect(function(dt)
 companions(dt)
 menuTime+=dt
 if menuTime>=1 then menuTime=0 if current=="Adventure" then updateAdventure() end end
 wind() elapsed+=dt if elapsed<.09 then return end elapsed=0
 local r,h=body(p) if not r or not h then return end
 local health=math.ceil(h.Health)
 if previous.hp~=health or previous.max~=h.MaxHealth or previous.xp~=val("XP") then
 previous.hp=health previous.max=h.MaxHealth previous.xp=val("XP")
 hpbar(h.Health/h.MaxHealth) hp.Text=health.." / "..h.MaxHealth.." HP     •     "..val("XP").."/60 XP"
 end
 local focus=val("Stage",1) local k=val("Region",1)
 if focus>1 and focus<5 and k>=2 and k<=4 and val("Hunt"..k)<D.need[k] then focus=k end
 local goal=bossPin and bay or target and D.zones[target].p or D.way[focus] local delta=goal-r.Position
 if (target or bossPin) and delta.Magnitude<14 then target=nil bossPin=false refresh() end
 local rel=workspace.CurrentCamera.CFrame:VectorToObjectSpace(delta*V(1,0,1))
 arrow.Rotation=math.deg(math.atan2(rel.X,-rel.Z))
 direction.Text=math.ceil(delta.Magnitude).." สตัด   •   "..D.zones[D.region(goal)].name
 arrow.Visible=not p:GetAttribute("InVault")
 if not arrow.Visible then
  direction.Text=math.max(0,math.ceil((world:GetAttribute("Ends") or 0)-workspace:GetServerTimeNow())).." วิ • เมนูผจญภัยเพื่อออก"
 end
 if mapDot then mapDot.Position=O(146.5+r.Position.X*.184,185.5+r.Position.Z*.184) end
 local function cd(key,b,txt1)
 local left=(cooldown[key] or 0)-os.clock()
 b.Text=left>0 and string.format("%.1f",left) or txt1
 end
 cd("Nova",nova,"ดารา") cd("Slash",slash,"โจมตี") cd("Drink",heal,"ยา "..val("Potion"))
 run.Text=p:GetAttribute("Riding") and "ลง" or sprint and "เดิน" or "วิ่ง"
end)
