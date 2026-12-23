-- Moonvale | The Five Isles. Run once from Studio's Command Bar in Edit mode in a Baseplate place.
local D=(function()
local V=Vector3.new
local D={}
D.zones={
 {name="หมู่บ้านจันทรา",p=Vector3.zero,gate=V(12,0,15),c="59DABD",sub="ที่พัก • ร้านค้า • โรงตีดาบ"},
 {name="ป่าหยก",p=V(0,0,-274),gate=V(8,0,-193),c="8FD979",sub="สไลม์ • สมุนไพร"},
 {name="ยอดเขาหิมะ",p=V(-275,0,0),gate=V(-194,0,8),c="83D9FF",sub="ภูตหิมะ • แร่ดาว"},
 {name="ทะเลทรายอำพัน",p=V(275,0,0),gate=V(194,0,8),c="FFC675",sub="โกเลม • แร่ดาว"},
 {name="วิหารคราส",p=V(0,0,-550),gate=V(8,0,-469),c="E699FF",sub="ราชาเงา • หีบสมบัติ"},
}
D.monsters={"","สไลม์","ภูตหิมะ","โกเลม","ราชาเงา"}
D.need={0,4,3,3,1}
D.quests={"พบอาเรียตรงลานน้ำพุ","ปราบสไลม์ในป่าหยก","ล่าภูตบนยอดเขาหิมะ","กำจัดโกเลมในทะเลทราย","โค่นราชาเงาที่วิหารคราส","กลับไปหาอาเรียรับรางวัล","ผู้พิทักษ์แห่งหมู่เกาะ"}
D.hints={"เดินเข้าหานักเวทชุดม่วง แล้วกด E หรือแตะที่ปุ่มเหนือเธอ","ข้ามสะพานสีเขียวทางเหนือ ใช้ Q เมื่อศัตรูอยู่ใกล้กัน","กลับหมู่บ้านด้วยแผนที่ แล้วข้ามสะพานสีฟ้าทางตะวันตก","ข้ามสะพานสีส้มทางตะวันออก เก็บแร่ไว้อัปเกรดดาบ","ผ่านป่าหยกขึ้นเหนืออีกครั้ง รีบหลบวงสีแดงก่อนบอสโจมตี","เปิดแผนที่ กลับหมู่บ้าน แล้วคุยกับอาเรียเพื่อรับทอง 150 เหรียญ","สำรวจหีบสมบัติ ช่วยเพื่อนล่าบอส หรือลงล่าอีกครั้งที่อาเรีย"}
D.way={V(-7,0,20),V(0,0,-250),V(-275,0,0),V(275,0,0),V(0,0,-550),V(-7,0,20),V(-7,0,20)}
D.recipes={
 {"Potion","ยาฟื้นพลัง  +60 HP",12,0,0,"Potion"},
 {"Brew","ปรุงยาฟื้นพลัง  ×2",0,3,0,"Potion"},
 {"Blade","ตีดาบ    +5 โจมตี",24,0,2,"Blade"},
 {"Armor","เสริมเกราะ    +20 HP",20,0,2,"Armor"},
 {"Trade","ขายแร่ดาว   รับ 8 ทอง",0,0,1,"Gold"},
 {"Ore","ซื้อแร่ดาว  ×1",12,0,0,"Ore"}
}
function D.region(v)
 local k,d=1,math.huge
 for i,z in D.zones do local l=(z.p-v).Magnitude if l<d then k,d=i,l end end
 return k,d
end
function D.damage(l,b) return 16+2*l+5*(b-1) end
function D.hp(l,a) return 100+5*(l-1)+20*a end
return D


end)()
local W=workspace
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local rng=Random.new(6521)
local function R(a,b) return rng:NextNumber(a,b) end
local function pick(t) return t[rng:NextInteger(1,#t)] end
local function group(parent,name)
 local f=Instance.new("Model") f.Name=name f.Parent=parent return f
end
local root=Instance.new("Folder") root.Name="Moonvale"
local town=group(root,"Town")
local nodes=Instance.new("Folder",root) nodes.Name="Interactions"
local enemies=Instance.new("Folder",root) enemies.Name="Enemies"
local function part(f,name,cf,size,col,mat,solid,shape)
 local p=Instance.new("Part") p.Name=name p.Anchored=true
 p.Size=size p.CFrame=typeof(cf)=="Vector3" and C(cf) or cf
 p.Color=Color3.fromHex(col) p.Material=Enum.Material[mat or "SmoothPlastic"]
 if shape then p.Shape=Enum.PartType[shape] end
 p.CanCollide=solid==true p.CanTouch=false p.CanQuery=p.CanCollide p.CastShadow=mat~="Neon"
 p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=f return p
end
local function disk(f,p,r,h,c,m,s)
 return part(f,"Round",(typeof(p)=="Vector3" and C(p) or p)*A(0,0,pi/2),V(h,2*r,2*r),c,m,s,"Cylinder")
end
local function ball(f,p,v,c,m,s) return part(f,"Gem",p,v,c,m,s,"Ball") end
local function beam(f,a,b,w,d,c,m,s)
 return part(f,"Beam",CFrame.lookAt((a+b)/2,b),V(w,d,(a-b).Magnitude+.04),c,m,s)
end
local function light(p,r,c)
 local l=Instance.new("PointLight",p) l.Color=Color3.fromHex(c or "FFB057") l.Brightness=1.45 l.Range=r or 14
end
local function tag(p,txt,y,c,range)
 local g=Instance.new("BillboardGui",p) g.Name="Tag" g.Size=UDim2.fromOffset(220,40) g.StudsOffsetWorldSpace=V(0,y,0) g.MaxDistance=range or 55
 local l=Instance.new("TextLabel",g) l.Name="Title" l.Size=UDim2.fromScale(1,1) l.Font=Enum.Font.GothamBold l.Text=txt l.TextSize=17 l.BackgroundTransparency=1 l.TextStrokeTransparency=.12 l.TextStrokeColor3=Color3.fromHex("181D32") l.TextColor3=Color3.fromHex(c or "FFF3D1")
 return g
end
local function interact(p,key,txt,action,r)
 p:SetAttribute("Key",key) p.CanQuery=true
 local q=Instance.new("ProximityPrompt",p) q.ObjectText=txt q.ActionText=action q.MaxActivationDistance=r or 10 q.HoldDuration=.18 q.RequiresLineOfSight=false
end
local function marker(n,pos,size,col,mat)
 local p=part(nodes,n,pos,size,col,mat) return p
end
local wood,dark,gold,stone="885135","4F3334","FFBF58","737A8A"
local function lamp(f,v,h)
 h=h or 7
 part(f,"Post",v+V(0,h/2,0),V(.52,h,.52),dark,"Wood")
 for _,k in {0,h-1,h+.8} do disk(f,v+V(0,k,0),.91,.38,"443442","Metal") end
 local a=part(f,"Lantern",v+V(0,h,0),V(1.08,1.6,1.08),"FFBB63","Neon",false,"Cylinder")
 a.CFrame*=A(0,0,pi/2) light(a)
end
local function crystal(f,v,h,c)
 for i=-1,1 do
 local a=i==0 and h or h*.63
 local cf=C(v+V(i*h*.24,a*.46,0))*A(.12,.63,-i*.42)
 part(f,"Shard",cf,V(h*.27,a,h*.27),c,"Glass")
 part(f,"Tip",cf*C(0,a/2,0)*A(.78,0,.78),V(h*.2,h*.2,h*.2),c,"Neon")
 end
end
local function tree(f,v,h,k)
 local snow=k==3
 local trunk=part(f,"Trunk",v+V(0,h*.23,0),V(.105*h,h*.48,.105*h),k==5 and "382846" or "714237","Wood",true)
 if k==4 then
 trunk.Color=Color3.fromHex("AB6944")
 for i=1,7 do
 local cf=C(v+V(0,h*.48,0))*A(0,i*.898,0)*A(R(-.6,.3),0,0)
 part(f,"Palm",cf*C(0,0,h*.18),V(.14*h,.05*h,.44*h),"398767","Grass")
 end
 elseif k==1 or k==2 and R(0,1)>.6 then
 local col=pick(k==1 and {"72A558","E59951","E87D79","9EBD59","EBA09B"} or {"388570","4FA05B","87B953"})
 for j=1,5 do local a=j*1.57 local l=j==5 and 0 or h*.18
 local p=v+V(l*math.cos(a),h*(j==5 and .77 or .56),l*math.sin(a))
 ball(f,p,V(.54,.5,.55)*h,col,"Grass")
 end
 else
 local c=snow and {"365975","9CC8D5","E4F6FF"} or k==5 and {"3F3157","643F76","945890"} or {"195758","267764","52A474"}
 for j=1,3 do
 local d=h*(.71-j*.14)
 local cf=C(v+V(0,h*(.21+j*.21),0))*A(0,j*.77,0)
 part(f,"Crown",cf,V(d,h*.32,d),c[j],"Grass")
 end end
end
local function dais(f,pos,r,c)
 disk(f,pos+V(0,.11,0),r,.3,"525574","Slate",true)
 disk(f,pos+V(0,.29,0),r*.94,.14,c,"Neon",true)
 disk(f,pos+V(0,.4,0),r*.9,.18,"76728B","Cobblestone",true)
end
local palettes={
 {"7DB059","93B558","BFA062","B2A084","DFC08A"},
 {"508D62","559C61","A89459","757974","DAB47D"},
 {"DBEFF4","A8C8DC","7798B1","5B6D8C","ACCAD8"},
 {"E7AD6C","DE9350","CB7945","AA5540","FFCB87"},
 {"59456B","573860","573F59","3C344D","88708B"}}
local terrain=group(root,"Islands")
local function path(f,a,b,width,c)
 local cf=CFrame.lookAt((a+b)/2,b)
 part(f,"Road",cf,V(width,.14,(a-b).Magnitude+.2),c,"Sandstone",true)
 for i=-1,1,2 do
 for n=1,math.floor((a-b).Magnitude/5) do
 part(f,"Border",cf*C(i*width*.5,.07,-(a-b).Magnitude/2+5*n-2.5),V(.62,.24,4.8),"AA8668","Cobblestone")
 end end
end
for k,z in D.zones do
 local f=group(terrain,z.name)
 local v=z.p local pal=palettes[k]
 for j=1,3 do disk(f,v-V(0,2.5+(j-1)*3,0),114+(j-1)*3,5,pal[j],j==1 and (k==3 and "Snow" or k==4 and "Sand" or "Grass") or "Slate",true) end
 for j=1,60 do
 local a=j*pi/30 local x,y=math.cos(a),math.sin(a)
 local h=R(9,21)
 local edge=v+V(116*x,-7,116*y)
 part(f,"Rock",C(edge)*A(.3,a,.16),V(h,10,h),pal[4],"Slate",true)
 local clear=math.abs(x)<.18 or math.abs(y)<.18
 if not clear then
 if (k==3 or k==4 or k==5) and j%2==0 then
 local b=v+V(106*x,0,106*y) local ht=R(16,50)
 part(f,"Peak",C(b+V(0,ht*.43,0))*A(.09,a,.09),V(21,ht,18),pal[4],"Slate",true)
 part(f,"Cap",C(b+V(0,ht*.94,0))*A(.09,a,.09),V(21.4,ht*.18,18.4),pal[1],k==3 and "Snow" or "Sandstone",true)
 else tree(f,v+V(104*x,0,104*y),R(15,32),k) end
 end end
 for j=1,145 do
 local a=R(0,pi*2) local r=R(k==1 and 20 or 33,97) local x,y=r*math.cos(a),r*math.sin(a)
 local p=v+V(x,0,y)
 if math.abs(x)>12 and math.abs(y)>12 and (p-z.gate).Magnitude>14 and (k~=1 or math.abs(x)<19 or (math.abs(x)>60 and y<62)) then
 if j%4==0 and (k~=1 or math.abs(x)>62) and r>54 then
 if k==5 or k==3 and j%8==0 then crystal(f,p,R(6,17),z.c) else tree(f,p,R(10,22),k) end
 elseif j%3==0 then
 local b=R(2,5)
 part(f,"Stone",C(p)*A(.17,a,.22),V(b,b*.6,b*.85),pal[4],"Slate")
 else
 local col=pick({"FFD474","FFEABA","FA978D",z.c})
 for u=-1,1 do
 part(f,"Petal",C(p+V(u*.64,.55,0))*A(.22,a,u*.35),V(.51,R(.75,1.7),.53),u==0 and col or pal[2])
 end end end end
 local xend=k==1 and 114 or k==3 and 114 or k==4 and 76 or 62
 local xstart=k==1 and -114 or k==4 and -114 or -70
 path(f,v+V(xstart,0,0),v+V(xend,0,0),12,pal[5])
 path(f,v+V(0,.015,k==1 and -114 or k==2 and -114 or -74),v+V(0,.015,(k==2 or k==5) and 114 or 84),12,pal[5])
 local g=z.gate
 dais(f,g,5,z.c)
 disk(f,g+V(0,.72,0),2,.7,dark,"Metal",true)
 local gem=marker("Beacon"..k,C(g+V(0,4,0))*A(.78,0,.78),V(2.75,2.75,2.75),z.c,"Neon")
 light(gem,16,z.c) tag(gem,"◇  "..z.name,4,z.c,65)
 interact(gem,"Map","ศิลาเดินทาง","เปิดแผนที่",9)
end
local function bridge(v,finish,k)
 local f=group(terrain,"Bridge"..k)
 local cf=CFrame.lookAt((v+finish)/2,finish) local half=(finish-v).Magnitude*.5-110
 local z=D.zones[k]
 part(f,"Deck",cf*C(0,-.35,0),V(15,.84,2*half),wood,"WoodPlanks",true)
 for n=-half,half,3 do part(f,"Plank",cf*C(0,.1,n),V(15,.13,2.91),pick({"996449","A56948","915239"}),"Wood") end
 for i=-1,1,2 do
 part(f,"Railing",cf*C(7*i,2,0),V(.65,3.8,2*half),dark,"Wood",true)
 part(f,"Trim",cf*C(7*i,4,0),V(.85,.26,2*half),gold,"Metal")
 for n=-2,2 do lamp(f,(cf*C(7*i,0,n*half*.5)).Position,6) end
 part(f,"Gate",cf*C(7*i,7,half),V(1.5,14,1.5),dark,"Wood",true)
 part(f,"Banner",cf*C(7*i,10,half+1),V(3.3,6,.4),z.c,"Fabric")
 end
 local cross=part(f,"Gate",cf*C(0,14,half),V(20,1.7,2.5),wood,"Wood")
 part(f,"Crest",cf*C(0,14,half+1)*A(0,0,.78),V(3,3,1),z.c,"Neon")
 tag(cross,z.name,3,z.c,105)
end
for k=2,5 do bridge(k==5 and D.zones[2].p or Vector3.zero,D.zones[k].p,k) end
local function house(origin,angle,roof,trim,title,service,index)
 local f=group(town,title) local cf=C(origin)*A(0,angle,0)
 local function P(x,y,z) return (cf*C(x,y,z)).Position end
 local function B(x,y,z,w,h,d,col,m,solid,rot)
 return part(f,"House",cf*C(x,y,z)*(rot or C()),V(w,h,d),col,m,solid)
 end
 local cream="F9DCAD" local beamcol="623D35"
 B(0,.24,0,27,.65,21,"A27052","WoodPlanks",true)
 B(0,.2,12,19,.52,4,wood,"WoodPlanks",true)
 B(0,6,-10,26,12,.8,cream,"Plaster",true)
 B(0,10,10,26,4,1,cream,"Plaster",true)
 for i=-1,1,2 do
 B(12.8*i,6,0,.8,12,20,cream,"Plaster",true)
 B(8*i,5,10,10,10,1,cream,"Plaster",true)
 for _,x in {3.2,12.5} do B(i*x,6.3,10.52,.78,12.5,.76,beamcol,"Wood",true) end
 for _,z in {-9.6,-2.7,4.1} do B(13*i,6,z,.87,12,.87,beamcol,"Wood") end
 for _,y in {1.45,10.9} do
 B(8*i,y,10.5,10,1,.55,beamcol,"Wood")
 B(13*i,y,0,.72,1,21,beamcol,"Wood") end
 for _,z in {10.6,-10.55} do
 B(8*i,6,z,5.4,5,.42,dark,"Wood")
 B(8*i,6,z+math.sign(z)*.26,4.6,4.25,.26,"FFD68D","Neon")
 B(8*i,6,z+math.sign(z)*.44,.34,4.36,.35,wood,"Wood")
 B(8*i,6,z+math.sign(z)*.44,4.7,.32,.35,wood,"Wood")
 end
 B(i*8,3.2,11.5,6.3,1,1.8,wood,"WoodPlanks")
 for j=-2,2 do ball(f,P(i*8+j,3.93,11.6),V(1.25,1.3,1.2),j%2==0 and "EA7669" or "9AC650","Grass") end
 for j=0,5 do
 B(i*(1.26+j*2.35),20.1-j*1.55,0,3.62,.93,25.5,j%2==0 and roof or trim,"Slate",true,A(0,0,-i*.583))
 end
 for _,z in {-12.9,12.9} do B(7.4*i,16,z,19,.98,1,beamcol,"Wood",false,A(0,0,-i*.583)) end
 for _,z in {-7,6} do
 B(13.3*i,6,z+1.1,.56,4,3.7,dark)
 B(13.65*i,6,z+1.1,.22,3.42,3.15,"FFCF80","Neon")
 B(13.87*i,6,z+1.1,.2,3.65,.31,wood)
 end
 end
 for j=0,8 do B(0,11.67+j,-.05,25-j*2.83,1.03,20.5,cream,"WoodPlanks",true) end
 B(0,11.8,0,27,.58,21.6,beamcol,"Wood",true)
 B(0,21,0,1.55,1.18,26,trim,"Slate")
 B(-8,17,-4,3.4,11,3.3,"874239","Brick",true)
 B(-8,22.6,-4,4.3,1.15,4.2,"653C40","Brick")
 local sm=Instance.new("Smoke",B(-8,23,-4,2,.2,2,dark)) sm.Color=Color3.fromHex("EBE8DC") sm.Opacity=.105 sm.RiseVelocity=4 sm.Size=3
 disk(f,cf*C(0,15,10.5)*A(pi/2,0,0),2.52,.7,beamcol,"Wood")
 disk(f,cf*C(0,15,10.94)*A(pi/2,0,0),2,.31,"FFD791","Neon")
 B(0,15,11.12,.4,4.1,.42,beamcol) B(0,15,11.12,4.1,.4,.42,beamcol)
 B(0,8.77,10.55,8,.8,1,beamcol,"Wood")
 for j=-3,3 do B(j*1.56,9.12,12.49,1.56,.37,4,j%2==0 and trim or "FFF3D3","Fabric",false,A(.25,0,0)) end
 for i=-1,1,2 do B(i*5.3,4.5,14,.62,8.7,.68,wood,"Wood") end
 local sign=B(0,8.46,14.4,8,1.45,.5,dark,"Wood")
 tag(sign,title,1.7,"FFE4A0",52)
 light(B(0,9.4,-.6,1.6,1.98,1.6,"FFCB75","Neon"),24)
 B(0,.62,-.5,11,.11,14,trim,"Fabric")
 B(0,.7,-.5,9.8,.09,12.9,roof,"Fabric")
 for _,x in {-10,10} do
 B(x,2.25,-7.9,4.35,3.1,2.7,"7B4730","WoodPlanks",true)
 B(x,4,-7.9,4.59,.45,3,wood,"Wood",true)
 for j=-1,1 do B(x+j,4.95,-7.9,.83,R(1.2,2.58),1.12,pick({trim,"FAE4C6","4D8C8C"}),"Fabric") end
 end
 B(8,1.57,1,5.2,2,8.5,beamcol,"Wood",true)
 B(8,2.84,1,5.25,.72,8.62,trim,"Fabric",true)
 B(8,3.44,-2,4,.46,1.7,"FCF1CF","Fabric")
 B(-8,2,3,5,3,4,wood,"Wood",true)
 B(-8,4,3,3,.8,2.7,gold,"Metal")
 local npc=marker("Vendor"..index,cf*C(0,3.4,-4.4),V(2.68,4,2),roof,"Fabric")
 ball(f,P(0,6,-4.4),V(2.62,2.68,2.58),"E8A771")
 B(0,6.95,-4.62,2.82,.99,2.52,beamcol,"Wood")
 for _,i in {-1,1} do B(i*.52,6,-3.24,.25,.47,.19,"2B1D2F") end
 tag(npc,title,5)
 interact(npc,service,title,service=="Rest" and "พักฟื้นฟรี" or service=="Party" and "รวมทีม" or "เปิดร้าน",11)
-- Each shop has its own street landmark and table display.
 local prop=cf*C(-11,0,18)
 local function detail(x,y,z,w,h,d,c,mat,rot)
 return part(f,"Shopfront",prop*C(x,y,z)*(rot or C()),V(w,h,d),c,mat)
 end
 if index==1 then
 for j=1,4 do detail(0,.7*j,0,4.4,.7,3.5,"674346","Brick") end
 detail(0,3,0,4.1,.4,3.25,"FF7824","Neon")
 light(detail(0,3.65,0,2.76,.94,2.02,"FFB627","Neon"),13)
 detail(-2.7,4.3,0,.65,8.8,.76,wood,"Wood",A(0,0,-.22))
 detail(-1.9,8.5,0,5.5,2.5,2.6,"40476A","Metal",A(0,0,-.22))
 detail(-1.88,8.5,0,1.3,2.7,2.78,gold,"Metal",A(0,0,-.22))
 elseif index==2 or index==6 then
 detail(0,1.4,0,8,2.8,3.8,wood,"WoodPlanks")
 for j=-1,1 do
 local c=({"FE758A","58EDC3","9A8BFF"})[j+2]
 if index==2 then
 ball(f,prop*C(j*2.5,3.98,0),V(2.25,2.25,2.25),c,"Neon")
 detail(j*2.5,5.1,0,.9,1,.9,"EBCBA9","Glass")
 detail(j*2.5,5.6,0,1,.45,1,"58402D","Wood")
 else crystal(f,P(-11+j*2.6,2.85,18),3.65,c) end end
 elseif index==3 then
 detail(0,4,0,.67,8,.65,wood,"Wood")
 detail(0,5,0,4.25,4.25,.7,"F9AD45","Metal",A(0,0,.78))
 detail(0,5,.4,3.43,3.43,.7,roof,"Metal",A(0,0,.78))
 for _,i in {-1,1} do
 detail(i*.1,5,.82,.43,4,.32,"D3ECFF","Metal",A(0,0,i*.73))
 detail(i*.79,4.1,1,1.4,.24,.4,gold,"Metal",A(0,0,i*.73)) end
 else
 for u=-1,1,2 do detail(u*3,4,0,.5,8,.5,wood,"Wood") end
 detail(0,8,0,7.3,.4,.55,dark,"Wood")
 for j=-2,2 do
 local y=7.4-math.abs(j)*.35
 ball(f,prop*C(j*1.48,y,0),V(1.78,1.78,1.6),index==4 and "FFBB5B" or "F57A9E",index==4 and "Neon" or "Grass")
 end end
 if index==2 or index==1 or index==6 then
 B(8,3.8,1,5.42,.52,8.65,wood,"Wood")
 for i=-1,1 do
 if index==1 then
 B(8,4.44,1+i*2,4,.53,.75,"CBD6E7","Metal")
 B(6.8,4.6,1+i*2,.41,.33,1.66,gold,"Metal")
 else
 ball(f,P(8,5,1+i*2.4),V(1.8,1.84,1.8),pick({"FE758A","58EDC3","9A8BFF"}),"Neon")
 B(8,6,1+i*2.4,.88,.62,.88,"704639","Wood") end
 end end

 lamp(f,P(10,0,15),7)
 for j=-1,1,2 do
 for i=1,3 do
 local pos=P(j*(5+i*2.6),1,17.9)
 ball(f,pos,V(3.95,3.1,3.52),"539354","Grass")
 ball(f,pos+V(0,1.23,0),V(1.25,1.25,1.25),trim)
 end end
 path(f,P(0,.04,14),P(0,.04,36),7,"DFC08A")
end
local homes={{-42,31,"A34543","DE7155","โรงตีดาบ","Shop"},{42,31,"237377","3DA29D","ร้านปรุงยา","Shop"},{-42,-32,"494F86","7E86C4","สมาคมนักล่า","Party"},{42,-32,"BB632E","E69E42","โรงแรมอรุณ","Rest"},{-41,74,"87466B","BF6286","เรือนกุหลาบ","Rest"},{41,74,"397254","70A453","ตลาดแร่ดาว","Shop"}}
for i,t in homes do house(V(t[1],0,t[2]),-math.sign(t[1])*pi/2,t[3],t[4],t[5],t[6],i) end
-- Town plaza
dais(town,Vector3.zero,19,"F6C888")
for _,r in {9,6,3} do
 local h=(9-r)*.76
 disk(town,V(0,h+1,0),r,1.18,"EDD1A1","Marble",true)
 disk(town,V(0,h+1.62,0),r-.6,.18,"5CDCDD","Neon")
 disk(town,V(0,h+2,0),r*.35,3,"FAE1B8","Marble",true)
end
local star=part(town,"Heart",C(0,10,0)*A(.78,0,.78),V(3.42,3.42,3.42),"72FFF2","Neon")
light(star,25,"5CEADB")
for _,i in {-1,1} do
 for _,j in {-1,1} do lamp(town,V(i*16,0,j*17),8) end
 for z=47,98,24 do lamp(town,V(i*9,0,-z)) end
end
local a=V(-7,0,20)
local aria=marker("Aria",a+V(0,2,0),V(2.9,4,2),"674A9B","Fabric")
disk(town,a+V(0,.8,0),1.97,1.34,"52326E","Fabric")
disk(town,a+V(0,1.49,0),1.95,.2,gold,"Metal")
ball(town,a+V(0,4.8,0),V(2.88,2.8,2.8),"EFAF80")
for i=-1,1,2 do
 part(town,"Eye",a+V(i*.43,4.84,1.28),V(.26,.44,.18),"392B44")
 part(town,"Hair",a+V(i*1.28,4.1,.16),V(.57,3,1.2),"DFB268")
end
disk(town,a+V(0,5.9,0),2.8,.32,"4E315F")
for j=0,4 do disk(town,a+V(j*.14,6.15+j*.52,0),1.67-.29*j,.58,j==1 and gold or "754C9E","Fabric") end
part(town,"Staff",a+V(2,3,0),V(.29,6,.29),wood,"Wood")
ball(town,a+V(2,6,0),V(1.2,1.2,1.2),"7EFFFF","Neon")
tag(aria,"!   อาเรีย  •  ภารกิจหลัก",8,"FFE38A",85)
interact(aria,"Quest","อาเรีย","สนทนา",11)
local function windmill(pos,ang)
 local f=group(town,"Windmill")
 local cf=C(pos)*A(0,ang,0)
 for j=0,5 do disk(f,cf*C(0,2.9+j*5.5,0),9-j*.66,5.65,"EECFB0","Plaster",true) end
 for j=0,5 do disk(f,cf*C(0,33+j*1.82,0),8-j*1.33,1.98,"A74744","Slate") end
 local sails=group(f,"Sails") sails.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 for j=1,4 do
 local x=cf*C(0,26,10)*A(0,0,j*pi/2+.46)
 part(sails,"Spar",x*C(0,10,0),V(1,23,1),dark,"Wood")
 part(sails,"Sail",x*C(2,13,0),V(4,16,.42),"FFF0CB","Fabric")
 for _,y in {6,13,20} do part(sails,"Rail",x*C(2,y,.3),V(4,.4,.6),wood,"Wood") end end
 sails.WorldPivot=cf*C(0,26,10)
 ball(f,cf*C(0,26,10),V(4,4,4),gold,"Metal")
end
windmill(V(-79,0,-49),1.15)
for k=2,5 do
 local z=D.zones[k] local v=z.p
 local f=group(terrain,"Sanctuary"..k)
 dais(f,v,k==5 and 36 or 18,z.c)
 for j=0,7 do
 local cf=C(v)*A(0,(j+.5)*pi/4,0)*C(0,0,k==5 and 39 or 23)
 local h=k==5 and 27 or R(6,17)
 local c=palettes[k][4]
 part(f,"Column",cf*C(0,h*.5,0),V(3.7,h,3.7),c,"Slate",true)
 for _,y in {1,h-1} do part(f,"Band",cf*C(0,y,0),V(5,1.5,5),gold,"Metal",true) end
 part(f,"Rune",cf*C(0,h+1.5,0)*A(.78,0,.78),V(3.1,3.1,3.1),z.c,"Neon")
 end
 if k==5 then
 for j=1,24 do
 local cf=C(v+V(0,29,-48))*A(0,0,j*pi/12)*C(0,24,0)
 part(f,"Eclipse",cf,V(6.38,5,5),"322443","Slate",true)
 part(f,"Eclipse",cf*C(0,0,2.6),V(6.18,.85,.4),"EF75EB","Neon")
 end
 elseif k==4 then
 for _,x in {-57,57} do
 for j=1,9 do part(f,"Pyramid",v+V(x,2*j-1,-56),V(41-j*4,2,41-j*4),"E6A155","Sandstone",true) end end
 elseif k==3 then
 for _,x in {-58,58} do crystal(f,v+V(x,0,43),26,z.c) end
 else
 for _,x in {-39,39} do tree(f,v+V(x,0,-50),44,2) end end
end
local loot=0
for i,z in D.zones do
 for j=1,(i==1 and 5 or 9) do
 local a=j*2.4
 local p=z.p+V(math.cos(a)*66,0,math.sin(a)*66)
 if i==1 then p=({V(-11,0,51),V(11,0,57),V(12,0,-61),V(-11,0,-69),V(60,0,12)})[j] end
 local chest=j%4==0 or i==1 and j==5
 local herb=not chest and (i<3 or j%3==0)
 local s=chest and "Chest" or herb and "Herb" or "Ore"
 loot+=1
 local f=group(terrain,s..loot)
 local t=marker("Find"..loot,p+V(0,1.65,0),V(2.35,2.35,2.35),chest and "954B30" or herb and "9BDB5C" or "8AE4FF","SmoothPlastic")
 if chest then
 t.Size=V(4,2.9,2.9) t.Material=Enum.Material.WoodPlanks
 for _,x in {-1.5,1.5} do part(f,"Band",p+V(x,1.65,0),V(.38,3,3),gold,"Metal") end
 part(f,"Band",p+V(0,1.95,0),V(4.18,.27,3.1),gold,"Metal")
 part(f,"Lock",p+V(0,1.75,1.6),V(.88,1,.37),"FFE780","Neon")
 else
 t.Shape=Enum.PartType.Ball
 if herb then
 for k=1,4 do part(f,"Leaf",C(p)*A(0,pi*k/2,0)*C(0,1,1.08)*A(-.72,0,0),V(.88,2.45,.5),"38805D","Grass") end
 ball(f,p+V(0,2.91,0),V(1.24,1.25,1.24),"FFAA5F","Neon")
 else crystal(f,p,4,"81DDF7") end end
 local str=chest and "หีบสมบัติ" or herb and "สมุนไพร" or "แร่ดาว"
 tag(t,str,3.15,chest and "FFE89C" or "D5FFEB",26)
 interact(t,s,str,chest and "เปิด" or "เก็บ")
 end
end
local function monster(k,p,index)
 local m=group(enemies,"Guardian"..index) m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local boss=k==5 local s=({1,1,1.05,1.26,2.2})[k]
 local color=({"","31BB98","86B6FF","B05834","772D6C"})[k]
 local cf=C(p+V(0,({0,2.15,3.4,3.8,7})[k],0))
 local function B(x,y,z,w,h,d,c,mat,rot,shape)
 return part(m,"Detail",cf*C(V(x,y,z)*s)*(rot or C()),V(w,h,d)*s,c,mat,false,shape)
 end
 local main=B(0,0,0,4.65,4.14,4.3,color,k==4 and "Sandstone" or "SmoothPlastic",nil,(k==2 or k==3) and "Ball" or "Block")
 main.Name="Core" m.PrimaryPart=main
 for i=-1,1,2 do
 B(i*.87,.21,2.03,.54,.94,.31,boss and "FF4A79" or "221C33",boss and "Neon" or nil,A(0,0,i*.32))
 B(i*.77,.43,2.19,.16,.22,.07,"F1FCFF","Neon")
 if k==3 then
 B(i*2.55,.28,0,1.7,3.7,1,"CFEDFF","Ice",A(0,0,-i*.75))
 B(i*3.4,.76,0,.88,2.6,.64,"9AECFF","Neon",A(0,0,-i*.75))
 elseif k>=4 then
 B(i*2.88,-.44,0,1.52,3.8,2.06,boss and "402244" or "754338","Slate",A(0,0,.18*i))
 B(i*2.85,1.13,0,2.23,1.46,2.92,boss and gold or "F3B453","Metal")
 B(i*1.24,-2.26,0,1.65,1.52,2.42,"412437","Slate")
 end
 B(i*1.31,2,0,.68,1.73,.75,k==3 and "CFFFFF" or gold,"Metal",A(0,0,-i*.54))
 end
 B(0,-.62,2.1,.75,.22,.19,dark)
 if boss then
 B(0,2,0,4.93,.7,4.68,gold,"Metal") B(0,2.66,2.3,1.24,1.24,1,"FF386B","Neon",A(0,0,.78))
 B(0,-1.83,0,4.9,.51,4.5,"302843")
 end
 m:SetAttribute("Region",k)
 tag(main,D.monsters[k],3.86*s,"FFF2CF",boss and 120 or 48)
end
local n=0
for k=2,4 do
 for _,v in {V(0,0,53),V(-22,0,40),V(21,0,33),V(-45,0,1),V(0,0,0),V(42,0,-3),V(-22,0,-36),V(18,0,-43),V(0,0,-69)} do
 n+=1 monster(k,D.zones[k].p+v,n) end end
monster(5,D.zones[5].p,28)

local function install()
 local l=game.Lighting l.ClockTime=14.7 l.Brightness=2.6 l.GlobalShadows=true
 l.Ambient=Color3.fromHex("857A86") l.OutdoorAmbient=Color3.fromHex("9AA3BC")
 local at=l:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere",l)
 at.Density=.27 at.Offset=.18 at.Color=Color3.fromHex("D6EEFF") at.Decay=Color3.fromHex("A1B7D7") at.Haze=1.45 at.Glare=.1
 local bloom=l:FindFirstChildOfClass("BloomEffect") if bloom then bloom.Intensity=.23 bloom.Size=28 bloom.Threshold=1.6 end
 local b=W.Baseplate b.Position=V(0,-16,-180) b.Size=V(1800,16,1800) b.Material=Enum.Material.SmoothPlastic b.Color=Color3.fromHex("267DAB")
 for _,x in b:GetChildren() do if x:IsA("Texture") then x.Transparency=1 end end
 local sp=W.SpawnLocation sp.CFrame=C(0,.16,33) sp.Size=V(6,.16,6) sp.Transparency=1 sp.Duration=2
 for _,x in sp:GetChildren() do if x:IsA("Decal") then x.Transparency=1 end end
 W.CurrentCamera.CFrame=CFrame.lookAt(V(5,25,65),V(-8,5,3))
end



local Rep=game:GetService("ReplicatedStorage")
local Srv=game:GetService("ServerScriptService")
local Starter=game:GetService("StarterPlayer").StarterPlayerScripts
local function source(kind,name,str)
 local sc=Instance.new(kind) sc.Name=name sc.Source=str return sc
end
local data=source("ModuleScript","MoonData",[====[local V=Vector3.new
local D={}
D.zones={
 {name="หมู่บ้านจันทรา",p=Vector3.zero,gate=V(12,0,15),c="59DABD",sub="ที่พัก • ร้านค้า • โรงตีดาบ"},
 {name="ป่าหยก",p=V(0,0,-274),gate=V(8,0,-193),c="8FD979",sub="สไลม์ • สมุนไพร"},
 {name="ยอดเขาหิมะ",p=V(-275,0,0),gate=V(-194,0,8),c="83D9FF",sub="ภูตหิมะ • แร่ดาว"},
 {name="ทะเลทรายอำพัน",p=V(275,0,0),gate=V(194,0,8),c="FFC675",sub="โกเลม • แร่ดาว"},
 {name="วิหารคราส",p=V(0,0,-550),gate=V(8,0,-469),c="E699FF",sub="ราชาเงา • หีบสมบัติ"},
}
D.monsters={"","สไลม์","ภูตหิมะ","โกเลม","ราชาเงา"}
D.need={0,4,3,3,1}
D.quests={"พบอาเรียตรงลานน้ำพุ","ปราบสไลม์ในป่าหยก","ล่าภูตบนยอดเขาหิมะ","กำจัดโกเลมในทะเลทราย","โค่นราชาเงาที่วิหารคราส","กลับไปหาอาเรียรับรางวัล","ผู้พิทักษ์แห่งหมู่เกาะ"}
D.hints={"เดินเข้าหานักเวทชุดม่วง แล้วกด E หรือแตะที่ปุ่มเหนือเธอ","ข้ามสะพานสีเขียวทางเหนือ ใช้ Q เมื่อศัตรูอยู่ใกล้กัน","กลับหมู่บ้านด้วยแผนที่ แล้วข้ามสะพานสีฟ้าทางตะวันตก","ข้ามสะพานสีส้มทางตะวันออก เก็บแร่ไว้อัปเกรดดาบ","ผ่านป่าหยกขึ้นเหนืออีกครั้ง รีบหลบวงสีแดงก่อนบอสโจมตี","เปิดแผนที่ กลับหมู่บ้าน แล้วคุยกับอาเรียเพื่อรับทอง 150 เหรียญ","สำรวจหีบสมบัติ ช่วยเพื่อนล่าบอส หรือลงล่าอีกครั้งที่อาเรีย"}
D.way={V(-7,0,20),V(0,0,-250),V(-275,0,0),V(275,0,0),V(0,0,-550),V(-7,0,20),V(-7,0,20)}
D.recipes={
 {"Potion","ยาฟื้นพลัง  +60 HP",12,0,0,"Potion"},
 {"Brew","ปรุงยาฟื้นพลัง  ×2",0,3,0,"Potion"},
 {"Blade","ตีดาบ    +5 โจมตี",24,0,2,"Blade"},
 {"Armor","เสริมเกราะ    +20 HP",20,0,2,"Armor"},
 {"Trade","ขายแร่ดาว   รับ 8 ทอง",0,0,1,"Gold"},
 {"Ore","ซื้อแร่ดาว  ×1",12,0,0,"Ore"}
}
function D.region(v)
 local k,d=1,math.huge
 for i,z in D.zones do local l=(z.p-v).Magnitude if l<d then k,d=i,l end end
 return k,d
end
function D.damage(l,b) return 16+2*l+5*(b-1) end
function D.hp(l,a) return 100+5*(l-1)+20*a end
return D

]====])
local server=source("Script","MoonvaleServer",[====[local RS=game:GetService("ReplicatedStorage")
local P=game:GetService("Players")
local D=require(RS:WaitForChild("MoonData"))
local bus=RS:WaitForChild("MoonStrike")
local w=workspace:WaitForChild("Moonvale")
local V=Vector3.new
local rnd=Random.new()
local function now() return workspace:GetServerTimeNow() end
local stats={Level=1,XP=0,Gold=15,Blade=1,Armor=0,Potion=3,Herb=0,Ore=0,Stage=1,Count=0,Visited=1,Wins=0}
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
 h.WalkSpeed=23 c:WaitForChild("HumanoidRootPart",8)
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
 if not dest or dest.Position.Y<0 or dest.Position.Y>32 then return end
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
local function mission(p)
 local s=p:GetAttribute("Stage")
 if s==1 or s==7 then p:SetAttribute("Count",0) p:SetAttribute("Stage",2) send(p,"เริ่มภารกิจ • ข้ามสะพานสีเขียวไปป่าหยก")
 elseif s==6 then add(p,"Wins",1) add(p,"Gold",150) p:SetAttribute("Stage",7) send(p,"พิชิตหมู่เกาะ!   +150 ทอง")
 else bus:FireClient(p,"Open","Quest") end
 updateHealth(p,true)
end
for _,obj in w.Interactions:GetChildren() do
 local key=obj:GetAttribute("Key")
 obj.ProximityPrompt.Triggered:Connect(function(p)
 local r=alive(p) local st=states[p]
 if not r or not ready(p) or (obj.Position-r.Position).Magnitude>14 or pause(st,"interact",.38) then return end
 if key=="Quest" then mission(p)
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
 if p:GetAttribute("Stage")==k then
 add(p,"Count",1)
 if p:GetAttribute("Count")>=D.need[k] then
 p:SetAttribute("Count",0) add(p,"Stage",1)
 msg="สำเร็จ!  "..D.quests[k+1] end end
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
 if e.k==5 and p:GetAttribute("Stage")<5 then send(p,"ทำภารกิจสามเกาะก่อนท้าราชาเงา") continue end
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
 if bit32.band(p:GetAttribute("Visited"),flag(arg))==0 then send(p,"ไปสำรวจเกาะนี้ก่อน") return end
 if (st.hurt or 0)>now() then send(p,"รอให้พ้นการต่อสู้ 5 วินาที") return end
 if pause(st,"travel",8) then send(p,"พักการเดินทางอีก "..math.ceil(st.travel-now()).." วิ") return end
 p.Character:PivotTo(CFrame.new(D.zones[arg].gate+V(-6,4,0))) r.AssemblyLinearVelocity=Vector3.zero
 elseif action=="Sprint" and type(arg)=="boolean" then h.WalkSpeed=arg and 34 or 23
 elseif action=="Invite" or action=="Leave" or action=="Follow" or action=="Accept" or action=="Decline" then party(p,action,arg) end
end)
local function hit(p,e,dmg)
 local r,h=alive(p) if not r or e.hp<=0 then return end
 states[p].hurt=now()+5 h:TakeDamage(dmg)
 bus:FireAllClients("FX","Hurt",r.Position,p)
end
local elapsed=0
while true do
 local dt=math.min(task.wait(.12),.28) elapsed+=dt
 local targets={}
 for p,st in states do
 local r,h=alive(p)
 if not r or not st.ready then continue end
 local pos=r.Position
 if pos.Y < -4 then
 r.AssemblyLinearVelocity=Vector3.zero
 p.Character:PivotTo(CFrame.new(0,5,33)) send(p,"กลับสู่หมู่บ้านแล้ว") continue
 end
 local k,d=D.region(pos)
 if p:GetAttribute("Region")~=k then p:SetAttribute("Region",k) end
 if d<=99 then unlock(p,k) end
 if d<115 and k>1 and (k~=5 or p:GetAttribute("Stage")>=5) then targets[p]=pos end
 end
 for _,e in creatures do
 if e.hp<=0 then continue end
 local pos=e.m.Core.Position local boss=e.k==5
 local closest=boss and 48 or 24 local who=nil
 if e.warn then
 if now()>=e.warn then
 for q,v in targets do if (pos-v).Magnitude<18 then hit(q,e,29) end end
 bus:FireAllClients("FX","Blast",pos) e.warn=nil
 end
 continue
 end
 for p,v in targets do
 local d=(v-pos).Magnitude
 if d<closest and (v-e.home.Position).Magnitude<(boss and 57 or 35) then who=p closest=d end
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
 if elapsed>=1 then elapsed=0 end
end
]====])
local client=source("LocalScript","MoonvaleClient",[====[local P=game:GetService("Players")
local p=P.LocalPlayer
local UIS=game:GetService("UserInputService")
local RS=game:GetService("ReplicatedStorage")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local D=require(RS:WaitForChild("MoonData"))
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
local dock=panel(gui,0,0,370,74) dock.Name="Navigation" place(dock,.5,1,0,-14)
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
 sprint=not sprint ev:FireServer("Sprint",sprint)
end
local run=roundBtn("วิ่ง",144,0,52,"26374E","B8C9DF",runFast)
if not UIS.TouchEnabled then
 for b,key in {[slash]="F",[nova]="Q",[heal]="H",[run]="Shift"} do
 local s=center(b,key,0,0,b.Size.X.Offset,17,11,cream) s.Position=UDim2.new(0,0,1,-20) end end
local tabs={{"Bag","กระเป๋า","B"},{"Quest","ภารกิจ","J"},{"Map","แผนที่","M"},{"Shop","ร้านค้า","K"},{"Party","ปาร์ตี้","P"}}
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
 hudScale.Scale=k actScale.Scale=k navScale.Scale=math.min(k,x/615)
 windowScale.Scale=math.min((x-24)/622,(y-18)/438,1.13)
 place(action,1,1,-(UIS.TouchEnabled and 92 or 16),UIS.TouchEnabled and -58 or -14)
 place(dock,.5,1,0,small and -5 or -14)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize) resize()
local function strip(y,h,col)
 return frame(content,0,y,580,h,col or "20334A",11)
end
local function inventory()
 local l,b,a=val("Level",1),val("Blade",1),val("Armor")
 local data={{"ดาบดาวตก","+"..b,"โจมตี "..D.damage(l,b),gold},{"เกราะจันทรา","+"..a,"ชีวิต "..D.hp(l,a),teal},{"ชัยชนะ",val("Wins"),"จบภารกิจ","D1B0FF"}}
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
 txt(row,stage>i and "สำเร็จ" or stage==i and val("Count").." / "..D.need[i] or "รอภารกิจ",387,0,173,39,16,stage>i and teal or light,Enum.TextXAlignment.Right)
 end
 txt(content,"รางวัลจบภารกิจ   +150 ทอง",3,292,340,45,17,gold)
 btn(content,"ดูแผนที่",375,292,205,45,"286C70",function() open("Map") end)
end
local mapDot
local function atlas()
 local sea=frame(content,0,0,296,343,"193A50",12)
 local function coords(v) return 148+v.X*.366,246+v.Z*.366 end
 frame(sea,46,244,204,5,"A69D81",3) frame(sea,146,46,5,201,"A69D81",3)
 for i,z in D.zones do
 local x,y=coords(z.p)
 local seen=bit32.band(val("Visited"),2^(i-1))~=0
 local b=btn(sea,tostring(i),x-28,y-28,56,56,z.c,function() ev:FireServer("Warp",i) close() end,20,ink) corner(b,28) line(b,"DCE8DD",2,.6)
 local row=frame(content,307,(i-1)*61,273,55,"22364D",11)
 txt(row,i.."  "..z.name,11,2,184,29,17,z.c)
 txt(row,z.sub,11,26,191,24,13,light)
 btn(row,seen and "วาร์ป" or "สำรวจ",196,8,69,39,seen and "24736F" or "374B65",function()
 if seen then ev:FireServer("Warp",i) close() else say("เดินไปที่เกาะเพื่อปลดล็อกการวาร์ป") end end,15)
 end
 center(sea,"จุดขาว  •  ตำแหน่งของคุณ",4,301,288,37,15,cream)
 mapDot=frame(sea,0,0,11,11,"FFFFFF",8) line(mapDot,ink,2)
 center(content,"ไปถึงเกาะครั้งแรกเพื่อเปิดจุดวาร์ป",309,306,269,38,14,light)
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
 center(content,"สกิล Q ฟื้นพลังเพื่อนใกล้ตัว +14",287,289,293,51,16,light)
end
local views={Bag=inventory,Shop=shop,Quest=quests,Map=atlas,Party=party}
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
 if k=="TeamId" or k=="Region" or k=="Level" then updateTeam() if current=="Party" then render() end end end)
 if current=="Party" then render() end updateTeam()
end
P.PlayerAdded:Connect(watch) P.PlayerRemoving:Connect(function(q) invites[q.UserId]=nil task.delay(.2,function() updateTeam() if current=="Party" then render() end end) end)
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
 goalBody.Text=D.quests[stage]..((stage>1 and stage<6) and "  "..val("Count").."/"..D.need[stage] or "")
 updateTeam() render()
end
p.AttributeChanged:Connect(function(key)
 if key=="Offline" then say("เชื่อมต่อที่บันทึกไม่ได้ • เล่นรอบนี้แบบชั่วคราว") end
 if not pending then pending=true task.defer(refresh) end
end)
refresh()
local function effect(pos,r,c,duration,warning)
 local a=Instance.new("Part") a.Shape=Enum.PartType.Cylinder a.Anchored=true a.CanCollide=false a.CanQuery=false a.CanTouch=false a.CastShadow=false
 a.CFrame=CFrame.new(pos.X,.7,pos.Z)*CFrame.Angles(0,0,math.pi/2)
 a.Size=V(.15,warning and r*2 or 1,warning and r*2 or 1) a.Color=C(c) a.Material=Enum.Material.Neon a.Transparency=warning and .77 or .5 a.Parent=workspace
 tween(a,duration,{Size=V(.11,r*2,r*2),Transparency=warning and .42 or 1}) Debris:AddItem(a,duration)
end
local function swing(q)
 local ch=q and q.Character if not ch then return end
 local joint=ch:FindFirstChild("RightShoulder",true) or ch:FindFirstChild("Right Shoulder",true)
 if joint and joint:IsA("Motor6D") and not previous[joint] then
 local old=joint.C0 previous[joint]=true
 tween(joint,.1,{C0=CFrame.Angles(1.3,0,-.55)*old})
 task.delay(.105,function()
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
 elseif a=="Nova" then swing(c) effect(b,17,"BA87FF",.48) effect(b,11,"FFD084",.28)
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
local elapsed=0
Run.RenderStepped:Connect(function(dt)
 wind() elapsed+=dt if elapsed<.09 then return end elapsed=0
 local r,h=body(p) if not r or not h then return end
 local health=math.ceil(h.Health)
 if previous.hp~=health or previous.max~=h.MaxHealth or previous.xp~=val("XP") then
 previous.hp=health previous.max=h.MaxHealth previous.xp=val("XP")
 hpbar(h.Health/h.MaxHealth) hp.Text=health.." / "..h.MaxHealth.." HP     •     "..val("XP").."/60 XP"
 end
 local goal=D.way[val("Stage",1)] local delta=goal-r.Position
 local rel=workspace.CurrentCamera.CFrame:VectorToObjectSpace(delta*V(1,0,1))
 arrow.Rotation=math.deg(math.atan2(rel.X,-rel.Z))
 direction.Text=math.ceil(delta.Magnitude).." สตัด   •   "..D.zones[D.region(goal)].name
 if mapDot then mapDot.Position=O(142+r.Position.X*.366,240+r.Position.Z*.366) end
 local function cd(key,b,txt1)
 local left=(cooldown[key] or 0)-os.clock()
 b.Text=left>0 and string.format("%.1f",left) or txt1
 end
 cd("Nova",nova,"ดารา") cd("Slash",slash,"โจมตี") cd("Drink",heal,"ยา "..val("Potion"))
 run.Text=sprint and "เดิน" or "วิ่ง"
end)
]====])
local remote=Instance.new("RemoteEvent") remote.Name="MoonStrike"
assert(W:FindFirstChild("Baseplate") and W:FindFirstChild("SpawnLocation"),"Open a Baseplate place first")
if W:FindFirstChild("Moonvale") then
 assert(W.Moonvale:GetAttribute("Isles") or game.ServerStorage:FindFirstChild("Moonvale_Original"),"Back up existing Moonvale first")
end
install()
for _,obj in {W:FindFirstChild("Moonvale"),Rep:FindFirstChild("MoonStrike"),Rep:FindFirstChild("MoonData"),Srv:FindFirstChild("MoonvaleServer"),Starter:FindFirstChild("MoonvaleClient")} do if obj then obj:Destroy() end end
root:SetAttribute("Isles",true)
root.Parent=W data.Parent=Rep remote.Parent=Rep server.Parent=Srv client.Parent=Starter
return {#root:GetDescendants(),#enemies:GetChildren(),#nodes:GetChildren()}
